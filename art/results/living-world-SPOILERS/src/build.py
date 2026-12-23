import cv2,numpy as np,glob,os,json,sys
sys.path.insert(0,'/tmp/work/life'); G='/home/user/envoy-game/game-SPOILERS/'; R=G+'hd/room/'
MAN={ # screen coordinates (room painting is offset by 32,8). l lamp, f fire, c cool glow, w water ellipse, q water rect, s stars rect, p steam, k sparks, j sun shaft
'lume_tide_house':dict(w=[(319,208,86,72)],l=[(57,184),(580,184)]),
'lume_nursery':dict(w=[(x,y,48,30) for x in(161,320,480) for y in(145,250)],l=[(x,y,30) for x in(161,320,480) for y in(143,248)]+[(153,51),(295,42),(528,46)]),
'lume_boat_workshop':dict(q=[(240,34,404,112)],l=[(158,41),(320,39),(518,41)]),
'lume_maren_home':dict(l=[(140,73),(452,73),(503,138)],w=[(515,68,34,34)]),
'keeper_home':dict(w=[(322,234,44,24)],l=[(125,157),(145,53),(505,50),(478,150)]),
'weaver_workshop':dict(l=[(150,52),(430,58),(93,253),(568,255)]),
'dab_home':dict(f=[(318,74,46)],l=[(81,162),(81,232),(81,305),(492,130),(138,58),(542,58)],p=[(300,60)]),
'kesh_tent':dict(l=[(142,92),(500,92),(260,133),(98,145),(466,230),(122,180)]),
'salt_shed_room':dict(l=[(112,228),(506,183),(207,80)]),
'old_shore_chamber':dict(w=[(320,250,262,118)],c=[(320,156,60,'8ff0e4')],l=[(71,180),(546,145),(130,62),(510,62)]),
'night_school_room':dict(l=[(183,40,80),(320,38,80),(457,40,80),(118,92),(520,92)]),
'schoolroom_raft':dict(j=[(110,60),(195,60)]),'auren_home':dict(j=[(300,70)],l=[(68,120),(546,118)]),
'harbour_office_room':dict(j=[(95,75)],c=[(425,156,34,'c9a0ff')]),'sail_loft_room':dict(j=[(110,70),(220,70)]),
'council_dome_room':dict(w=[(320,214,50,18)],j=[(105,70),(320,60),(505,70)]),
'dive_bell_room':dict(c=[(318,60,90,'5fd8ff')],l=[(210,86),(428,86)]),
'kelp_cathedral':dict(q=[(32,8,608,392)],air='bubbles'),'choir_hall':dict(q=[(32,8,608,392)],air='bubbles'),
'reach_round':dict(q=[(46,20,594,372)],air='bubbles'),'reach_heart':dict(q=[(46,20,594,372)],air='bubbles',c=[(320,185,80,'c8b4ff')]),
'arena':dict(),'skiff_garage':dict(l=[(510,222)]),'game_parlour':dict(l=[(352,160)]),'contest_kitchen':dict(l=[(85,258),(192,258)],p=[(110,165),(430,165)]),
'judges_room':dict(l=[(207,145)]),'nim_burrow_hall':dict(f=[(320,192,60)],c=[(100,102,34,'ffc060'),(155,92,34,'70e0ff'),(195,90,34,'ff90b0'),(427,90,34,'90f090'),(485,97,34,'ffc060'),(540,107,34,'ff90b0')]),
'nim_workshop':dict(l=[(297,166)],p=[(507,220)]),'rival_caravan':dict(l=[(472,153)]),
'c_corridor':dict(s=[(412,42,498,84)]),'c_dock':dict(s=[(458,44,526,88)]),'c_market':dict(s=[(270,36,370,72)]),'c_office':dict(s=[(268,26,374,62),(500,30,560,92)],l=[(277,108)]),'c_quarters':dict(s=[(276,40,364,74)],l=[(323,195)]),'c_observation':dict(s=[(78,32,562,72)],l=[(97,190)]),
'v_auction':dict(),'v_corridor':dict(),'v_dock':dict(),'v_market':dict(),'v_office':dict(s=[(512,24,564,72)]),'v_quarters':dict(l=[(335,182)]),
'greenhouse':dict(j=[(100,60),(190,60),(280,60),(370,60)],l=[(566,256)]),'heart_chamber':dict(c=[(320,60,150,'ffb070'),(320,195,60,'ffb070')],air='embers'),
'clinker_field':dict(air='storm',c=[(320,232,70,'9ac8ff')]),'clinker_plain':dict(air='storm'),'clinker_hollow':dict(c=[(200,90,120,'8a70ff'),(440,90,120,'70c0ff'),(320,150,60,'ff90e0')],air='spark'),
'weekend_green':dict(s=[(32,8,608,66)],l=[(373,57,60)],air='fire'),'vault_interior':dict(c=[(320,60,110,'a890ff')],air='spark'),'vault_inner':dict(c=[(320,40,70,'a0c0ff')],air='spark'),
'source_chamber':dict(c=[(320,172,70,'70f0d8')],air='spark'),'ship_interior':dict(s=[(66,30,158,62),(236,28,404,74),(430,30,524,62)],c=[(94,265,50,'50f0e0'),(320,60,70,'60c8ff')]),
'wren_observation':dict(s=[(128,38,514,114)]),'wren_galley':dict(s=[(366,42,504,78)]),'wren_gallery':dict(),'wren_garden':dict(),
'hathe_hall_of_measures':dict(q=[(286,30,354,140),(508,30,594,250)]),'hathe_weir_chamber':dict(q=[(88,32,556,52)]),'great_hall':dict(j=[(170,60),(470,60)],l=[(207,105),(365,105)]),
'assembly_antechamber':dict(j=[(110,70),(230,70)]),'assembly_floor':dict(j=[(120,66),(320,66),(520,66)]),'hearing_room':dict(j=[(130,66),(520,66)]),'observation_hide_room':dict(c=[(315,125,110,'ffd8a0')]),
'canopy_platform':dict(j=[(330,40)]),'outpost_interior':dict(j=[(505,70)],l=[(188,127)]),'academy_classroom':dict(j=[(120,60),(60,60)],c=[(278,72,90,'60e0ff')]),'relay_station':dict(s=[(418,48,480,106)]),
'lab_room':dict(l=[(320,54,60)]),'quarters_room':dict(),'mess_room':dict(p=[(256,58),(343,172)]),'comms_room':dict(c=[(320,42,44,'ff5040')],p=[(440,155)]),
'foundry_floor':dict(f=[(366,62,110)],k=[(366,112)],air='embers'),'refuge':dict(k=[(318,190)],air='embers'),'speakers_chamber':dict(f=[(68,130),(68,190),(572,130),(572,190),(570,240)],air='embers'),'brink_common':dict(p=[(142,40)]),
}
NOAUTO={'arena','contest_kitchen','game_parlour','judges_room','keeper_home','dab_home','kesh_tent','lume_boat_workshop','lume_maren_home','lume_nursery','lume_tide_house','night_school_room','nim_burrow_hall','nim_workshop','rival_caravan','sail_loft_room','salt_shed_room','skiff_garage','weaver_workshop','harbour_office_room','schoolroom_raft','auren_home','council_dome_room','old_shore_chamber','c_corridor','c_dock','c_market','c_office','c_quarters','c_observation','v_auction','v_corridor','v_dock','v_market','v_office','greenhouse','great_hall','outpost_interior','quarters_room','lab_room','observation_hide_room','weekend_green'}
from rooms import warm
def hexc(c): return '%02x%02x%02x'%tuple(int(255*min(1,x)) for x in c)
out={}; th=[]
for f in sorted(glob.glob(R+'*.jpg')):
    n=os.path.basename(f)[:-4]; raw=cv2.resize(cv2.imread(f),(576,384),interpolation=cv2.INTER_AREA); im=raw.astype(np.float32)/255; lum=float(im.mean()); d=MAN.get(n,{}); L=[]
    for x,y,*r in d.get('l',[]): L.append([x-32,y-8,r[0] if r else 38,'ffcf80','l'])
    for x,y,*r in d.get('f',[]): L.append([x-32,y-8,r[0] if r else 50,'ff9440','f'])
    for x,y,r,c in d.get('c',[]): L.append([x-32,y-8,r,c,'c'])
    if n not in NOAUTO:
        m=cv2.morphologyEx(warm(im).astype(np.uint8),cv2.MORPH_CLOSE,np.ones((5,5),np.uint8)); c,l,st,ce=cv2.connectedComponentsWithStats(m); A=[]
        for i in range(1,c):
            x,y,w,h,a=st[i]
            if a<10 or a>900 or y+h>352 or x<14 or x+w>562 or max(w,h)>2.6*min(w,h)+3 or a<.45*w*h: continue
            col=im[l==i].mean(0)[::-1]; hot=col[2]<.42 and col[1]<.72
            if col[2]>.80: continue
            A.append((a,[int(ce[i][0]),int(ce[i][1]),int(min(54,20+3.0*np.sqrt(a))),'ff9440' if hot else 'ffcf80','f' if hot else 'l']))
        A.sort(key=lambda t:-t[0]); K=[]
        for a,e in A:
            if all((e[0]-k[0])**2+(e[1]-k[1])**2>260 for k in K+L): K.append(e)
        L+=K[:14]
    e={'lum':round(lum,2),'l':L}
    W=[[x-32,y-8,a,b,0] for x,y,a,b in d.get('w',[])]+[[(a+c)//2-32,(b+q)//2-8,(c-a)//2,(q-b)//2,1] for a,b,c,q in d.get('q',[])]
    if W: e['w']=W
    if 's' in d: e['s']=[[a-32,b-8,c-a,q-b] for a,b,c,q in d['s']]
    for k in 'pkj':
        if k in d: e[k]=[[x-32,y-8] for x,y in d[k]]
    if 'air' in d: e['air']=d['air']
    out[n]=e; o=(raw*.5).astype(np.uint8)
    for x,y,r,c,k in L: cv2.circle(o,(x,y),r,{'l':(0,255,255),'f':(0,90,255),'c':(255,200,0)}[k],1)
    for x,y,a,b,q in e.get('w',[]): (cv2.rectangle(o,(x-a,y-b),(x+a,y+b),(255,120,0),1) if q else cv2.ellipse(o,(x,y),(a,b),0,0,360,(255,120,0),1))
    for x,y,a,b in e.get('s',[]): cv2.rectangle(o,(x,y),(x+a,y+b),(255,0,255),1)
    for k,c in(('p',(255,255,255)),('k',(0,140,255)),('j',(150,255,150))):
        for x,y in e.get(k,[]): cv2.drawMarker(o,(x,y),c,0,14,2)
    cv2.putText(o,n,(6,378),0,.5,(255,255,255),1); th.append(cv2.resize(o,(384,256),interpolation=cv2.INTER_AREA))
S=json.load(open('/tmp/work/life/spr_lights.json'))
for n in('lamp','lamp_jade','oumi_lantern','outpost_lamp','varr_lamp','varr_lamp_hooded','landing_beacon','brass_lamp','lantern_buoy'): S[n]=[min(S[n],key=lambda e:abs(e[1]-.14))] if S.get(n) else [[.5,.14,.3,1,.8,.5]]
S['brass_lamp']=[[.5,.17,.5,1,.6,.25]]; S['lantern_buoy']=[[.5,.28,.5,1,.8,.45]]; S['lamp']=[[.5,.17,.55,1,.82,.5]]; S['lamp_jade']=[[.5,.16,.5,1,.85,.55]]; S['varr_lamp']=[[.5,.05,.5,1,.8,.7]]; S['outpost_lamp']=[[.5,.1,.4,1,.8,.5]]
for n in('burrow_door_a','burrow_door_b'): S[n]=[[.5,.75,.2,1,.7,.35]]
for n in('camp_lab','camp_mess','camp_quarters','camp_store'): S[n]=[[.25,.62,.18,1,.85,.5],[.75,.62,.18,1,.85,.5]]
for n in('dormitory','great_hall','greenhouse','refectory','library'): S[n]=[[.5,.80,.14,1,.8,.4],[.22,.78,.1,1,.8,.4],[.78,.78,.1,1,.8,.4]]
for n in('kesh_stall','shell_hut_a','shell_hut_b','shell_hut_c'): S[n]=[[.5,.76,.2,1,.65,.3]]
for n in('ember_dock',): S[n]=[[.5,.72,.2,1,.7,.35]]
S['foundry_site']=[[.5,.5,.25,1,.45,.15]]; S['ship_wren']=[[.5,.7,.16,1,.7,.35]]; S['tz_house_a']=S['tz_house_b']=S['tz_house_c']=[[.5,.75,.18,1,.85,.5]]; S['seed_store']=[[.5,.62,.3,1,.7,.35]]; S['minder_niche']=[[.5,.72,.22,1,.8,.45]]
S['tunnel_mouth']=[[.5,.55,.3,1,.4,.12]]; S['reed_house_a']=S['old_tent']=[]; S['vault_face']=[[.5,.72,.2,.75,.65,1]]; S['regulator_ruin']=[[.5,.75,.14,.4,.95,1]]; S['holo_sign']=[[.72,.27,.5,.4,1,.95]]; S['light_jelly']=[[.45,.4,.5,.6,.65,1]]; S['glow_coral_a']=[[.5,.5,.45,.75,.45,1]]; S['glow_coral_b']=[[.5,.5,.5,.3,.7,1]]; S['old_anchor_stone']=[[.5,.4,.4,.5,.6,1]]; S['singing_dock']=[[.5,.45,.25,.3,1,.85]]; S['dive_bell']=[[.72,.7,.2,1,.8,.4]]; S['memory_cairn']=[[.5,.6,.35,1,.5,.2]]
S['wardens_office']=[]; S['kesh_stall']=[[.3,.72,.14,1,.75,.35],[.72,.72,.14,1,.75,.35]]
for n in('lava_canal','lava_canal_ns'): S[n]=[[.25,.5,.35,1,.4,.1],[.75,.5,.35,1,.4,.1]] if n=='lava_canal' else [[.5,.25,.6,1,.4,.1],[.5,.75,.6,1,.4,.1]]
S={k:[[round(float(q),3) for q in e] for e in v] for k,v in S.items() if v}
json.dump({'rooms':out,'spr':S},open(G+'life.json','w'),separators=(',',':'))
for p in range(0,len(th),30):
    q=th[p:p+30]; q+=[np.zeros_like(q[0])]*(30-len(q)); cv2.imwrite(f'/tmp/work/life/dbg/b{p//30}.jpg',np.vstack([np.hstack(q[i:i+6]) for i in range(0,30,6)]))
print(len(out),os.path.getsize(G+'life.json'))
