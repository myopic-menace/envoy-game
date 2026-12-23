import cv2,numpy as np
from scipy.interpolate import splprep,splev
c=cv2.imread('art/results/one-ship-SPOILERS/src/crop.png')
P=[(395,33),(420,42),(436,65),(452,105),(461,150),(462,195),(456,238),(466,255),(470,275),(485,292),(494,320),(490,352),(470,385),(435,416),(395,432),(345,440),(336,452),(328,474),(310,490),(285,496),(260,482),(249,458),(240,436),(215,468),(190,488),(170,483),(162,462),(160,428),(150,420),(135,440),(110,451),(80,445),(62,425),(65,395),(74,386),(50,370),(36,340),(35,310),(45,285),(80,255),(130,222),(182,197),(200,165),(235,120),(290,75),(340,48)]
p=np.array(P,np.int32)
z=np.zeros(c.shape[:2],np.uint8); cv2.fillPoly(z,[p],255)
k=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(15,15))
m=np.where(cv2.erode(z,k)>0,1,np.where(cv2.dilate(z,k)>0,np.where(z>0,3,2),0)).astype(np.uint8)
b=np.zeros((1,65));f=np.zeros((1,65))
cv2.grabCut(c,m,None,b,f,4,cv2.GC_INIT_WITH_MASK)
a=(((m==1)|(m==3))*255).astype(np.uint8)
a=cv2.morphologyEx(a,cv2.MORPH_CLOSE,k); a=cv2.morphologyEx(a,cv2.MORPH_OPEN,k)
a=cv2.GaussianBlur(a,(0,0),3); a=((a>140)*255).astype(np.uint8); a=cv2.GaussianBlur(a,(0,0),1)
cv2.imwrite('art/results/one-ship-SPOILERS/src/fly.png',np.dstack([c,a]))
g=np.full_like(c,(0,200,0)); A=a[...,None]/255.; g2=np.full_like(c,(30,20,20))
cv2.imwrite('art/results/one-ship-SPOILERS/src/v.png',np.hstack([(c*A+g*(1-A)).astype(np.uint8),(c*A+g2*(1-A)).astype(np.uint8)]))
