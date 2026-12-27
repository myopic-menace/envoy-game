# SPOILERS. The canyon wall by itself, from the far end of the painting of the fair at night, four times the size.
import sys, numpy as np, ncnn
from PIL import Image
src, models, out = sys.argv[1:4]
net = ncnn.Net(); net.opt.num_threads = 4
for o in ('use_fp16_packed','use_fp16_storage','use_fp16_arithmetic','use_bf16_storage'): setattr(net.opt, o, False)
net.load_param(models + '/realesrgan-x4plus.param'); net.load_model(models + '/realesrgan-x4plus.bin')
im = np.asarray(Image.open(src).convert('RGB').crop((556, 0, 936, 238)))
ex = net.create_extractor(); arr = np.ascontiguousarray((im.astype(np.float32) / 255).transpose(2, 0, 1)); mat = ncnn.Mat(arr).clone(); ex.input('data', mat)
_, o = ex.extract('output')
big = np.array(o, copy=True).transpose(1, 2, 0)
Image.fromarray((big.clip(0, 1) * 255).astype('uint8')).resize((1280, 800), Image.LANCZOS).save(out, quality=92, subsampling=0)
