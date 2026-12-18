# Contributions

Players' spawn data codes (from **Contribute data** in game, posted with the "Spawn data" issue form).
Save each code as a text file here (one file per issue, e.g. `issue-12.txt`; the whole issue text is fine,
the tool finds the code in it), then run:

    node tools/merge_contributions.js contributions FantasyGlassSpotter_Data/Community.lua

A spot is added when at least 2 players reported it, or one player saw it at least 5 times
(`--min-players` and `--min-sightings` change this). Mobs the database doesn't know get the name and
levels most players reported. Respawn times are the median of everyone's measurements (3 or more).
