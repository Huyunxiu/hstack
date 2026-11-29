#!/usr/bin/env python3
"""Validate recipes against skill contracts and keep the contract table fresh.

Usage:
  python3 scripts/check-contracts.py          # check recipes + doc freshness
  python3 scripts/check-contracts.py render   # rewrite the table in the doc
  python3 scripts/check-contracts.py list     # print recipes and their steps
"""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONTRACTS = ROOT / "skills" / "dev-loop" / "contracts.json"
DOC = ROOT / "docs" / "skill-contracts.md"
RECIPES = sorted((ROOT / "skills" / "dev-loop" / "recipes").glob("*.json"))

BEGIN = "<!-- contracts:begin -->"
END = "<!-- contracts:end -->"

WHEN = {"always", "optional", "if-unfamiliar", "if-findings", "if-spec", "if-repro"}
ORCH = {"inline", "handoff"}
MANUAL = {"merge", "postmerge"}
ORCH_NAME = {"inline": "是", "handoff": "否"}
ROLE_ORDER = ["entry", "spec", "design", "build", "check", "repair", "ship", "setup", "close", "vocabulary", "orchestrator"]
ROLE_NAME = {
    "entry": "入口", "spec": "规格", "design": "设计", "build": "构建",
    "check": "检查", "repair": "修复", "ship": "交付", "setup": "仓库设置",
    "close": "收尾", "vocabulary": "词汇", "orchestrator": "编排",
}


def load(path):
    try:
        return json.loads(path.read_text())
    except json.JSONDecodeError as exc:
        sys.exit(f"error: {path.relative_to(ROOT)}: {exc}")


def needs_cell(skill):
    parts = [f"`{a}`" for a in skill.get("requires", [])]
    if skill.get("optional"):
        parts.append("可选 " + " ".join(f"`{a}`" for a in skill["optional"]))
    if skill.get("requiresAny"):
        parts.append(" 或 ".join(f"`{a}`" for a in skill["requiresAny"]))
    return " + ".join(parts) if parts else "—"


def table(contracts):
    skills = sorted(
        contracts["skills"],
        key=lambda s: (ROLE_ORDER.index(s["role"]) if s["role"] in ROLE_ORDER else 99, s["name"]),
    )
    lines = [
        "| 角色 | 技能 | 来源 | 需要 | 产出 | 编排器可代劳 | 缺前提时不能声称 |",
        "| :--- | :--- | :--- | :--- | :--- | :--- | :--- |",
    ]
    for s in skills:
        produces = " + ".join(f"`{a}`" for a in s.get("produces", [])) or "—"
        lines.append(
            "| {} | `{}` | {} | {} | {} | {} | {} |".format(
                ROLE_NAME.get(s["role"], s["role"]),
                s["name"],
                s["source"],
                needs_cell(s),
                produces,
                ORCH_NAME.get(s.get("orchestrator"), "?"),
                s.get("degraded", ""),
            )
        )
    return "\n".join(lines)


def check_contracts(contracts):
    errors = []
    known = set(contracts.get("artifacts", {}))
    names = set()
    for s in contracts.get("skills", []):
        name = s.get("name", "<unnamed>")
        if name in names:
            errors.append(f"contracts: 重复的技能 {name}")
        names.add(name)
        if s.get("role") not in ROLE_ORDER:
            errors.append(f"contracts: {name} 的 role 未知: {s.get('role')}")
        if s.get("orchestrator") not in ORCH:
            errors.append(f"contracts: {name} 的 orchestrator 未知: {s.get('orchestrator')}")
        for field in ("requires", "optional", "requiresAny", "produces"):
            for a in s.get(field, []):
                if a not in known:
                    errors.append(f"contracts: {name} 的 {field} 引用了未知工件 {a}")
    return errors


