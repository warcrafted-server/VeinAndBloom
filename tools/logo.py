import sys, math
from PIL import Image, ImageDraw, ImageFilter
N=1600; out=sys.argv[1]
img=Image.new("RGBA",(N,N),(0,0,0,0)); d=ImageDraw.Draw(img)
# background: rounded square, vertical gradient
bg=Image.new("RGBA",(N,N)); bd=ImageDraw.Draw(bg)
for y in range(N):
    t=y/N; bd.line([(0,y),(N,y)],fill=(int(14+10*t),int(18+8*t),int(26+12*t),255))
mask=Image.new("L",(N,N),0); ImageDraw.Draw(mask).rounded_rectangle([40,40,N-40,N-40],radius=260,fill=255)
img.paste(bg,(0,0),mask)
d.rounded_rectangle([40,40,N-40,N-40],radius=260,outline=(78,88,104,255),width=12)
c=N/2; R=560; W=70
green=(110,214,150,255); copper=(222,140,72,255)
d.arc([c-R,c-R,c+R,c+R],100,260,fill=green,width=W)
d.arc([c-R,c-R,c+R,c+R],280,80,fill=copper,width=W)
# progress ticks gap markers
# leaf (left)
lx,ly=c-170,c+10
leaf=[]
for i in range(0,181):
    a=math.radians(i); r=330*math.sin(a)
    leaf.append((lx-150*math.sin(a)*1.0-0+0, ly-330+ i*3.66))
pts=[]
for i in range(0,101):
    t=i/100; y=ly-360+720*t; w=190*math.sin(math.pi*t)**0.9
    pts.append((lx-w,y))
for i in range(100,-1,-1):
    t=i/100; y=ly-360+720*t; w=120*math.sin(math.pi*t)**0.9
    pts.append((lx+w*0.35,y))
d.polygon(pts,fill=(70,170,110,255))
d.line([(lx-10,ly-330),(lx-20,ly+420)],fill=(190,240,205,255),width=18)
for k in range(4):
    y=ly-200+k*150; d.line([(lx-15,y+60),(lx-140+k*12,y-10)],fill=(190,240,205,255),width=12)
# crystal (right)
cx,cy=c+200,c
cr=[(cx,cy-380),(cx+170,cy-120),(cx+120,cy+340),(cx-120,cy+340),(cx-170,cy-120)]
d.polygon(cr,fill=(200,120,60,255))
d.polygon([(cx,cy-380),(cx+170,cy-120),(cx,cy-40)],fill=(240,170,100,255))
d.polygon([(cx,cy-380),(cx-170,cy-120),(cx,cy-40)],fill=(255,205,140,255))
d.polygon([(cx,cy-40),(cx+120,cy+340),(cx,cy+340)],fill=(160,90,45,255))
d.line(cr+[cr[0]],fill=(255,225,180,255),width=10)
img=img.resize((400,400),Image.LANCZOS); img.save(out)
print("saved",out,img.size)
