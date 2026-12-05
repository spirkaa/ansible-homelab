import pathlib
import sys

import jinja2

src = pathlib.Path("roles/vps/templates/check_wg.sh.j2").read_text()
out = jinja2.Template(src).render(
    ansible_managed="TEST",
    wg_watchdog_interface=sys.argv[1],
    wg_watchdog_handshake_timeout=sys.argv[2],
    wg_watchdog_restart_cmd=sys.argv[3],
    wg_watchdog_log_tag=sys.argv[4],
)
pathlib.Path(sys.argv[5]).write_text(out)