def check_recipes(contracts):
    errors = []
    warnings = []
    for path in RECIPES:
        r = load(path)
        rel = path.relative_to(ROOT)
        for field in ("schema", "name", "goal", "auto", "initial", "steps", "exit"):
            if field not in r:
                errors.append(f"{rel}: 缺少 {field}")
        if not isinstance(r.get("auto"), bool):
            errors.append(f"{rel}: auto 必须是 true 或 false")
        if not r.get("steps"):
            errors.append(f"{rel}: steps 为空")
            continue
        available = set(r.get("initial", []))
        known_artifacts = set(contracts["artifacts"])
        for a in available:
            if a not in known_artifacts:
                errors.append(f"{rel}: initial 引用了未知工件 {a}")
        by_name = {s["name"]: s for s in contracts["skills"]}
        handoffs = []
        for i, step in enumerate(r["steps"], 1):
            name = step.get("skill")
            manual = step.get("manual")
            when = step.get("when", "always")
            if when not in WHEN:
                errors.append(f"{rel}: 第 {i} 步 when 未知: {when}")
            if bool(name) == bool(manual):
                errors.append(f"{rel}: 第 {i} 步必须且只能有 skill 或 manual")
                continue
            if manual:
                if manual not in MANUAL:
                    errors.append(f"{rel}: 第 {i} 步 manual 未知: {manual}")
                if r.get("auto") is True:
                    handoffs.append(manual)
                continue
            skill = by_name.get(name)
            if not skill:
                errors.append(f"{rel}: 第 {i} 步引用未登记技能 {name}")
                continue
            if skill.get("role") in ("vocabulary", "orchestrator"):
                errors.append(f"{rel}: 第 {i} 步 {name} 的 role 是 {skill['role']}，不能作为配方步骤")
            missing = [a for a in skill.get("requires", []) if a not in available]
            if missing:
                errors.append(f"{rel}: 第 {i} 步 {name} 缺少 {', '.join(missing)}")
            any_req = skill.get("requiresAny")
            if any_req and not any(a in available for a in any_req):
                errors.append(f"{rel}: 第 {i} 步 {name} 需要 {', '.join(any_req)} 之一")
            if skill.get("orchestrator") == "handoff":
                handoffs.append(name)
            available.update(skill.get("produces", []))
        if r.get("auto") is True and handoffs:
            errors.append(f"{rel}: auto=true 但含人工步骤: {', '.join(handoffs)}")
        if not r.get("exit"):
            errors.append(f"{rel}: 缺少 exit 条件")
    return errors, warnings


def render():
    contracts = load(CONTRACTS)
    text = DOC.read_text()
    if BEGIN not in text or END not in text:
        sys.exit(f"error: {DOC.relative_to(ROOT)} 缺少契约表标记")
    head, rest = text.split(BEGIN, 1)
    _, tail = rest.split(END, 1)
    DOC.write_text(f"{head}{BEGIN}\n{table(contracts)}\n{END}{tail}")
    print(f"updated {DOC.relative_to(ROOT)}")


def check():
    contracts = load(CONTRACTS)
    errors = check_contracts(contracts)
    recipe_errors, warnings = check_recipes(contracts)
    errors += recipe_errors

    text = DOC.read_text()
    if BEGIN not in text or END not in text:
        errors.append(f"{DOC.relative_to(ROOT)} 缺少契约表标记")
    else:
        current = text.split(BEGIN, 1)[1].split(END, 1)[0].strip("\n")
        if current != table(contracts):
            errors.append("契约表与 JSON 不一致，运行 python3 scripts/check-contracts.py render")

    for w in warnings:
        print(f"warn: {w}")
    for e in errors:
        print(f"error: {e}")
    if errors:
        sys.exit(1)
    print(f"ok: {len(contracts['skills'])} skills, {len(RECIPES)} recipes")


def list_recipes():
    for path in RECIPES:
        r = load(path)
        steps = " -> ".join(s.get("skill") or f"[manual:{s['manual']}]" for s in r["steps"])
        auto = "可自动" if r.get("auto") else "需人工"
        print(f"{r['name']} [{auto}]: {steps}")
        if r.get("exit"):
            print(f"  exit: {'; '.join(r['exit'])}")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "check"
    if cmd == "render":
        render()
    elif cmd == "check":
        check()
    elif cmd == "list":
        list_recipes()
    else:
        sys.exit(f"unknown command: {cmd}")
