import json
P='/home/user/envoy-game/game-SPOILERS/maps.json'; U=json.load(open('/tmp/work/life/uses.json')); d=json.load(open(P)); M=d['maps']
class R:
    def __init__(s,k,base):
        s.m=M[k]; s.g=[[base]*32 for _ in range(25)]; s.sp=[]; s.rc=[]
    def fill(s,c,x0,y0,x1,y1):
        for y in range(y0,y1+1):
            for x in range(x0,x1+1): s.g[y][x]=c
    def put(s,img,cx,base,solid=True):
        _,w,h,r=U[img][0]; x=round(cx*24-w/2,1); y=round(base*24-h,1); s.sp.append({'img':img,'x':x,'y':y,'w':w,'h':h})
        if solid and r: s.rc.append([round(r[0]+x/24,2),round(r[1]+y/24,2),round(r[2]+x/24,2),round(r[3]+y/24,2)])
    def prop(s,id,img,cx,base,cond):
        _,w,h,r=U[img][0]; s.m['ents']=[e for e in s.m['ents'] if e['id']!=id]
        rw=w/24-.2; rh=(r[3]-r[1]) if r else .5
        s.m['ents'].append({'id':id,'kind':'prop','img':img,'x':round(cx-rw/2,2),'y':round(base-rh,2),'w':round(rw,2),'h':round(rh,2),'sw':w,'sh':h,'if':cond})
    def look(s,id,node,label,x,y,w):
        s.m['ents']=[e for e in s.m['ents'] if e['id']!=id]+[{'id':id,'kind':'zone','x':x,'y':y,'w':w,'h':0.8,'node':node,'label':label}]
    def done(s):
        ship=[q for q in s.m['sprites'] if q['img']=='ship_wren'][0]
        old=s.m['sprites'][0]; s.sp=[{**{k:v for k,v in old.items() if k not in('img','x','y','w','h')},**q} for q in s.sp]
        s.m['sprites']=s.sp+[ship]; s.m['rects']=s.rc+[[12.9,16.52,19.1,21]]; s.m['ground']=''.join(''.join(r) for r in s.g)
