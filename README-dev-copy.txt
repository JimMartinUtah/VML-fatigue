VML-dev: a private working copy of the Virtual Muscle Lab
=========================================================

Copied from github.com/jimmartinutah/VML (commit fa3707e, "FL2", Sept 22 2026)
on Dec 7 2026. The live site (jimmartinutah.github.io/VML) is not affected by
anything you do in this folder.

What makes this copy local-only
- It has no Git connection to GitHub, so nothing here can be pushed to the live repo.
- The GitHub/Azure deployment workflows (.github folder) were left out, so it
  never publishes anywhere.
- It runs on a server bound to "localhost", which only this computer can open.

To run it
- Double-click "Start VML-dev.bat". Your browser opens the lab (first load takes
  a little while as Python starts up in the browser).
- Close the black window to stop it.

To change it
- All of the model and interface is in app.py. Edit that file, then stop and
  restart the lab; the launcher copies app.py into app.json (the file the
  browser loads) every time it starts.
- If a change does not appear, do a hard refresh in the browser (Ctrl+F5).
