import cv2,numpy as np,json,glob,os
R='/home/user/envoy-game/game-SPOILERS/hd/spr/'
WARM='lamp lamp_jade brass_lamp shell_lantern oumi_lantern stone_lantern lantern_buoy lantern_string landing_beacon market_brazier giant_pot varr_lamp varr_lamp_hooded outpost_lamp anvil_house_a anvil_house_b school_house speakers_hall foundry_site elder_house hall_of_measures long_archive weir_gatehouse terrace_house_a terrace_house_b terrace_wall water_clock burrow_door_a burrow_door_b minder_niche tz_house_a tz_house_b tz_house_c seed_store brink_dome_a brink_dome_b brink_hall brink_greenhouse ember_dock tunnel_mouth memory_cairn the_weir ship_wren regulator_ruin camp_lab camp_mess camp_quarters camp_comms camp_store shell_hut_a shell_hut_b shell_hut_c dive_bell kesh_stall reed_house_a wardens_office old_tent dormitory refectory library greenhouse great_hall'.split()
COOL='glow_bloom_a glow_coral_a glow_coral_b light_jelly holo_sign lumen_nest singing_dock vault_face tideglass_shard old_anchor_stone'.split()
out={}
for f in sorted(glob.glob(R+'*.png')):
    n=os.path.basename(f)[:-4]
    if n not in WARM+COOL: continue
    im=cv2.imread(f,cv2.IMREAD_UNCHANGED).astype(np.float32); h,w=im.shape[:2]; a=im[...,3]/255; b,g,r=[im[...,i]/255 for i in range(3)]; mx=np.maximum(np.maximum(r,g),b); mn=np.minimum(np.minimum(r,g),b); s=(mx-mn)/(mx+1e-3)
    if n in WARM:
        warm=(r>.80)&(r>=g)&(g>b*1.12)&(s>.28)&(g>.34)&(a>.8); score=(r*1.0+g*.6-b*.7)*warm
        thr=np.percentile(score[a>.5],97.5) if n not in('lamp','lamp_jade') else .7; m=(score>max(.62,min(thr,1.15)))
    else: m=(mx>.80)&(np.maximum(g,b)>r*1.08)&(a>.6)
    k=max(3,w//40)|1; m=cv2.morphologyEx(m.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((k,k),np.uint8)); m=cv2.dilate(m,np.ones((k,k),np.uint8)); c,l,st,ce=cv2.connectedComponentsWithStats(m)
    L=[]
    for i in range(1,c):
        ar=st[i,4]
        if ar<w*h*.0012: continue
        q=l==i; col=im[...,:3][q&(a>.5)].mean(0)[::-1]; col=col/col.max(); L.append((ar,[round(ce[i][0]/w,3),round(ce[i][1]/h,3),round(min(.5,1.6*np.sqrt(ar)/w),3)]+[round(float(x),2) for x in col]))
    L.sort(key=lambda t:-t[0]); out[n]=[x[1] for x in L[:7]]
json.dump(out,open('/tmp/work/life/spr_lights.json','w'))
from PIL import Image,ImageDraw
ns=list(out); W=Image.new('RGB',(12*150,((len(ns)+11)//12)*160),(30,34,44)); d=ImageDraw.Draw(W)
for i,n in enumerate(ns):
    im=Image.open(R+n+'.png').convert('RGBA'); w0,h0=im.size; im.thumbnail((146,140)); x,y=(i%12)*150,(i//12)*160; W.paste(im,(x,y),im); d.text((x,y+145),n,fill=(255,255,0))
    for u,v,rr,*c in out[n]: px,py=x+u*im.width,y+v*im.height; q=rr*im.width; d.ellipse((px-q,py-q,px+q,py+q),outline=(0,255,255))
W.save('/tmp/work/life/spr.jpg'); print(len(ns),W.size)