r=R('r_sedge','a')
r.fill('u',24,0,25,24); r.fill('b',26,0,28,24); r.fill('r',29,0,31,24); r.fill('u',0,22,25,22); r.fill('r',0,23,25,24); r.fill('b',26,22,28,24); r.fill('b',15,11,16,21); r.fill('b',15,21,25,21); r.fill('u',12,11,14,11); r.fill('u',17,11,23,11)
r.put('maren_house',7.2,6.3); r.put('fish_rack',21.2,5.9); 
for y in (7.6,13.4,20.6): r.put('mooring_post',29.1,y,False)
r.put('boat_long',30.5,8.6,False); r.put('boat_small',30.4,14.6,False); r.put('boat_long',30.5,22.2,False)
r.put('shell_lantern',25.4,9.4,False); r.put('shell_lantern',25.4,18.4,False); r.put('basket_pile',23.4,20.4); r.put('basket_pile',5.3,13.4); r.put('mangrove_a',1.4,10.5,False); r.put('mangrove_b',1.6,16.5,False); r.put('mangrove_a',3.4,21.6,False)
for x,y in ((6.5,24.4),(9.6,24.9),(19.6,24.6),(23.4,24.9)): r.put('reed_clump_a' if x<10 else 'reed_clump_b',x,y,False)
r.put('tide_pole',28.7,4.6,False)
r.look('l_rack','evr_sedge_1','Look',19.4,6.1,3.4); r.look('l_moor','evr_sedge_2','Look',27.6,13.2,1.4); r.done()
r=R('r_oum','f')
r.fill('c',0,0,31,1); r.fill('e',0,2,31,3); r.fill('q',0,4,3,24); r.fill('q',28,12,31,24); r.fill('e',0,9,2,15); r.fill('y',15,11,16,21); r.fill('y',9,12,22,12)
r.put('shell_hut_a',7,6.4); r.put('weaver_awning',22.6,6.0); r.put('pool_bright',5.6,20.6); r.put('salt_rock_a',3.6,10.6); r.put('salt_rock_a',28.3,13.8); r.put('salt_rock_a',28.5,20.4)
r.put('oumi_lantern',9.6,19.6); r.put('oumi_lantern',22.6,21.4); r.put('oumi_lantern',26.3,8.6)
for x,y in ((3.4,14.6),(10.4,22.4),(24.6,22.2),(27.4,17),(12.0,5.6)): r.put('glow_flowers',x,y,False)
r.put('shell_bench',25.0,19.4); r.put('water_jars',4.2,8.4); r.put('tideglass_shard',27.8,16.2)
r.look('l_pool','evr_oum_1','Look',4.2,20.7,2.8); r.look('l_shard','evr_oum_2','Look',27.0,16.3,1.6); r.done()
r=R('r_kiln','B')
r.fill('R',0,0,2,24); r.fill('R',29,0,31,24); r.fill('R',0,23,31,24); r.fill('L',0,1,31,2)
for i in range(10): r.put('lava_canal',1.7+i*3.42,3.4,False)
r.put('anvil_house_a',6.9,6.9); r.put('anvil_house_b',24.4,6.4); r.put('history_stele',5,16.4); r.put('basalt_bench',5,12.6); r.put('basalt_bench',27,13.4)
r.put('brass_lamp',11.7,21.2); r.put('brass_lamp',20.3,21.2); r.put('brass_lamp',4.0,9.6); r.put('brass_lamp',28.2,9.8); r.put('ash_tree_a',28.1,17.6); r.put('ash_tree_a',3.6,20.8); r.put('ash_tree_b',7.6,21.4)
r.put('market_brazier',25.8,20.6)
for x,y in ((1.4,8),(30.4,7),(1.3,18.5),(30.6,20.5),(1.5,24.2),(29.4,24.4),(11,24.8),(21,24.7)): r.put('basalt_columns_a' if x<16 else 'basalt_columns_b',x,y,False)
r.look('l_stele','evr_kiln_1','Read',4.2,16.5,1.6); r.look('l_braz','evr_kiln_2','Look',24.4,20.7,2.8); r.done()
r=R('r_halcyon','S')
r.fill('D',3,4,28,22); r.fill('W',3,4,11,6); r.fill('W',20,4,28,6); r.fill('W',3,17,8,22); r.fill('D',15,23,16,24)
r.put('raft_house_a',6.9,6.3); r.put('raft_house_c',24.3,6.2)
for x in (4.4,7.0,9.6,12.2,19.8,22.4,25.0,27.6): r.put('raft_rail',x,23.4,False)
r.put('fish_drying',26.8,20.4); r.put('wind_harp',4.2,13.4); r.put('wind_harp',27.8,14.4); r.put('planter_boat',5.0,20.6); r.put('planter_boat',9.4,21.6); r.put('signal_mast',28,9.4)
for x,y in ((1.4,8.6),(30.6,11.8),(1.2,19.6),(30.5,20.2)): r.put('lantern_buoy',x,y,False)
r.put('net_float',30.4,5.6,False); r.put('net_float',1.3,14.0,False); r.put('mooring_post',2.6,16.6,False); r.put('mooring_post',29.3,17,False)
r.look('l_harp','evr_halcyon_1','Listen',3.6,13.5,1.4); r.look('l_plant','evr_halcyon_2','Look',3.6,20.7,2.8); r.done()
r=R('r_gala','P')
r.fill('N',0,0,31,3); r.fill('N',0,0,2,24); r.fill('N',29,0,31,24); r.fill('N',0,23,31,24); r.fill('I',15,11,16,21)
r.put('stall_a',6.6,6.2); r.put('stall_c',24.4,6.4)
for x in (11.4,20.4): r.put('bunting_pole',x,6.2)
r.put('lantern_string',13.6,4.4,False); r.put('lantern_string',18.2,4.4,False)
r.put('giant_pot',26.4,20.6); r.put('market_brazier',4.9,16.4); r.put('cactus_bloom',4.2,11.6); r.put('cactus_bloom',28,14.6); r.put('sand_skiff',5.0,21.6,False); r.put('bunting_pole',10.6,21.6); r.put('bunting_pole',21.4,21.6); r.put('lantern_string',8.0,18.8,False)
for x,y in ((1.2,9),(30.6,10),(1.0,19.5),(30.8,21)): r.put('cactus_bloom',x,y,False)
r.put('canyon_rock_a',2.0,4.2,False); r.put('canyon_rock_b',30.4,4.6,False)
r.look('l_pot','evr_gala_1','Look',25.0,20.7,2.8); r.look('l_stall','evr_gala_2','Look',4.8,6.3,3.4); r.done()
r=R('r_verdance','J')
r.fill('M',4,5,27,21); r.fill('C',15,9,16,21); r.fill('C',6,11,25,12)
r.put('camp_quarters',23.8,10.6)
for i,(n,x,y) in enumerate((('camp_lab',8.2,10.6),('camp_comms',16,8.6),('solar_petal',5.0,16.6),('solar_petal',27.0,16.8),('sample_station',6.0,20.8),('supply_crates',25.4,20.8))): r.prop('v%d'%i,n,x,y,'!op_verdance')
for x,y,i in ((1.3,8.6,'a'),(30.6,9.4,'b'),(1.0,16,'c'),(30.9,17,'a'),(1.6,23.6,'b'),(30.2,24.2,'c')): r.put('tree_mid_'+i,x,y,False)
r.put('fern_a',9.6,22.6,False); r.put('fern_b',22.2,22.6,False); r.put('fern_a',3.7,13.6); r.put('glow_bloom_a',12.0,14.6,False); r.put('glow_bloom_a',28.2,12.8,False); r.put('glow_bloom_a',19.6,24,False); r.put('survey_marker',20.4,14.6)
r.look('l_petal','evr_verdance_1','Look',4.2,16.7,1.6); r.look('l_stat','evr_verdance_2','Look',5.2,20.9,1.6)
for e in r.m['ents']:
    if e['id'] in('l_petal','l_stat'): e['if']='!op_verdance'
r.done()
for k in ('r_sedge','r_oum','r_kiln','r_halcyon','r_gala','r_verdance'):
    m=M[k]
    assert len(m['ground'])==800 and len(set(m['ground']))<=8
json.dump(d,open(P,'w'),ensure_ascii=False,separators=(',',':'))
