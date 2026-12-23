# Paints over the kitchen things and planets and saves them whole, so their point of use stays where the code expects it.
import cv2,numpy as np
from post import paint
out='/home/user/envoy-game/game-SPOILERS/hd/spr/'
N={'pot_stir':'cook_stir','pot_skim':'cook_skim','pot_taste':'cook_taste','pan':'cook_pan','board':'cook_board','t_knife':'cook_knife','t_spoon':'cook_spoon','t_skimmer':'cook_skimmer','t_ladle':'cook_ladle','t_salt':'cook_salt','p_giant':'planet_giant','p_sea':'planet_sea','p_ice':'planet_ice'}
for k,o in N.items():
    a=cv2.imread(k+'.png',-1); al=a[...,3]; rgb=paint(a[...,:3],1,1.12,1.10,1.0,keep=.5); f=.6667 if k[0]!='p' or k in('pan','pot_stir','pot_skim','pot_taste') else 520/900
    p=np.dstack([rgb,al]).astype(np.float32); p[...,:3]*=p[...,3:]/255; p=cv2.resize(p,None,fx=f,fy=f,interpolation=cv2.INTER_AREA); p[...,:3]/=np.maximum(p[...,3:],1)/255
    cv2.imwrite(out+o+'.png',np.clip(p,0,255).astype(np.uint8)); print(o,p.shape)
