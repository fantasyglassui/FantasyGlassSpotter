# Builds site/map/zones.json: where each zone sits on the website's world map, in map pixels from the top left
# ({ uiMapID: [left, top, right, bottom] }). The map's tiles come from the Fantasy Glass UI website
# (fantasyglassui.com/map, OpenMap's zone art); a pixel there is the world map's (uiMap 947) position * 1002 x 668 * 16.
# Zone rectangles come from the game's UiMapAssignment table (build 1.60.1.70245, from wago.tools) in tools/mapdata.
#   python3 tools/map_zones.py
import csv, json, os
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'site', 'map', 'zones.json')
PX, WW, WH = 16, 1002, 668
rows = list(csv.DictReader(open(os.path.join(HERE, 'mapdata', 'UiMapAssignment.csv'), encoding='utf-8')))
f = lambda r, k: float(r[k])
world = {int(r['MapID']): r for r in rows if r['UiMapID'] == '947'}
zone = {int(r['UiMapID']): r for r in rows if r['OrderIndex'] == '0' and r['UiMapID'] != '947'}

def to_xy(cont, x, y):
    r = world.get(cont)
    if not r: return None
    u = f(r, 'UiMin_0') + (f(r, 'Region_4') - y) / (f(r, 'Region_4') - f(r, 'Region_1')) * (f(r, 'UiMax_0') - f(r, 'UiMin_0'))
    v = f(r, 'UiMin_1') + (f(r, 'Region_3') - x) / (f(r, 'Region_3') - f(r, 'Region_0')) * (f(r, 'UiMax_1') - f(r, 'UiMin_1'))
    return [u * WW * PX, v * WH * PX]

def zone_xy(ui, u, v):
    r = zone.get(ui)
    if not r: return None
    y = f(r, 'Region_4') - u * (f(r, 'Region_4') - f(r, 'Region_1'))
    x = f(r, 'Region_3') - v * (f(r, 'Region_3') - f(r, 'Region_0'))
    return to_xy(int(r['MapID']), x, y)

out = {}
for ui in sorted(zone):
    a, b = zone_xy(ui, 0, 0), zone_xy(ui, 1, 1)
    if not a or not b: continue
    box = [round(min(a[0], b[0]), 1), round(min(a[1], b[1]), 1), round(max(a[0], b[0]), 1), round(max(a[1], b[1]), 1)]
    if box[2] - box[0] < 1 or box[3] - box[1] < 1 or box[0] < 0 or box[1] < 0 or box[2] > 14790 or box[3] > 9690: continue
    out[str(ui)] = box
os.makedirs(os.path.dirname(OUT), exist_ok=True)
json.dump(out, open(OUT, 'w'), separators=(',', ':'))
print(len(out), 'zones')
