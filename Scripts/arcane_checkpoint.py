#!/usr/bin/env python3
"""Checkpoints operacionais leves e coleta determinística de Git (stdlib puro, Linux/Windows)."""
import argparse
import datetime
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import uuid
from pathlib import Path

VALID_STATES = [
    "Planejada",
    "Em andamento",
    "Em validação",
    "Bloqueada",
    "Concluída",
    "Aguardando aprovação humana",
]


def git_output(root: Path, *args: str) -> str:
    return subprocess.check_output(
        ["git", "-c", "core.quotepath=false", "-C", str(root), *args],
        text=True,
        encoding="utf-8",
        stderr=subprocess.PIPE,
    ).rstrip("\r\n")


def normalized_sha256(path: Path, normalize_lf: bool = False) -> str:
    data = path.read_bytes()
    if normalize_lf:
        data = data.replace(b"\r\n", b"\n").replace(b"\r", b"\n")
    return hashlib.sha256(data).hexdigest()


def compute_fingerprint(root: Path) -> str:
    entries = []
    source_exts = {".h", ".cpp", ".cs", ".inl"}
    source_dir = root / "Source"
    if source_dir.is_dir():
        for path in source_dir.rglob("*"):
            if path.is_file() and path.suffix.lower() in source_exts:
                rel = path.relative_to(root).as_posix()
                entries.append({"Path": rel, "Sha256": normalized_sha256(path, normalize_lf=True)})

    config_dir = root / "Config"
    if config_dir.is_dir():
        for path in config_dir.rglob("*"):
            if path.is_file() and path.suffix.lower() == ".ini":
                rel = path.relative_to(root).as_posix()
                entries.append({"Path": rel, "Sha256": normalized_sha256(path, normalize_lf=True)})

    uprojects = sorted(root.glob("*.uproject"))
    if len(uprojects) == 1:
        rel = uprojects[0].relative_to(root).as_posix()
        entries.append({"Path": rel, "Sha256": normalized_sha256(uprojects[0], normalize_lf=True)})

    # StringComparer.Ordinal no PowerShell ordena unidades UTF-16.
    entries.sort(key=lambda item: item["Path"].encode("utf-16-be"))
    payload = "".join(f'{item["Path"]}\0{item["Sha256"]}\n' for item in entries).encode("utf-8")
    return hashlib.sha256(payload).hexdigest()


def detect_changed_files(root: Path) -> list[str]:
    changed = git_output(root, "diff", "HEAD", "--name-only", "-z")
    untracked = git_output(root, "ls-files", "--others", "--exclude-standard", "-z")
    raw = (changed + "\x00" + untracked).split("\x00")
    return sorted({item.strip() for item in raw if item.strip()})


def collect_git_snapshot(root: Path) -> dict:
    return {
        "CollectedUtc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "Branch": git_output(root, "branch", "--show-current"),
        "Head": git_output(root, "rev-parse", "HEAD"),
        "ChangedFiles": detect_changed_files(root),
        "SourceFingerprint": compute_fingerprint(root),
    }


