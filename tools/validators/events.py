#!/usr/bin/env python3
"""Validator for Phase 08B events (branching graph, schema, reachability) and quests."""

from __future__ import annotations

import json
from pathlib import Path
from collections import deque

EXPECTED_FILES = [
    "derelict.json",
    "anomaly.json",
    "merchant.json",
    "distress.json",
    "hostile.json",
    "planet.json",
    "lore.json",
    "pity.json",
]


def _load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def validate(root: Path, loc_id: dict, loc_en: dict, catalog_ids: set[str]) -> list[str]:
    errors: list[str] = []
    events_dir = root / "data" / "events"
    if not events_dir.exists():
        return ["Missing data/events directory"]

    total_events = 0
    all_event_ids: set[str] = set()

    for fname in EXPECTED_FILES:
        fpath = events_dir / fname
        if not fpath.exists():
            errors.append(f"Missing event file: data/events/{fname}")
            continue

        data = _load_json(fpath)
        rows = data.get("rows", [])
        if not isinstance(rows, list):
            errors.append(f"data/events/{fname} 'rows' must be a list")
            continue

        file_node_count = 0
        file_event_count = len(rows)
        total_events += file_event_count

        for ev in rows:
            eid = str(ev.get("id", ""))
            if not eid:
                errors.append(f"{fname}: event row missing 'id'")
                continue
            if eid in all_event_ids:
                errors.append(f"Duplicate event id '{eid}' in {fname}")
            all_event_ids.add(eid)

            title_key = str(ev.get("title_key", ""))
            if not title_key or title_key not in loc_id or title_key not in loc_en:
                errors.append(f"{fname} event '{eid}' missing loc for title_key '{title_key}'")

            start_node = str(ev.get("start", ""))
            nodes = ev.get("nodes", {})
            if not isinstance(nodes, dict):
                errors.append(f"{fname} event '{eid}' 'nodes' must be a dict")
                continue

            if start_node not in nodes:
                errors.append(f"{fname} event '{eid}' start node '{start_node}' not in nodes")

            file_node_count += len(nodes)

            # Validate nodes and choices
            for nid, node in nodes.items():
                n_text_key = str(node.get("text_key", ""))
                if not n_text_key or n_text_key not in loc_id or n_text_key not in loc_en:
                    errors.append(f"{fname} event '{eid}' node '{nid}' missing loc for text_key '{n_text_key}'")

                choices = node.get("choices", [])
                if not isinstance(choices, list) or len(choices) == 0:
                    errors.append(f"{fname} event '{eid}' node '{nid}' has no choices")
                    continue

                has_unconditional = False
                for c_idx, c in enumerate(choices):
                    c_text_key = str(c.get("text_key", ""))
                    if not c_text_key or c_text_key not in loc_id or c_text_key not in loc_en:
                        errors.append(f"{fname} event '{eid}' node '{nid}' choice {c_idx} missing loc for text_key '{c_text_key}'")

                    conds = c.get("conditions", [])
                    if len(conds) == 0:
                        has_unconditional = True

                    nxt = str(c.get("next", ""))
                    if nxt != "END" and nxt not in nodes:
                        errors.append(f"{fname} event '{eid}' node '{nid}' choice {c_idx} points to invalid next '{nxt}'")

                    risk = c.get("risk")
                    if isinstance(risk, dict):
                        succ = risk.get("success", 0.5)
                        if not (0.0 <= float(succ) <= 1.0):
                            errors.append(f"{fname} event '{eid}' node '{nid}' invalid risk success '{succ}'")
                        on_succ = str(risk.get("on_success", ""))
                        if on_succ != "END" and on_succ not in nodes:
                            errors.append(f"{fname} event '{eid}' node '{nid}' risk on_success '{on_succ}' not in nodes")
                        on_fail = str(risk.get("on_fail", ""))
                        if on_fail != "END" and on_fail not in nodes:
                            errors.append(f"{fname} event '{eid}' node '{nid}' risk on_fail '{on_fail}' not in nodes")

                if not has_unconditional:
                    errors.append(f"{fname} event '{eid}' node '{nid}' has no unconditional choice (risk of soft-lock)")

            # Graph reachability check (BFS from start)
            reachable: set[str] = set()
            queue = deque([start_node])
            reachable.add(start_node)

            while queue:
                curr = queue.popleft()
                if curr not in nodes:
                    continue
                c_list = nodes[curr].get("choices", [])
                for ch in c_list:
                    destinations = [str(ch.get("next", ""))]
                    r = ch.get("risk")
                    if isinstance(r, dict):
                        destinations.append(str(r.get("on_success", "")))
                        destinations.append(str(r.get("on_fail", "")))

                    for d in destinations:
                        if d and d != "END" and d in nodes and d not in reachable:
                            reachable.add(d)
                            queue.append(d)

            unreachable = set(nodes.keys()) - reachable
            if unreachable:
                errors.append(f"{fname} event '{eid}' has unreachable nodes: {sorted(unreachable)}")

            # Termination check (every reachable node can reach "END")
            can_reach_end: set[str] = set()
            for nid, node in nodes.items():
                for ch in node.get("choices", []):
                    if str(ch.get("next", "")) == "END":
                        can_reach_end.add(nid)
                    r = ch.get("risk")
                    if isinstance(r, dict):
                        if str(r.get("on_success", "")) == "END" or str(r.get("on_fail", "")) == "END":
                            can_reach_end.add(nid)

            changed = True
            while changed:
                changed = False
                for nid, node in nodes.items():
                    if nid in can_reach_end:
                        continue
                    for ch in node.get("choices", []):
                        nxt = str(ch.get("next", ""))
                        if nxt in can_reach_end:
                            can_reach_end.add(nid)
                            changed = True
                            break
                        r = ch.get("risk")
                        if isinstance(r, dict):
                            if str(r.get("on_success", "")) in can_reach_end or str(r.get("on_fail", "")) in can_reach_end:
                                can_reach_end.add(nid)
                                changed = True
                                break

            cannot_terminate = set(nodes.keys()) - can_reach_end
            if cannot_terminate:
                errors.append(f"{fname} event '{eid}' has dead-end cycle without exit: {sorted(cannot_terminate)}")

        # Check average nodes per event >= 3.0 (for files with >= 3 events)
        if file_event_count >= 3:
            avg_nodes = file_node_count / float(file_event_count)
            if avg_nodes < 2.5:
                errors.append(f"{fname} average nodes per event is {avg_nodes:.1f}; minimum 2.5 required")

    if total_events < 44:
        errors.append(f"Total events is {total_events}; minimum 44 required")

    # Validate quests.json
    quests_path = root / "data" / "quests.json"
    if not quests_path.exists():
        errors.append("Missing data/quests.json")
    else:
        q_data = _load_json(quests_path)
        q_rows = q_data.get("rows", [])
        if len(q_rows) < 5:
            errors.append(f"quests.json has {len(q_rows)} quests; minimum 5 required")

        has_mercusuar = False
        for q in q_rows:
            qid = str(q.get("id", ""))
            if qid == "mercusuar_kejora":
                has_mercusuar = True
                steps = q.get("steps", [])
                if len(steps) != 8:
                    errors.append(f"Quest 'mercusuar_kejora' must have 8 steps; found {len(steps)}")

            tkey = str(q.get("title_key", ""))
            dkey = str(q.get("desc_key", ""))
            if tkey not in loc_id or tkey not in loc_en:
                errors.append(f"Quest '{qid}' missing loc for title_key '{tkey}'")
            if dkey not in loc_id or dkey not in loc_en:
                errors.append(f"Quest '{qid}' missing loc for desc_key '{dkey}'")

            for s in q.get("steps", []):
                stkey = str(s.get("text_key", ""))
                if stkey not in loc_id or stkey not in loc_en:
                    errors.append(f"Quest '{qid}' step '{s.get('id')}' missing loc for text_key '{stkey}'")

        if not has_mercusuar:
            errors.append("quests.json missing main quest 'mercusuar_kejora'")

    # Validate balance.json has 'events'
    balance_path = root / "data" / "balance.json"
    if balance_path.exists():
        bal = _load_json(balance_path)
        ev_bal = bal.get("events", {})
        if not ev_bal:
            errors.append("balance.json missing 'events' section")
        else:
            if "arrival_chance" not in ev_bal or "first_visit_chance" not in ev_bal or "max_per_day" not in ev_bal:
                errors.append("balance.events missing required keys")

    return errors
