# Contributions

Players' spawn data codes (from **Contribute data** in game). Most arrive through the website's Send your data
page: the nightly **Players' data** job saves them here as `web-<date>-<id>.txt` (`.cursor` remembers how far it
got). Codes posted with the "Spawn data" issue form, or made from a saved-data file with `tools/saved_code.js`,
go here as text files too (the whole issue text is fine, the tool finds the code in it). Then run:

    node tools/review_contributions.js contributions review.html     (look it over in a browser)
    node tools/merge_contributions.js contributions FantasyGlassSpotter_Data/Community.lua

A spot is added when at least 2 players reported it, or one player saw it at least 5 times
(`--min-players` and `--min-sightings` change this, for both tools). Mobs the database doesn't know get the
name and levels most players reported. Respawn times are the median of everyone's measurements (3 or more).
A patrol is added when 2 players walked the same path; a database spot is removed when 2 players found it
empty again and again. Confirmations (a database spot a player saw the mob at) are all listed, with how many
players; drop counts are added up once 10 corpses were looted; levels need 2 players. The review page shows all of it on each zone, before you merge.
