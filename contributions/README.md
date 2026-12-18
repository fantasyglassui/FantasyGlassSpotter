# Contributions

Players' spawn data codes (from **Contribute data** in game, posted with the "Spawn data" issue form).
Save each code as a text file here (one file per issue, e.g. `issue-12.txt`; the whole issue text is fine,
the tool finds the code in it), then run:

    node tools/review_contributions.js contributions review.html     (look it over in a browser)
    node tools/merge_contributions.js contributions FantasyGlassSpotter_Data/Community.lua

A spot is added when at least 2 players reported it, or one player saw it at least 5 times
(`--min-players` and `--min-sightings` change this, for both tools). Mobs the database doesn't know get the
name and levels most players reported. Respawn times are the median of everyone's measurements (3 or more).
A patrol is added when 2 players walked the same path; a database spot is removed when 2 players found it
empty again and again. The review page shows all of it on each zone, before you merge.
