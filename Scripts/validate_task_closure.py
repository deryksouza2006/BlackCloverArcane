#!/usr/bin/env python3
"""Validação determinística de encerramento de tarefas (stdlib puro, Linux/Windows).

Códigos de saída:
  0  - DOCUMENTED (tarefa corretamente documentada)
  1  - INCOMPLETE (tarefa incompleta: campos/evidências/docs obrigatórios ausentes)
  2  - INCONSISTENT (divergência com Git, checkpoint, referências ou erro de entrada)
  10 - AWAITING_HUMAN_APPROVAL (registro completo, aguardando aprovação humana)
  11 - BLOCKED (tarefa bloqueada com registro mínimo)

Este script NÃO certifica correção técnica da implementação.
"""
import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ALLOWED_STATES = {
    "Planejada",
    "Em andamento",
    "Em validação",
    "Bloqueada",
    "Concluída",
    "Aguardando aprovação humana",
}

REQUIRED_FIELDS = [
    "Identificador",
    "Objetivo",
    "Sprint relacionada",
    "Agente responsável",
    "Estado atual",
    "Branch",
    "Commit-base",
    "Arquivos modificados",
    "Decisões técnicas relevantes",
    "Testes executados",
    "Resultados e evidências",
    "Problemas encontrados",
    "Pendências",
    "Próxima ação recomendada",
    "Checkpoint",
    "Data e horário do checkpoint",
]

FIELD_ALIASES = {
    "identificador": "Identificador",
    "taskid": "Identificador",
    "id": "Identificador",
    "objetivo": "Objetivo",
    "sprint relacionada": "Sprint relacionada",
    "sprint": "Sprint relacionada",
    "agente responsável": "Agente responsável",
    "responsável": "Agente responsável",
    "modelo utilizado": "Modelo utilizado",
    "nível de raciocínio": "Nível de raciocínio",
    "estado atual": "Estado atual",
    "estado": "Estado atual",
    "branch": "Branch",
    "commit-base": "Commit-base",
    "arquivos modificados": "Arquivos modificados",
    "decisões técnicas relevantes": "Decisões técnicas relevantes",
    "testes executados": "Testes executados",
    "resultados e evidências": "Resultados e evidências",
    "problemas encontrados": "Problemas encontrados",
    "pendências": "Pendências",
    "próxima ação recomendada": "Próxima ação recomendada",
    "checkpoint": "Checkpoint",
    "data e horário do checkpoint": "Data e horário do checkpoint",
    "documentos atualizados": "Documentos atualizados",
}

PLACEHOLDER_VALUES = {"", "-", "—", "n/a", "tbd", "pendente de preenchimento", "todo", "xxx"}


def git_output(root: Path, *args: str) -> str:
    return subprocess.check_output(
        ["git", "-c", "core.quotepath=false", "-C", str(root), *args],
        text=True,
        encoding="utf-8",
        stderr=subprocess.PIPE,
    ).strip()


def parse_task_file(task_path: Path) -> tuple[dict[str, str], str]:
    text = task_path.read_text(encoding="utf-8-sig")
    fields: dict[str, str] = {}
    if task_path.suffix.lower() == ".json":
        raw = json.loads(text)
        if not isinstance(raw, dict):
            raise ValueError("Arquivo JSON de tarefa precisa ser um objeto.")
        for key, value in raw.items():
            norm = FIELD_ALIASES.get(key.strip().lower(), key.strip())
            if isinstance(value, list):
                fields[norm] = ", ".join(str(v) for v in value)
            elif value is None:
                fields[norm] = ""
            else:
                fields[norm] = str(value).strip()
        return fields, text

    for line in text.splitlines():
        m = re.match(r"^\|\s*([^|]+?)\s*\|\s*(.*?)\s*\|\s*$", line)
        if not m:
            continue
        raw_key = m.group(1).strip().strip("*`")
        raw_val = m.group(2).strip()
        if raw_key.lower() in ("campo", "---") or re.fullmatch(r":?-+:?", raw_key):
            continue
        canonical = FIELD_ALIASES.get(raw_key.lower())
        if canonical and canonical not in fields:
            fields[canonical] = raw_val
    return fields, text


def is_empty_value(value: str | None) -> bool:
    if value is None:
        return True
    cleaned = value.strip().strip("`").lower()
    return cleaned in PLACEHOLDER_VALUES


