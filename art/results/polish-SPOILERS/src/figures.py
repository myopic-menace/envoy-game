import sys,os,glob,numpy as np,cv2,ncnn,time
M='/tmp/work/sr/m/models/'
def load(n):
    net=ncnn.Net(); net.opt.num_threads=int(os.environ.get('NT','4')); net.opt.use_fp16_packed=False; net.opt.use_fp16_storage=False; net.opt.use_fp16_arithmetic=False; net.opt.use_bf16_storage=False; net.load_param(M+n+'.param'); net.load_model(M+n+'.bin'); return net
def sr(net,im):  # im uint8 RGB -> 4x float RGB
    p=8; im=cv2.copyMakeBorder(im,p,p,p,p,cv2.BORDER_REPLICATE)
    arr=np.ascontiguousarray((im.astype(np.float32)/255).transpose(2,0,1)); x=ncnn.Mat(arr).clone()
    ex=net.create_extractor(); ex.input('data',x); _,o=ex.extract('output')
    o=np.array(o,copy=True).transpose(1,2,0); return np.clip(o[p*4:-p*4,p*4:-p*4],0,1)
def bleed(rgb,a):
    m=(a<160).astype(np.uint8)
    _,lab=cv2.distanceTransformWithLabels(m,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL)
    ys,xs=np.where(m==0); lut=np.zeros((lab.max()+1,3),np.uint8); lut[lab[ys,xs]]=rgb[ys,xs]
    out=rgb.copy(); mm=m==1; out[mm]=lut[lab[mm]]; return out
def fig(net,path,mix=0.8):
    im=cv2.cvtColor(cv2.imread(path,-1),cv2.COLOR_BGRA2RGBA); h,w=im.shape[:2]; a=im[...,3]
    rgb=bleed(im[...,:3],a); big=sr(net,rgb)
    out=cv2.resize(big,(w*2,h*2),interpolation=cv2.INTER_AREA)
    lz=cv2.resize(rgb.astype(np.float32)/255,(w*2,h*2),interpolation=cv2.INTER_CUBIC)
    # keep each area's own colour: detail from the network, colour from the sheet
    lo=lambda z:cv2.GaussianBlur(z,(0,0),3); out=out-lo(out)+lo(lz)
    out=mix*out+(1-mix)*lz
    al=sr(A,cv2.merge([a,a,a])).mean(2); al=cv2.resize(al,(w*2,h*2),interpolation=cv2.INTER_AREA)
    lim=cv2.resize(cv2.dilate(a,np.ones((3,3),np.uint8)),(w*2,h*2),interpolation=cv2.INTER_LINEAR)/255.
    al=np.minimum(np.clip((al-0.06)/0.88,0,1),lim)
    return (np.dstack([np.clip(out,0,1),al])*255+.5).astype(np.uint8)
def sheet(net,path):
    im=cv2.cvtColor(cv2.imread(path,-1),cv2.COLOR_BGRA2RGBA); h,w=im.shape[:2]
    cw=96; ch=96 if (w!=384 or 'outfit_' in path or h<=192) else h//2
    out=np.zeros((h*2,w*2,4),np.uint8)
    for y in range(0,h,ch):
        for x in range(0,w,cw):
            c=im[y:y+ch,x:x+cw]; ys,xs=np.where(c[...,3]>14)
            if len(ys)==0: continue
            y0,y1,x0,x1=max(0,ys.min()-3),min(ch,ys.max()+4),max(0,xs.min()-3),min(cw,xs.max()+4)
            cv2.imwrite(f'/tmp/work/sr/c{os.getpid()}.png',cv2.cvtColor(c[y0:y1,x0:x1],cv2.COLOR_RGBA2BGRA))
            r=fig(net,f'/tmp/work/sr/c{os.getpid()}.png'); out[(y+y0)*2:(y+y1)*2,(x+x0)*2:(x+x1)*2]=r
    return out
if __name__=='__main__':
    from PIL import Image
    A=load('realesrgan-x4plus-anime'); net=load(os.environ.get('MODEL','realesrgan-x4plus')); od=sys.argv[1]; os.makedirs(od,exist_ok=True)
    for f in sys.argv[2:]:
        if os.path.exists(od+'/'+os.path.basename(f)): continue
        t=time.time(); Image.fromarray(sheet(net,f)).save(od+'/'+os.path.basename(f)); print(os.path.basename(f),round(time.time()-t,1),flush=True)
