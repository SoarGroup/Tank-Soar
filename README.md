# Tank-Soar

TankSoar agents generated from English statements with the Soar-Lean-Agents pipeline, and the
TankSoar environment they run in.

| Folder | Contents |
|---|---|
| `environment/` | The Eaters/TankSoar environment (Gridmap2D, Java), copied from SoarGroup/Domains-Eaters-TankSoar at c33ad98 (27 Jun 2024), with one fix for Soar 9.6 (agents are seeded one by one). Includes the bundled TankSoar agents (`agents/tanksoar`), maps (`config/maps/tanksoar`) and the VisualSoar template with the input/output datamap. |
| `scripts/` | `TankSoar.bat` (Windows, GUI): `scripts\TankSoar.bat <SoarSuite folder> [config]`; needs Java 8 or later and uses the prebuilt `bin/TankSoar.jar`; `tanksoar.ico` for a desktop shortcut. `build.sh` and `run-headless.sh` (Linux/Mac, tested on Linux with Soar 9.6.5) need `SOAR_HOME` set to a SoarSuite 9.6.x folder and a Java JDK. |
| `bin/` | `TankSoar.jar`: the environment compiled for Java 8 (rebuild with `scripts/build.sh` after changing `environment/src`). |
| `config/` | Run configurations: `tanksoar-gui.cnf` (the default map, for the GUI), `headless-example.cnf`. |
| `docs/` | `TankSoar-IO-and-Actions.md` (input-link, output-link, actions and game rules from the code and the tutorial, and what they mean for generating agents from English); the Soar Tutorial Part III (TankSoar). |

TankSoar is not part of the SoarSuite 9.6.4/9.6.5 downloads, so it is kept here.

Quick start (Linux):
```
export SOAR_HOME=/path/to/SoarSuite_9.6.5-Multiplatform
scripts/build.sh
scripts/run-headless.sh config/headless-example.cnf
```
