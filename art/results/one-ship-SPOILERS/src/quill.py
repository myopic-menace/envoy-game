# Quill, asleep in the alcove, as the portrait has it.
import cv2,numpy as np
G='game-SPOILERS/hd/'
k=4; q=cv2.imread(G+'face/quill.jpg'); s=352/600; cx,cy,r=487,376,156
m=np.zeros((352*k,352*k),np.uint8)
cv2.ellipse(m,(int(299.5*s*k),int(257*s*k)),(int(160*s*k),int(152.5*s*k)),0,0,360,255,-1)
cv2.fillPoly(m,[(np.array([(200,42),(212,44),(218,70),(232,98),(243,113),(240,125),(217,130),(214,116),(222,108),(196,52)])*s*k).astype(int)],255)
R=1/s*.97; M=np.float32([[R,0,cx-299.5*s*R],[0,R,cy-257*s*R]])
im=cv2.imread(G+'scene/quill_alcove.jpg').astype(np.float32); h,w=im.shape[:2]
big=cv2.warpAffine(q,M,(w,h),flags=cv2.INTER_LANCZOS4).astype(np.float32); big+=(big-cv2.GaussianBlur(big,(0,0),2.2))*1.1
a=cv2.warpAffine(cv2.resize(m,(352,352),interpolation=cv2.INTER_AREA),M,(w,h),flags=cv2.INTER_CUBIC).astype(np.float32)/255
a=np.clip((cv2.GaussianBlur(a,(0,0),1.0)-.3)*2.2,0,1)[...,None]
yy,xx=np.mgrid[0:h,0:w].astype(np.float32); nx,ny=(xx-cx)/r,(yy-cy)/r
top=np.clip(.55-ny*.55,0,1)[...,None]; bot=np.clip((ny-.4)*1.6,0,1)[...,None]; edge=np.clip(nx**2+ny**2,0,1)[...,None]**3
L=big*np.array([.64,.84,1.04])*(.62+.55*top)*(1-.4*edge)+np.array([20,95,190])*bot*.7
glow=np.exp(-((xx-cx)/70)**2-((yy-532)/16)**2)[...,None]*.75
o=im*(1-a)+L*a; o=o*(1-glow)+np.array([90,190,255])*glow
cv2.imwrite('art/results/one-ship-SPOILERS/src/out/quill_alcove.jpg',np.clip(o,0,255).astype(np.uint8),[1,93])
