"""產生 skills/summon/mobs/*.svg。改下面的 8×8 格子或顏色後重跑：python3 tools/build_mobs.py
每個字母對應 palette 裡的一個顏色，_ 是透明。"""
import os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "skills", "summon", "mobs")
MOBS = {
 "creeper": ("苦力怕", {"a":"#55c22e","b":"#3d9a26","c":"#2f7a1e","k":"#111111","m":"#2b2b2b"}, [
  "abaacaba","bacaabac","akkbakka","bkkabkkb","acakkaca","cakkkkab","abkmmkba","bakackaa"]),
 "villager": ("村民", {"t":"#b08066","s":"#c59478","d":"#4b3221","w":"#ffffff","g":"#2f8f3a","n":"#a06a52","N":"#85563f"}, [
  "tttttttt","ssssssss","sdddddds","swgssgws","sssnnsss","sssnnsss","sssnnsss","sssNNsss"]),
 "allay": ("悅靈", {"l":"#8ff0ff","m":"#4fc9f0","e":"#2554b5","w":"#ffffff"}, [
  "_mmmmmm_","mllllllm","mllllllm","mewllewm","meelleem","mllllllm","_mllllm_","__mmmm__"]),
 "iron_golem": ("鐵魔像", {"i":"#d8d2c8","s":"#b9b2a6","D":"#6e6760","r":"#c0392b","n":"#c9c1b4","N":"#a39b8f","v":"#4f8a2c"}, [
  "iiiiiiii","isiiiisi","iDDDDDDi","irDiiDri","viinNiii","viinNisi","ivinNiii","ivissiii"]),
 "wolf": ("狼", {"W":"#e9e6e2","p":"#b78c7a","g":"#c9c4be","k":"#2a2a2a","r":"#c0392b"}, [
  "Wp____pW","WWWWWWWW","WWWWWWWW","WkWWWWkW","gWWWWWWg","_gWWWWg_","_gWkkWg_","_rrrrrr_"]),
 "explosion": ("爆炸", {"y":"#ffd23f","o":"#ff8c1a","r":"#e63b1f","w":"#fff6d6"}, [
  "__y__o__","_oryory_","yrywwyro","_owwwwo_","_ywwwwy_","orywwyry","_yroyro_","__o__y__"]),
}
def rects(grid, pal, x0, y0, cell):
    assert len(grid)==8, grid
    by={}
    for r,row in enumerate(grid):
        assert len(row)==8, (row,len(row))
        for c,ch in enumerate(row):
            if ch=="_": continue
            by.setdefault(ch,[]).append(f"M{x0+c*cell} {y0+r*cell}h{cell}v{cell}h-{cell}z")
    return "".join(f'<path fill="{pal[ch]}" d="{"".join(d)}"/>' for ch,d in by.items())
os.makedirs(OUT, exist_ok=True)
cell=24; x0=(680-8*cell)//2; y0=16; H=y0+8*cell+16
for key,(zh,pal,grid) in MOBS.items():
    svg=(f'<svg xmlns="http://www.w3.org/2000/svg" width="100%" viewBox="0 0 680 {H}" role="img"><title>{zh}</title><desc>8×8 像素的{zh}</desc>'
         f'<g shape-rendering="crispEdges">{rects(grid,pal,x0,y0,cell)}</g></svg>\n')
    open(os.path.join(OUT,f"{key}.svg"),"w",encoding="utf-8").write(svg)
print("ok", sorted(os.listdir(OUT)))
