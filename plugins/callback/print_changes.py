# callback_plugins/changed_only.py
from __future__ import annotations
from collections import defaultdict
from ansible.plugins.callback import CallbackBase

DOCUMENTATION = r"""
callback: changed_only
type: aggregate
short_description: Print only changed tasks at the end
description:
  - Collects tasks with changed=true and prints one line per task at the end.
  - Silence if nothing changed.
"""

class CallbackModule(CallbackBase):
    CALLBACK_VERSION = 2.0
    CALLBACK_TYPE = "aggregate"
    CALLBACK_NAME = "changed_only"
    CALLBACK_NEEDS_WHITELIST = True  # needed for older Ansible

    def __init__(self):
        super().__init__()
        # key=(role, task_name) -> set(hosts)
        self.changed = defaultdict(set)

    def v2_runner_on_ok(self, result):
        self._record_if_changed(result)

    def v2_runner_item_on_ok(self, result):
        self._record_if_changed(result)

    def v2_playbook_on_stats(self, stats):
        if not self.changed:
            return  # print absolutely nothing if no changes
        # group by role, then task by name
        for role in sorted({k[0] for k in self.changed.keys()}, key=lambda r: (r is None, (r or "").lower())):
            tasks = [(t, self.changed[(role, t)]) for (r, t) in self.changed.keys() if r == role]
            for task_name, hosts in sorted(tasks, key=lambda x: x[0].lower()):
                host_list = self._compact(sorted(hosts))
                if role:
                    self._display.display(f"[{role}] {task_name} — {host_list}")
                else:
                    self._display.display(f"{task_name} — {host_list}")

    # ---- helpers ----
    def _record_if_changed(self, result):
        try:
            task = result._task
            is_debug_task = task.action == 'debug'
            
            # For debug tasks, always record them (they don't have changed=true)
            # For other tasks, only record if changed=true
            if not is_debug_task and not result._result.get("changed", False):
                return
                
            name = (task.get_name() or "(unnamed task)").strip()
            role = None
            try:
                r = getattr(task, "_role", None)
                role = r.get_name() if r else None
            except Exception:
                role = None
            host = result._host.get_name()
            
            # For debug tasks, append the message to the task name
            if is_debug_task and 'msg' in result._result:
                msg = result._result['msg']
                if isinstance(msg, list):
                    msg = ', '.join(str(m) for m in msg)
                name = f"{name}: {msg}"
            
            self.changed[(role, name)].add(host)
        except Exception as e:
            self._display.vvv(f"changed_only error: {e}")

    def _compact(self, hosts, max_hosts=3):
        return ", ".join(hosts) if len(hosts) <= max_hosts else \
               ", ".join(hosts[:max_hosts]) + f", +{len(hosts)-max_hosts} more"
