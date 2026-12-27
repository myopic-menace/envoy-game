# SPOILERS. Makes Director Okonkwo in three paintings match her portrait: dark skin, short white hair.
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
S=4
def mask(size, polys, blur):
    m=Image.new('L',(size[0]*S,size[1]*S)); d=ImageDraw.Draw(m)
    for p in polys: d.polygon([(x*S,y*S) for x,y in p],fill=255)
    return np.asarray(m.resize(size,Image.LANCZOS).filter(ImageFilter.GaussianBlur(blur)),float)[...,None]/255
def skin(a,m,keep,mul):
    lum=(a*[.3,.59,.11]).sum(-1,keepdims=True)
    dark=np.clip((lum/255)**1.25*255*np.array(mul),0,255)
    return a*(1-m*keep)+dark*m*keep
def bun(a,m,dx,dy):
    return a*(1-m)+np.roll(a,(-dy,-dx),(0,1))*m
def do(src,dst,box,skins,buns,shift,mul,only=None):
    im=Image.open(src).convert('RGB'); c=im.crop(box); size=c.size
    a=np.asarray(c,float)
    if buns: a=bun(a,mask(size,buns,.8),*shift)
    sat=(a.max(-1)-a.min(-1))/np.maximum(a.max(-1),1)
    warm=np.clip((sat-only[0])/only[1],0,1)*(a[...,0]>=a[...,2]) if only else np.ones(sat.shape)
    warm=np.asarray(Image.fromarray((warm*255).astype('uint8')).filter(ImageFilter.GaussianBlur(.6)),float)[...,None]/255
    a=skin(a,mask(size,skins,.7),warm,mul)
    im.paste(Image.fromarray(a.clip(0,255).astype('uint8')),box[:2]); im.save(dst,quality=93,subsampling=0)
    return im