def save_checkpoint(
    root: Path,
    task_id: str,
    owner: str,
    summary: str,
    mode: str = "lightweight",
    state: str = "Em andamento",
    last_action: str = "",
    validations_done: list[str] | None = None,
    validations_pending: list[str] | None = None,
    issues: list[str] | None = None,
    next_action: str = "",
    files: list[str] | None = None,
    max_copy_mb: int = 100,
) -> dict:
    if not re.fullmatch(r"[A-Za-z0-9_.-]+", task_id):
        raise ValueError(f"TaskId inválido: {task_id}")
    if state not in VALID_STATES:
        raise ValueError(f"Estado inválido: {state}")

    project_root = root.resolve()
    selected = files if files is not None else detect_changed_files(project_root)

    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%S")
    suffix = uuid.uuid4().hex[:8]
    ckpt_dir = project_root / "Saved" / "Checkpoints" / f"{task_id}-{stamp}-{suffix}"
    ckpt_dir.mkdir(parents=True, exist_ok=True)

    entries = []
    warnings = []
    copied_bytes = 0

    for rel in selected:
        rel_norm = rel.replace("\\", "/")
        parts = Path(rel_norm).parts
        if "Saved" in parts or ".git" in parts:
            raise ValueError(f"Checkpoint não aceita caminho restrito: {rel_norm}")
        full = (project_root / rel_norm).resolve()
        try:
            full.relative_to(project_root)
        except ValueError as exc:
            raise ValueError(f"Arquivo fora do projeto: {rel_norm}") from exc

        if not full.exists() and not full.is_symlink():
            entries.append({"Path": rel_norm, "State": "Deleted", "Sha256": None, "Bytes": 0, "Copied": False})
            continue
        if full.is_symlink() or not full.is_file():
            raise ValueError(f"Selecione apenas arquivos regulares: {rel_norm}")

        before = normalized_sha256(full, normalize_lf=False)
        size = full.stat().st_size
        copied = False
        if mode == "full":
            dest = ckpt_dir / "Files" / rel_norm
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(full, dest)
            copied_hash = normalized_sha256(dest, normalize_lf=False)
            after = normalized_sha256(full, normalize_lf=False)
            if copied_hash != before or after != before:
                raise RuntimeError(f"Arquivo mudou durante a cópia: {rel_norm}")
            copied_bytes += size
            copied = True

        entries.append({"Path": rel_norm, "State": "Preserved", "Sha256": before, "Bytes": size, "Copied": copied})

    if mode == "full" and (copied_bytes / (1024 * 1024)) > max_copy_mb:
        warnings.append(
            f"Checkpoint Full copiou {copied_bytes / (1024 * 1024):.2f} MB (acima do limite de aviso de {max_copy_mb} MB)."
        )

    manifest = {
        "SchemaVersion": 2,
        "TaskId": task_id,
        "Mode": "Lightweight" if mode == "lightweight" else "Full",
        "State": state,
        "Owner": owner,
        "Summary": summary,
        "CreatedUtc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "Branch": git_output(project_root, "branch", "--show-current"),
        "Head": git_output(project_root, "rev-parse", "HEAD"),
        "SourceFingerprint": compute_fingerprint(project_root),
        "LastAction": last_action,
        "ValidationsDone": validations_done or [],
        "ValidationsPending": validations_pending or [],
        "Issues": issues or [],
        "NextAction": next_action,
        "CopiedBytes": copied_bytes,
        "Warnings": warnings,
        "Files": entries,
        "Complete": True,
    }
    manifest_path = ckpt_dir / "Checkpoint.json"
    tmp = manifest_path.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, manifest_path)

    return {
        "Complete": True,
        "Mode": manifest["Mode"],
        "Directory": str(ckpt_dir),
        "Manifest": str(manifest_path.relative_to(project_root).as_posix()),
        "FileCount": len(entries),
        "CopiedBytes": copied_bytes,
        "Warnings": warnings,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Checkpoint operacional leve ou completo do Project Arcane.")
    parser.add_argument("--project-root", default=None)
    parser.add_argument("--collect-git", action="store_true")
    parser.add_argument("--task-id")
    parser.add_argument("--owner")
    parser.add_argument("--summary")
    parser.add_argument("--mode", choices=["lightweight", "full"], default="lightweight")
    parser.add_argument("--state", choices=VALID_STATES, default="Em andamento")
    parser.add_argument("--last-action", default="")
    parser.add_argument("--validation-done", action="append", default=[])
    parser.add_argument("--validation-pending", action="append", default=[])
    parser.add_argument("--issue", action="append", default=[])
    parser.add_argument("--next-action", default="")
    parser.add_argument("--file", action="append", default=None)
    parser.add_argument("--max-copy-mb", type=int, default=100)
    args = parser.parse_args()

    root = Path(args.project_root) if args.project_root else Path(__file__).resolve().parent.parent
    try:
        if args.collect_git:
            print(json.dumps(collect_git_snapshot(root), indent=2, ensure_ascii=False))
            return 0
        if not args.task_id or not args.owner or not args.summary:
            raise ValueError("Informe --task-id, --owner e --summary (ou use --collect-git).")
        res = save_checkpoint(
            root=root,
            task_id=args.task_id,
            owner=args.owner,
            summary=args.summary,
            mode=args.mode,
            state=args.state,
            last_action=args.last_action,
            validations_done=args.validation_done,
            validations_pending=args.validation_pending,
            issues=args.issue,
            next_action=args.next_action,
            files=args.file,
            max_copy_mb=args.max_copy_mb,
        )
        print(json.dumps(res, indent=2, ensure_ascii=False))
        return 0
    except Exception as exc:
        print(json.dumps({"Complete": False, "Error": str(exc), "ExitCode": 2}, indent=2, ensure_ascii=False))
        return 2


if __name__ == "__main__":
    sys.exit(main())
