#!/usr/bin/env python3
"""Testes de regressão portáteis (Linux Mint / Windows) — stdlib puro.

Executa testes reais sobre os scripts Python portáteis e validação estática
sobre os scripts PowerShell 5.1 (sem afirmar execução real do PowerShell no Linux).
"""
import hashlib
import json
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = ROOT / "Scripts"
sys.path.insert(0, str(SCRIPTS))

import arcane_checkpoint  # noqa: E402
import validate_arcane_docs  # noqa: E402
import validate_task_closure  # noqa: E402


class TestValidateDocs(unittest.TestCase):
    def test_fixtures_negative_wiki_and_markdown_links(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            d = p / "Docs"
            d.mkdir()
            (d / "A.md").write_text("# A\n[[Ausente]]\n[quebrado](faltando.md)\n", encoding="utf-8")
            res = validate_arcane_docs.validate_docs(p, d, links_only=True, skip_git=True)
            self.assertEqual(len(res["Problems"]), 2)

    def test_heading_missing_and_valid_markdown_link(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            d = p / "Docs"
            d.mkdir()
            (d / "B.md").write_text("# B\n## Titulo Real\n", encoding="utf-8")
            (d / "A.md").write_text("# A\n[[B#Inexistente]]\n[ok](B.md)\n", encoding="utf-8")
            res = validate_arcane_docs.validate_docs(p, d, links_only=True, skip_git=True)
            self.assertEqual(len(res["Problems"]), 1)
            self.assertIn("título ausente", res["Problems"][0])

    def test_ignores_external_links_and_fenced_code(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            d = p / "Docs"
            d.mkdir()
            (d / "A.md").write_text(
                "# A\n[ext](https://example.com)\n```\n[[NaoLink]]\n[nao](nada.md)\n```\n",
                encoding="utf-8",
            )
            res = validate_arcane_docs.validate_docs(p, d, links_only=True, skip_git=True)
            self.assertEqual(res["Problems"], [])

    def test_detects_git_branch_contradiction(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            subprocess.check_call(["git", "init", "-b", "main", str(p)], stdout=subprocess.DEVNULL)
            subprocess.check_call(["git", "-C", str(p), "config", "user.email", "t@t"], stdout=subprocess.DEVNULL)
            subprocess.check_call(["git", "-C", str(p), "config", "user.name", "t"], stdout=subprocess.DEVNULL)
            (p / "Docs" / "00 - Visao Geral").mkdir(parents=True)
            (p / "Docs" / "08 - Roadmap").mkdir(parents=True)
            (p / "Docs" / "09 - Testes e Bugs").mkdir(parents=True)
            (p / "Docs" / "00 - Visao Geral" / "Estado Atual.md").write_text(
                "# Estado Atual\n| Branch | outra-branch |\n", encoding="utf-8"
            )
            for name in ("Roadmap.md", "Backlog por Sprint.md"):
                body = "\n".join(f"## Sprint {s}" for s in ["01", "02", "02.5", "03", "04", "05", "06", "07"])
                (p / "Docs" / "08 - Roadmap" / name).write_text(body, encoding="utf-8")
            trace = "\n".join(f"| CA{i:02d} | x |" for i in range(1, 16))
            (p / "Docs" / "09 - Testes e Bugs" / "Rastreabilidade V0.1.md").write_text(trace, encoding="utf-8")
            (p / "init.txt").write_text("hi", encoding="utf-8")
            subprocess.check_call(["git", "-C", str(p), "add", "."], stdout=subprocess.DEVNULL)
            subprocess.check_call(["git", "-C", str(p), "commit", "-m", "init"], stdout=subprocess.DEVNULL)
            res = validate_arcane_docs.validate_docs(p)
            self.assertTrue(any("outra-branch" in x for x in res["Problems"]))


class TestCheckpointAndFingerprint(unittest.TestCase):
    def _init_repo(self, p: Path):
        subprocess.check_call(["git", "init", "-b", "main", str(p)], stdout=subprocess.DEVNULL)
        subprocess.check_call(["git", "-C", str(p), "config", "user.email", "t@t"], stdout=subprocess.DEVNULL)
        subprocess.check_call(["git", "-C", str(p), "config", "user.name", "t"], stdout=subprocess.DEVNULL)
        (p / "Source").mkdir()
        (p / "Config").mkdir()
        (p / "Demo.uproject").write_text('{"Modules":[{"Name":"Demo","Type":"Runtime"}]}', encoding="utf-8")
        (p / "Source" / "A.cpp").write_bytes(b"int a = 1;\r\n")
        (p / "Config" / "DefaultEngine.ini").write_bytes(b"Key=1\r\n")
        subprocess.check_call(["git", "-C", str(p), "add", "."], stdout=subprocess.DEVNULL)
        subprocess.check_call(["git", "-C", str(p), "commit", "-m", "init"], stdout=subprocess.DEVNULL)

    def test_fingerprint_normalizes_crlf_and_tracks_config(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            self._init_repo(p)
            fp1 = arcane_checkpoint.compute_fingerprint(p)
            (p / "Source" / "A.cpp").write_bytes(b"int a = 1;\n")
            (p / "Config" / "DefaultEngine.ini").write_bytes(b"Key=1\n")
            fp2 = arcane_checkpoint.compute_fingerprint(p)
            self.assertEqual(fp1, fp2)
            (p / "Config" / "DefaultEngine.ini").write_bytes(b"Key=2\n")
            fp3 = arcane_checkpoint.compute_fingerprint(p)
            self.assertNotEqual(fp2, fp3)

    def test_lightweight_and_full_checkpoint_and_outside_rejection(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            self._init_repo(p)
            res_lw = arcane_checkpoint.save_checkpoint(
                p, "T1", "tester", "Resumo", mode="lightweight", files=["Source/A.cpp"]
            )
            self.assertTrue(res_lw["Complete"])
            self.assertEqual(res_lw["CopiedBytes"], 0)
            self.assertFalse((Path(res_lw["Directory"]) / "Files").exists())

            res_full = arcane_checkpoint.save_checkpoint(
                p, "T2", "tester", "Backup", mode="full", files=["Source/A.cpp"], max_copy_mb=1
            )
            self.assertTrue(res_full["Complete"])
            self.assertGreater(res_full["CopiedBytes"], 0)
            self.assertTrue((Path(res_full["Directory"]) / "Files" / "Source" / "A.cpp").is_file())

            with self.assertRaises(ValueError):
                arcane_checkpoint.save_checkpoint(p, "T3", "tester", "Out", files=["../fora.txt"])

    def test_fingerprint_canonical_order_unicode_and_uppercase_ini(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            (p / "Source").mkdir()
            (p / "Config").mkdir()
            contents = {"Source/a.cpp": b"a\r\n", "Source/Z.cpp": b"z\n", "Source/Café.cpp": b"u\n", "Config/Test.INI": b"c\n"}
            for relative, data in contents.items():
                (p / relative).write_bytes(data)
            records = []
            for relative in sorted(contents, key=lambda item: item.encode("utf-16-be")):
                normalized = contents[relative].replace(b"\r\n", b"\n")
                records.append(f"{relative}\0{hashlib.sha256(normalized).hexdigest()}\n")
            canonical = "".join(records).encode("utf-8")
            self.assertEqual(arcane_checkpoint.compute_fingerprint(p), hashlib.sha256(canonical).hexdigest())


class TestTaskClosureValidator(unittest.TestCase):
    def _make_base_task(self, p: Path, state: str, extra: dict | None = None) -> Path:
        ckpt = p / "Saved" / "Checkpoints" / "T1.json"
        ckpt.parent.mkdir(parents=True, exist_ok=True)
        ckpt.write_text(json.dumps({"TaskId": "T1", "Complete": True}), encoding="utf-8")
        data = {
            "Identificador": "T1",
            "Objetivo": "Testar validação",
            "Sprint relacionada": "Pré-Sprint 03",
            "Agente responsável": "Antigravity",
            "Estado atual": state,
            "Branch": "main",
            "Commit-base": "abc1234",
            "Arquivos modificados": "Scripts/README.md",
            "Decisões técnicas relevantes": "Nenhuma",
            "Problemas encontrados": "Nenhum",
            "Testes executados": "Unit tests aprovados",
            "Resultados e evidências": "exit 0 em Scripts/test_arcane_portable.py",
            "Pendências": "Nenhuma",
            "Próxima ação recomendada": "Aguardar revisão",
            "Checkpoint": "Saved/Checkpoints/T1.json",
            "Data e horário do checkpoint": "2026-12-24T04:50:00Z",
        }
        if extra:
            data.update(extra)
        tf = p / "task.json"
        tf.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
        return tf

    def test_all_five_verdicts(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            # 0 DOCUMENTED
            rep, code = validate_task_closure.validate_task_closure(self._make_base_task(p, "Concluída"), p, skip_git=True)
            self.assertEqual((rep["Verdict"], code), ("DOCUMENTED", 0))
            self.assertFalse(rep["TechnicalCorrectnessCertified"])
            # 10 AWAITING_HUMAN_APPROVAL
            rep, code = validate_task_closure.validate_task_closure(
                self._make_base_task(p, "Aguardando aprovação humana"), p, skip_git=True
            )
            self.assertEqual((rep["Verdict"], code), ("AWAITING_HUMAN_APPROVAL", 10))
            # 11 BLOCKED
            rep, code = validate_task_closure.validate_task_closure(
                self._make_base_task(p, "Bloqueada"), p, skip_git=True
            )
            self.assertEqual((rep["Verdict"], code), ("BLOCKED", 11))
            # 1 INCOMPLETE (teste aprovado sem evidência)
            rep, code = validate_task_closure.validate_task_closure(
                self._make_base_task(p, "Concluída", {"Resultados e evidências": ""}), p, skip_git=True
            )
            self.assertEqual((rep["Verdict"], code), ("INCOMPLETE", 1))
            # 2 INCONSISTENT (checkpoint ausente)
            rep, code = validate_task_closure.validate_task_closure(
                self._make_base_task(p, "Concluída", {"Checkpoint": "Saved/Checkpoints/nao-existe.json"}), p, skip_git=True
            )
            self.assertEqual((rep["Verdict"], code), ("INCONSISTENT", 2))

    def test_incomplete_checkpoint_rejected(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            tf = self._make_base_task(p, "Concluída")
            (p / "Saved" / "Checkpoints" / "T1.json").write_text(json.dumps({"TaskId": "T1", "Complete": False}), encoding="utf-8")
            rep, code = validate_task_closure.validate_task_closure(tf, p, skip_git=True)
            self.assertEqual((rep["Verdict"], code), ("INCONSISTENT", 2))

    def test_mandatory_decisions_and_problems_and_utf8_bom(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)
            task = self._make_base_task(p, "Concluída")
            task.write_text(task.read_text(encoding="utf-8"), encoding="utf-8-sig")
            self.assertEqual(validate_task_closure.validate_task_closure(task, p, skip_git=True)[1], 0)
            for field in ("Decisões técnicas relevantes", "Problemas encontrados"):
                task = self._make_base_task(p, "Concluída", {field: ""})
                report, code = validate_task_closure.validate_task_closure(task, p, skip_git=True)
                self.assertEqual(code, 1)
                self.assertTrue(any(field in item for item in report["Missing"]))


class TestPowerShellStaticChecks(unittest.TestCase):
    """Validação ESTÁTICA apenas — execução real dos .ps1 fica pendente no Windows PowerShell 5.1."""

    def test_utf8_bom_on_all_ps1(self):
        ps1_files = sorted(SCRIPTS.glob("*.ps1"))
        self.assertGreaterEqual(len(ps1_files), 10)
        for path in ps1_files:
            raw = path.read_bytes()
            self.assertTrue(raw.startswith(b"\xef\xbb\xbf"), f"Sem UTF-8 BOM: {path.name}")

    def test_no_ps7_only_operators_and_balanced_braces(self):
        for path in sorted(SCRIPTS.glob("*.ps1")):
            text = path.read_text(encoding="utf-8-sig")
            self.assertNotIn("ForEach-Object -Parallel", text, path.name)
            self.assertNotRegex(text, r"\?\?|\?\.", f"Operador PS7+ em {path.name}")
            # Remove comentários de linha e literais de string simples/dupla antes de contar delimitadores
            stripped = re.sub(r"(?m)^\s*#.*$", "", text)
            stripped = re.sub(r"'(?:''|[^'])*'", "''", stripped)
            stripped = re.sub(r'"(?:`.|""|[^"\\])*"', '""', stripped)
            self.assertEqual(stripped.count("{"), stripped.count("}"), f"Chaves desbalanceadas em {path.name}")
            self.assertEqual(stripped.count("("), stripped.count(")"), f"Parênteses desbalanceados em {path.name}")

    def test_key_fixes_present_in_ps1_sources(self):
        common = (SCRIPTS / "Arcane.Common.ps1").read_text(encoding="utf-8-sig")
        build = (SCRIPTS / "Build-Arcane.ps1").read_text(encoding="utf-8-sig")
        native = (SCRIPTS / "Test-ArcaneNative.ps1").read_text(encoding="utf-8-sig")
        lfs = (SCRIPTS / "Test-ArcaneLfs.ps1").read_text(encoding="utf-8-sig")
        metrics = (SCRIPTS / "Measure-ArcaneAIUsage.ps1").read_text(encoding="utf-8-sig")
        self.assertIn("ConfigurationMismatch", common)
        self.assertIn("InvalidReceipt", common)
        self.assertIn("BuildFailed", common)
        self.assertIn("Stop-ArcaneOwnedProcessTree", common)
        self.assertIn("Get-ArcaneLiveCodingPatches", common)
        self.assertIn("ConvertTo-ArcaneLogCategory", common)
        self.assertIn("Replace(\"`r`n\", \"`n\")", common)
        self.assertIn("exit $result.ExitCode", build)
        self.assertIn("streams.log", build)
        self.assertNotIn("Test-ArcanePreflight.ps1\" -ProjectFile", native)
        self.assertIn("if ($assets.Count -gt 0)", lfs)
        self.assertIn("TryParse", metrics)


class TestRepositoryDocsReal(unittest.TestCase):
    def test_repo_docs_and_git_consistency(self):
        report = validate_arcane_docs.validate_docs(ROOT)
        self.assertEqual(report["Problems"], [], f"Problemas documentais: {report['Problems']}")


if __name__ == "__main__":
    unittest.main(verbosity=2)
