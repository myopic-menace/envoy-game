# Paints over the renders, trims them, and puts them in the game at the size they're seen.
import cv2,numpy as np
from post import paint
out='/home/user/envoy-game/game-SPOILERS/hd/spr/'
W={'spoon':64,'jar':48,'tag':64,'coil':64,'cutting':50,'bun':64,'tomato':64,'star':56,'plate':64,'sideboard':560,'table':330}
N={'sideboard':'wren_sideboard','table':'wren_games'}
for k,w in W.items():
    a=cv2.imread(k+'.png',-1); al=a[...,3]; big=k in N
    rgb=paint(a[...,:3],2 if big else 1,1.1,1.08,1.12 if big else 1.0,keep=.5)
    ys,xs=np.where(al>8); a=np.dstack([rgb,al])[ys.min():ys.max()+1,xs.min():xs.max()+1].astype(np.float32)
    h=round(a.shape[0]*w/a.shape[1]); p=a.copy(); p[...,:3]*=p[...,3:]/255; p=cv2.resize(p,(w,h),interpolation=cv2.INTER_AREA); p[...,:3]/=np.maximum(p[...,3:],1)/255
    o=N.get(k,'k_'+k); cv2.imwrite(out+o+'.png',np.clip(p,0,255).astype(np.uint8)); print(o,w,h)
