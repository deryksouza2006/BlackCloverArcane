#!/usr/bin/env python3
"""Validador documental portátil do Project Arcane (stdlib puro, Linux/Windows)."""
import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote


def git_output(root: Path, *args: str) -> str:
    return subprocess.check_output(
        ["git", "-c", "core.quotepath=false", "-C", str(root), *args],
        text=True,
        encoding="utf-8",
        stderr=subprocess.PIPE,
    ).strip()


def validate_docs(project_root: Path, docs_root: Path | None = None, links_only: bool = False, skip_git: bool = False) -> dict:
    root = project_root.resolve()
    droot = (docs_root or (root / "Docs")).resolve()
    if not droot.is_dir():
        raise FileNotFoundError(f"Diretório de documentação ausente: {droot}")

    notes = []
    for path in sorted(droot.rglob("*.md")):
        rel = path.relative_to(droot).as_posix()
        if any(part.startswith(".") for part in Path(rel).parts):
            continue
        notes.append({
            "file": path,
            "name": path.stem,
            "key": rel[:-3],
            "display": f"Docs/{rel}",
            "text": path.read_text(encoding="utf-8"),
        })

    all_docs = list(notes)
    if not links_only:
        for extra_rel in ("README.md", "AGENTS.md", "Scripts/README.md"):
            extra_path = root / extra_rel
            if extra_path.is_file():
                all_docs.append({
                    "file": extra_path,
                    "name": extra_path.stem,
                    "key": extra_rel[:-3],
                    "display": extra_rel,
                    "text": extra_path.read_text(encoding="utf-8"),
                })

    problems: list[str] = []
    wiki_count = 0
    md_link_count = 0
    asset_count = 0
    file_ref_count = 0

    for doc in all_docs:
        text = doc["text"]
        # Ignora blocos de código cercados ao validar links clicáveis para evitar falsos positivos
        text_no_fences = re.sub(r"```.*?```", "", text, flags=re.S)

        for m in re.finditer(r"\[\[([^\]]+)\]\]", text_no_fences):
            wiki_count += 1
            target = m.group(1).split("|", 1)[0].strip()
            parts = target.split("#", 1)
            name = re.sub(r"\.md$", "", parts[0].strip())
            candidates = [doc] if not name else [
                n for n in notes if n["key"] == name or n["name"] == name
            ]
            if len(candidates) != 1:
                problems.append(f"{doc['display']}: destino wikilink ausente ou ambíguo: {target}")
                continue
            if len(parts) > 1:
                heading_target = parts[1].strip()
                headings = [
                    h.strip()
                    for h in re.findall(r"(?m)^#{1,6}\s+(.+?)\s*\r?$", candidates[0]["text"])
                ]
                if heading_target not in headings:
                    problems.append(f"{doc['display']}: título ausente em wikilink: {target}")

        for m in re.finditer(r"(?<!!)\[[^\]]+\]\(([^)]+)\)", text_no_fences):
            raw = m.group(1).strip()
            if raw.startswith("<") and raw.endswith(">"):
                raw = raw[1:-1].strip()
            if raw.startswith(("http://", "https://", "mailto:", "unreal-asset:", "#")):
                continue
            md_link_count += 1
            path_part = raw.split("#", 1)[0].strip()
            if not path_part:
                continue
            decoded = unquote(path_part)
            resolved = (doc["file"].parent / decoded).resolve()
            if not resolved.exists():
                problems.append(f"{doc['display']}: link Markdown local ausente: {raw}")

        for m in re.finditer(r"\]\(unreal-asset:(/Game/[^)]+)\)", text_no_fences):
            asset_count += 1
            package = m.group(1).split(".", 1)[0]
            local_base = root / "Content" / package[6:]
            if not local_base.with_suffix(".uasset").exists() and not local_base.with_suffix(".umap").exists():
                problems.append(f"{doc['display']}: pacote Unreal ausente: {package}")

        for m in re.finditer(r"`((?:Source|Scripts|Config|Docs|\.codex)/[^`]+)`", text_no_fences):
            rel = m.group(1).strip()
            if any(ch in rel for ch in "*<>{}") or rel.endswith("/"):
                continue
            # Ignora exemplos e arquivo pessoal ignorado pelo Git
            if "Nome.ps1" in rel or "CAMINHO_" in rel or rel == "Scripts/Arcane.local.json":
                continue
            file_ref_count += 1
            if not (root / rel).exists():
                problems.append(f"{doc['display']}: arquivo referenciado ausente: {rel}")

    if not links_only:
        expected_sprints = ["01", "02", "02.5", "03", "04", "05", "06", "07"]
        for key in ("08 - Roadmap/Roadmap", "08 - Roadmap/Backlog por Sprint"):
            found = [n for n in notes if n["key"] == key]
            if len(found) != 1:
                problems.append(f"Nota obrigatória ausente: {key}")
                continue
            sprints = re.findall(r"(?m)^## Sprint (\d{2}(?:\.5)?)\b", found[0]["text"])
            if sprints != expected_sprints:
                problems.append(f"Sequência do roadmap divergente em {key}: {sprints}")

        trace = [n for n in notes if n["key"] == "09 - Testes e Bugs/Rastreabilidade V0.1"]
        if len(trace) != 1:
            problems.append("Matriz de rastreabilidade ausente")
        else:
            for num in range(1, 16):
                cid = f"CA{num:02d}"
                if not re.search(rf"(?m)^\| {cid} \|", trace[0]["text"]):
                    problems.append(f"Critério sem rastreabilidade: {cid}")

        cfg = root / ".codex" / "config.toml"
        if cfg.is_file():
            cfg_text = cfg.read_text(encoding="utf-8")
            if (
                not re.search(r"(?m)^max_concurrent_threads_per_session\s*=\s*2\s*$", cfg_text)
                or not re.search(r"(?m)^max_depth\s*=\s*1\s*$", cfg_text)
            ):
                problems.append("Limites esperados dos subagentes divergentes em .codex/config.toml")

        agents_dir = root / ".codex" / "agents"
        if agents_dir.is_dir():
            for prof in sorted(agents_dir.glob("*.toml")):
                ptext = prof.read_text(encoding="utf-8")
                if (
                    not re.search(rf'(?m)^name = "{re.escape(prof.stem)}"\s*$', ptext)
                    or not re.search(r'(?m)^description = "[^"\r\n]+"\s*$', ptext)
                    or not re.search(r'(?s)developer_instructions = """.+?"""', ptext)
                ):
                    problems.append(f"Perfil incompleto: {prof.name}")

        if not skip_git:
            state_notes = [n for n in notes if n["key"] == "00 - Visao Geral/Estado Atual"]
            if len(state_notes) == 1:
                stext = state_notes[0]["text"]
                try:
                    cur_branch = git_output(root, "branch", "--show-current")
                    cur_head = git_output(root, "rev-parse", "HEAD")
                except subprocess.CalledProcessError as exc:
                    problems.append(f"Falha ao consultar Git local: {exc}")
                    cur_branch = ""
                    cur_head = ""

                m_branch = re.search(r"(?m)^\|\s*Branch\s*\|\s*`?([^|`\r\n]+?)`?\s*\|", stext)
                if m_branch and cur_branch:
                    doc_branch = m_branch.group(1).strip()
                    if doc_branch != cur_branch:
                        problems.append(
                            f"Estado Atual declara branch '{doc_branch}', mas Git está em '{cur_branch}'."
                        )

                m_base = re.search(r"(?m)^\|\s*Commit-base\s*\|\s*`?([0-9a-f]{7,40})", stext)
                if m_base and cur_head:
                    doc_base = m_base.group(1)
                    rc = subprocess.run(
                        ["git", "-C", str(root), "merge-base", "--is-ancestor", doc_base, cur_head],
                        stdout=subprocess.DEVNULL,
                        stderr=subprocess.DEVNULL,
                    ).returncode
                    if rc != 0:
                        problems.append(
                            f"Estado Atual declara commit-base '{doc_base}', que não é ancestral de HEAD ({cur_head[:7]})."
                        )

                # Detecta contradição se disser que merge da Sprint 02/02.5 à main ainda está pendente
                if re.search(r"(?i)integra[çc][ãa]o à main.*(?:dependem|aguarda)", stext):
                    rc_main = subprocess.run(
                        ["git", "-C", str(root), "rev-parse", "--verify", "refs/heads/main"],
                        stdout=subprocess.DEVNULL,
                        stderr=subprocess.DEVNULL,
                    ).returncode
                    if rc_main == 0:
                        main_head = git_output(root, "rev-parse", "refs/heads/main")
                        if main_head != "5f7ae4afa6b784a603788b6f81cb6d895d90678f":
                            problems.append(
                                f"Estado Atual indica integração à main pendente, mas branch local 'main' já está em {main_head[:7]}."
                            )

    return {
        "Notes": len(notes),
        "DocsScanned": len(all_docs),
        "WikiLinks": wiki_count,
        "MarkdownLinks": md_link_count,
        "AssetLinks": asset_count,
        "FileRefs": file_ref_count,
        "Problems": problems,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Valida documentação local e consistência com Git.")
    parser.add_argument("--project-root", default=None)
    parser.add_argument("--docs-root", default=None)
    parser.add_argument("--links-only", action="store_true")
    parser.add_argument("--skip-git", action="store_true")
    args = parser.parse_args()

    default_root = Path(__file__).resolve().parent.parent
    project_root = Path(args.project_root) if args.project_root else default_root
    docs_root = Path(args.docs_root) if args.docs_root else None

    try:
        report = validate_docs(project_root, docs_root, links_only=args.links_only, skip_git=args.skip_git)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 1 if report["Problems"] else 0
    except Exception as exc:
        print(json.dumps({"Error": str(exc), "ExitCode": 2}, indent=2, ensure_ascii=False))
        return 2


if __name__ == "__main__":
    sys.exit(main())