def validate_task_closure(task_path: Path, project_root: Path, skip_git: bool = False) -> tuple[dict, int]:
    root = project_root.resolve()
    if not task_path.is_file():
        return (
            {
                "Verdict": "INCONSISTENT",
                "ExitCode": 2,
                "TechnicalCorrectnessCertified": False,
                "Issues": [f"Arquivo de tarefa ausente: {task_path}"],
            },
            2,
        )

    try:
        fields, raw_text = parse_task_file(task_path)
    except Exception as exc:
        return (
            {
                "Verdict": "INCONSISTENT",
                "ExitCode": 2,
                "TechnicalCorrectnessCertified": False,
                "Issues": [f"Falha ao interpretar registro da tarefa: {exc}"],
            },
            2,
        )

    missing: list[str] = []
    inconsistencies: list[str] = []
    warnings: list[str] = []

    task_id = fields.get("Identificador", "").strip("` ")
    state = fields.get("Estado atual", "").strip("` ")

    if not task_id or is_empty_value(task_id):
        missing.append("Identificador ausente.")
    if state not in ALLOWED_STATES:
        inconsistencies.append(
            f"Estado inválido ou ausente: '{state}'. Permitidos: {sorted(ALLOWED_STATES)}."
        )

    for req in REQUIRED_FIELDS:
        if req in ("Identificador", "Estado atual"):
            continue
        if is_empty_value(fields.get(req)):
            missing.append(f"Campo obrigatório ausente ou vazio: {req}")

    # Evidências para testes declarados como aprovados
    tests_text = fields.get("Testes executados", "")
    evidence_text = fields.get("Resultados e evidências", "")
    if re.search(r"(?i)\b(aprovad[oa]s?|passou|passaram|success|ok|exit\s*0|sa[íi]da\s*0)\b", tests_text):
        if is_empty_value(evidence_text):
            missing.append("Testes declarados como aprovados sem resultados/evidências registradas.")
        elif not re.search(r"(?i)(saved/|scripts/|\.log|\.json|exit|sa[íi]da|c[óo]digo|evid[êe]ncia|\d+\s*(test|verifica|pass))", evidence_text):
            warnings.append("Evidências presentes, mas sem referência clara a log, comando, manifesto ou código de saída.")

    # Checkpoint existente e completo
    ckpt_raw = fields.get("Checkpoint", "").strip("` ")
    if ckpt_raw and not is_empty_value(ckpt_raw):
        ckpt_path = (root / ckpt_raw).resolve()
        if not ckpt_path.is_file():
            inconsistencies.append(f"Checkpoint referenciado não existe: {ckpt_raw}")
        elif ckpt_path.suffix.lower() == ".json":
            try:
                ckpt_data = json.loads(ckpt_path.read_text(encoding="utf-8"))
                if ckpt_data.get("Complete") is not True:
                    inconsistencies.append(f"Checkpoint não está marcado como Complete=true: {ckpt_raw}")
                if task_id and ckpt_data.get("TaskId") and ckpt_data.get("TaskId") != task_id:
                    inconsistencies.append(
                        f"Checkpoint pertence à tarefa '{ckpt_data.get('TaskId')}', não '{task_id}'."
                    )
            except Exception as exc:
                inconsistencies.append(f"Checkpoint JSON inválido: {ckpt_raw} ({exc})")

    # Documentos atualizados mencionados precisam existir
    docs_raw = fields.get("Documentos atualizados", "")
    if docs_raw and not is_empty_value(docs_raw):
        for rel in re.findall(r"`((?:Docs|Scripts|README\.md|AGENTS\.md)[^`]*)`", docs_raw):
            if not (root / rel).exists():
                inconsistencies.append(f"Documento listado como atualizado não existe: {rel}")

    # Referências locais em crase na nota
    text_no_fences = re.sub(r"```.*?```", "", raw_text, flags=re.S)
    for rel in re.findall(r"`((?:Source|Scripts|Config|Docs|\.codex)/[^`]+)`", text_no_fences):
        if any(ch in rel for ch in "*<>{}") or rel.endswith("/"):
            continue
        if not (root / rel).exists():
            inconsistencies.append(f"Referência local ausente no registro: {rel}")

    # Consistência com Git local
    if not skip_git:
        try:
            cur_branch = git_output(root, "branch", "--show-current")
            cur_head = git_output(root, "rev-parse", "HEAD")
            doc_branch = fields.get("Branch", "").strip("` ")
            doc_base_match = re.search(r"([0-9a-f]{7,40})", fields.get("Commit-base", ""))
            if doc_branch and not is_empty_value(doc_branch) and cur_branch and doc_branch != cur_branch:
                inconsistencies.append(
                    f"Branch registrada '{doc_branch}' diverge da branch Git atual '{cur_branch}'."
                )
            if doc_base_match:
                doc_base = doc_base_match.group(1)
                rc = subprocess.run(
                    ["git", "-C", str(root), "merge-base", "--is-ancestor", doc_base, cur_head],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                ).returncode
                if rc != 0:
                    inconsistencies.append(
                        f"Commit-base '{doc_base}' não é ancestral do HEAD atual ({cur_head[:7]})."
                    )
        except Exception as exc:
            inconsistencies.append(f"Falha ao verificar Git local: {exc}")

    # Classificação final determinística
    if inconsistencies:
        verdict = "INCONSISTENT"
        code = 2
    elif state == "Bloqueada":
        verdict = "BLOCKED"
        code = 11
    elif missing:
        verdict = "INCOMPLETE"
        code = 1
    elif state == "Aguardando aprovação humana":
        verdict = "AWAITING_HUMAN_APPROVAL"
        code = 10
    elif state == "Concluída":
        verdict = "DOCUMENTED"
        code = 0
    else:
        verdict = "INCOMPLETE"
        code = 1
        warnings.append(f"Estado '{state}' ainda não representa encerramento documental completo.")

    report = {
        "Verdict": verdict,
        "ExitCode": code,
        "TaskId": task_id or None,
        "State": state or None,
        "Owner": fields.get("Agente responsável") or None,
        "Branch": fields.get("Branch") or None,
        "Checkpoint": ckpt_raw or None,
        "Missing": missing,
        "Inconsistencies": inconsistencies,
        "Warnings": warnings,
        "TechnicalCorrectnessCertified": False,
        "Notice": "Validação puramente documental/determinística. Não certifica correção técnica nem substitui revisão humana.",
    }
    return report, code


def main() -> int:
    parser = argparse.ArgumentParser(description="Valida encerramento documental de uma tarefa.")
    parser.add_argument("--task", required=True, help="Caminho da nota .md ou registro .json da tarefa.")
    parser.add_argument("--project-root", default=None)
    parser.add_argument("--skip-git", action="store_true")
    args = parser.parse_args()

    default_root = Path(__file__).resolve().parent.parent
    project_root = Path(args.project_root) if args.project_root else default_root
    report, code = validate_task_closure(Path(args.task), project_root, skip_git=args.skip_git)
    print(json.dumps(report, indent=2, ensure_ascii=False))
    return code


if __name__ == "__main__":
    sys.exit(main())
