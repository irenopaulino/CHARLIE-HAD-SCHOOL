extends RefCounted
# World-space set dressing for the actual campaign. No flattened concept art.
# All painted elements are noncolliding; real objects are drawn separately.
const INK=Color("141a23")
const DARK=Color("202b35")
const STEEL=Color("29343f")
const COLD=Color("526779")
const WOOD=Color("80634a")
const MOSS=Color("45493c")
const AMBER=Color("e0b27b")
const RED=Color("741b25")

func box(g,r: Rect2,c: Color,edge: float=1.0) -> void:
	g.draw_rect(r,c)
	if edge>0.0: g.draw_rect(r,INK,false,edge)

func poly(g,pts: Array,c: Color,edge: float=1.0) -> void:
	var p:=PackedVector2Array(pts)
	g.draw_colored_polygon(p,c)
	if edge>0.0:
		p.append(p[0])
		g.draw_polyline(p,INK,edge,true)

func line(g,a: Vector2,b: Vector2,c: Color,w: float=1.0) -> void:
	g.draw_line(a,b,c,w,true)

func glow(g,p: Vector2,r: float,c: Color) -> void:
	for k in range(6,0,-1):
		g.draw_circle(p,r*float(k)/6.0,Color(c,0.017+float(6-k)*0.004))

func window(g,r: Rect2,lit: bool=true) -> void:
	box(g,r.grow(2),Color("3a302e"))
	box(g,r,Color("c9a16d") if lit else Color("334957"),0.7)
	if lit:
		g.draw_rect(Rect2(r.position+Vector2(1,1),Vector2(r.size.x-2,r.size.y*0.28)),AMBER)
	line(g,r.position+Vector2(r.size.x*0.5,0),r.position+Vector2(r.size.x*0.5,r.size.y),Color("544438"),1.2)
	line(g,r.position+Vector2(0,r.size.y*0.53),r.position+Vector2(r.size.x,r.size.y*0.53),Color("544438"),1.2)
	box(g,Rect2(r.position.x-3,r.end.y,r.size.x+6,2),Color("786c61"),0.6)

func house(g,x: float,y: float,w: float,h: float,kind: int) -> void:
	# Vertical walls, level eaves, symmetric roof, consistent side elevation.
	var a:=Vector2(x-w*0.5,y-h)
	var b:=Vector2(x+w*0.5,y-h)
	var ridge:=Vector2(x,y-h-h*0.45)
	var wall: Color=Color("626963") if kind==1 else Color("706151")
	g.draw_rect(Rect2(x-w*0.60,y-2,w*1.2,5),Color(INK,0.6))
	box(g,Rect2(a,Vector2(w,h)),wall,1.5)
	for j in range(1,ceili(h/6.0)):
		var yy: float=a.y+float(j)*6.0
		line(g,Vector2(a.x+1,yy),Vector2(b.x-1,yy),wall.darkened(0.28),0.65)
		line(g,Vector2(a.x+2,yy+0.8),Vector2(b.x-2,yy+0.8),wall.lightened(0.12),0.45)
		for k in range(2):
			var xx: float=a.x+6.0+fposmod(float(j*31+k*47),maxf(8.0,w-14.0))
			line(g,Vector2(xx,yy-2),Vector2(minf(xx+7,b.x-2),yy-2),wall.darkened(0.14),0.5)
	box(g,Rect2(x+w*0.22,ridge.y-7,9,h*0.48),Color("5b4943"),1.0)
	poly(g,[a-Vector2(7,0),ridge-Vector2(0,3),b+Vector2(7,0),b+Vector2(7,5),a+Vector2(-7,5)],Color("303c49"),1.5)
	for j in range(1,5):
		var t: float=float(j)/5.0
		var l: Vector2=ridge.lerp(a,t)
		var r: Vector2=ridge.lerp(b,t)
		line(g,l,r,Color("202b36"),0.8)
		line(g,l+Vector2(0,1),r+Vector2(0,1),Color("485665"),0.55)
	box(g,Rect2(a.x,y-h+3,w,5),wall.darkened(0.38),0.0)
	window(g,Rect2(a.x+w*0.12,y-h*0.72,w*0.22,h*0.33))
	window(g,Rect2(a.x+w*0.66,y-h*0.72,w*0.22,h*0.33),kind!=2)
	box(g,Rect2(x-w*0.10,y-h*0.55,w*0.2,h*0.55),Color("483b34"),1.0)
	box(g,Rect2(x-w*0.065,y-h*0.48,w*0.13,h*0.19),Color("9b805e"),0.7)
	g.draw_circle(Vector2(x+w*0.063,y-h*0.20),1.1,AMBER)
	box(g,Rect2(x-w*0.17,y-4,w*0.34,4),Color("73665a"),0.8)
	box(g,Rect2(x-w*0.22,y-1,w*0.44,3),Color("554b43"),0.8)
	box(g,Rect2(a.x+2,y-h+6,3,h-6),wall.lightened(0.15),0.4)
	box(g,Rect2(b.x-5,y-h+6,3,h-6),wall.darkened(0.30),0.4)
	glow(g,Vector2(x,y-h*0.42),h*0.38,AMBER)

func pine(g,p: Vector2,h: float,depth: int,seed: int) -> void:
	var w: float=h*(0.22+float(seed%4)*0.025)
	var c: Color=[Color("3d5160"),Color("30434d"),Color("293d40"),Color("233137")][depth]
	var trunk: Color=Color("443b36").lerp(COLD,0.45 if depth<2 else 0.05)
	var lean: float=float(seed%7-3)*h*0.012
	poly(g,[p+Vector2(-w*0.13,0),p+Vector2(lean-w*0.05,-h*0.83),p+Vector2(lean+w*0.06,-h*0.83),p+Vector2(w*0.18,0)],trunk,0.7 if depth>1 else 0.0)
	for tier in range(3):
		var top: float=-h+float(tier)*h*0.19
		var bottom: float=top+h*0.38
		var tw: float=w*(0.52+float(tier)*0.24)
		var q:=p+Vector2(lean*0.5,top)
		poly(g,[q,p+Vector2(-tw*0.43,top+h*0.17),p+Vector2(-tw,bottom),p+Vector2(-tw*0.48,bottom-h*0.02),p+Vector2(-tw*0.17,bottom+h*0.04),p+Vector2(tw*0.23,bottom+h*0.025),p+Vector2(tw,bottom-h*0.035),p+Vector2(tw*0.42,top+h*0.17)],c.lightened(float(tier)*0.025),0.8 if depth>1 else 0.0)
		if depth>1:
			line(g,p+Vector2(-tw*0.75,bottom-h*0.02),p+Vector2(-tw*0.23,top+h*0.22),c.lightened(0.16),0.8)
	if depth>1:
		line(g,p+Vector2(-w*0.045,-h*0.20),p+Vector2(-w*0.07,-2),WOOD.darkened(0.23),1.0)

func transform_plane(g,env,screen: Vector2,origin: Vector2,scale: float,ground: float,anchor: float,layer: int) -> void:
	var px: float=env.projected_x(screen,origin,scale,anchor,anchor,layer)
	var py: float=env.projected_ground(screen,origin,scale,ground,layer)
	g.draw_set_transform(Vector2(px-anchor*scale,py-ground*scale),0.0,Vector2.ONE*scale)

func terrain(g,left: float,right: float,y: float,c: Color,seed: int) -> void:
	var p: Array=[]
	for i in range(31):
		var xx: float=lerpf(left,right,float(i)/30.0)
		var yy: float=y+sin(float(i)*0.66+seed)*8.0+sin(float(i)*0.21+seed)*14.0
		p.append(Vector2(xx,yy))
	p.append(Vector2(right,y+600))
	p.append(Vector2(left,y+600))
	poly(g,p,c,0.0)

func fence(g,x: float,y: float,w: float) -> void:
	for yy in [y-7,y-16]:
		box(g,Rect2(x,float(yy),w,3),Color("615e50"),0.6)
	for j in range(ceili(w/10.0)):
		var xx: float=x+float(j)*10.0
		poly(g,[Vector2(xx,y),Vector2(xx,y-21),Vector2(xx+3,y-25),Vector2(xx+6,y-21),Vector2(xx+6,y)],Color("777265"),0.6)

func lamp(g,x: float,y: float,h: float=78.0) -> void:
	box(g,Rect2(x-2,y-h,4,h),Color("39414a"),0.7)
	line(g,Vector2(x,y-h),Vector2(x+14,y-h),Color("39414a"),3)
	poly(g,[Vector2(x+7,y-h+4),Vector2(x+21,y-h+4),Vector2(x+18,y-h-2),Vector2(x+10,y-h-2)],Color("37424b"),0.7)
	poly(g,[Vector2(x+9,y-h+5),Vector2(x+19,y-h+5),Vector2(x+44,y),Vector2(x-16,y)],Color(AMBER,0.075),0.0)
	glow(g,Vector2(x+14,y-h+5),26,AMBER)
	line(g,Vector2(x+9,y-h+5),Vector2(x+19,y-h+5),AMBER,2.0)

func exterior(g,env,screen: Vector2,origin: Vector2,scale: float,ground: float,left: float,right: float,sector: int) -> void:
	var anchor: float=(left+right)*0.5
	for layer in [1,2,3]:
		transform_plane(g,env,screen,origin,scale,ground,anchor,layer)
		var spacing: float=[0,45,57,86][layer]
		var begin: float=left-420
		var finish: float=right+420
		for j in range(ceili((finish-begin)/spacing)):
			var xx: float=begin+float(j)*spacing+float((j*31+sector*17)%23)
			var height: float=[0,60,118,188][layer]+float((j*71+sector*19)%55)
			if layer==3 and sector!=2 and j%3!=0: continue
			pine(g,Vector2(xx,ground-5),height,layer-1,j+sector*13)
		terrain(g,begin,finish,ground-7,Color("3b4a49") if layer==1 else (Color("38443d") if layer==2 else Color("414638")),sector+layer)
	transform_plane(g,env,screen,origin,scale,ground,anchor,4)
	match sector:
		0:
			house(g,left+200,ground-4,140,84,0)
			fence(g,left+65,ground,120)
			fence(g,left+293,ground,128)
			house(g,left+510,ground-5,110,70,1)
			lamp(g,left+620,ground,68)
		1:
			for j in range(4):
				var xx: float=left+120+float(j)*248
				house(g,xx,ground-8,158 if j==2 else 132,82+float(j%2)*16,j%3)
				fence(g,xx-82,ground,35)
				lamp(g,xx+95,ground,72)
		2:
			for j in range(12):
				var xx: float=left+float(j)*94
				pine(g,Vector2(xx,ground),136+float((j*53)%113),3,j)
		3:
			for j in range(7):
				var xx: float=left+float(j)*165
				box(g,Rect2(xx,ground-74,11,74),Color("36414a"),0.8)
				line(g,Vector2(xx,ground-10),Vector2(xx+150,ground-71),Color("303b46"),3.0)
				line(g,Vector2(xx,ground-71),Vector2(xx+150,ground-10),Color("303b46"),3.0)
			box(g,Rect2(left-30,ground-82,right-left+60,12),Color("51565a"),1.3)
			line(g,Vector2(left-30,ground-82),Vector2(right+30,ground-82),Color("78838a"),1.2)
			house(g,left+170,ground-83,62,47,1)
			lamp(g,left+460,ground-82,58)
			lamp(g,left+820,ground-82,58)
	# Low plants and contact shadows behind the collision plane.
	for j in range(25):
		var xx: float=left+float(j)*(right-left)/24.0
		var v: float=float((j*47+sector*11)%19)
		g.draw_rect(Rect2(xx-10,ground-2,20,3),Color(INK,0.32))
		for k in range(4):
			var p:=Vector2(xx+float(k*3-5),ground)
			line(g,p,p+Vector2(float(k*3-4),-5-v*0.28),MOSS.lightened(0.10+float(k)*0.03),1.2)
	g.draw_set_transform(Vector2.ZERO)

func pipe(g,a: Vector2,b: Vector2,r: float,c: Color) -> void:
	line(g,a,b,INK,r+4)
	line(g,a,b,c,r)
	line(g,a+Vector2(-r*0.18,-r*0.18),b+Vector2(-r*0.18,-r*0.18),c.lightened(0.22),maxf(0.8,r*0.18))
	for t in [0.12,0.85]:
		var p: Vector2=a.lerp(b,float(t))
		var d: Vector2=(b-a).normalized().orthogonal()*r*0.58
		line(g,p-d,p+d,INK,2.5)
		line(g,p-d+Vector2(1,1),p+d+Vector2(1,1),c.lightened(0.1),1.0)

func console(g,r: Rect2,lit: Color) -> void:
	box(g,r,Color("35444e"),1.4)
	box(g,r.grow(-4),Color("202e39"),0.7)
	var display:=Rect2(r.position+Vector2(7,7),Vector2(r.size.x-14,r.size.y*0.48))
	box(g,display,Color("29434e"),0.8)
	line(g,display.position+Vector2(3,display.size.y*0.6),display.position+Vector2(display.size.x-3,display.size.y*0.6),Color(lit,0.75),0.8)
	for j in range(4):
		g.draw_circle(r.position+Vector2(9+float(j)*6,r.size.y-8),1.6,lit if j==1 else COLD)
	for p in [r.position+Vector2(2,2),r.end-Vector2(2,2)]:
		g.draw_circle(p,0.8,COLD)

func interior(g,visible: Rect2,left: float,right: float,top: float,floor: float,sector: int) -> void:
	var room:=Rect2(left,top,right-left,floor-top)
	g.draw_rect(room,Color("1c2934") if sector!=5 else Color("263239"))
	var first: int=floori(maxf(left,visible.position.x-150)/100.0)
	var last: int=ceili(minf(right,visible.end.x+150)/100.0)
	# Broad wall panels, staggered seams, support structure and material wear.
	for j in range(first,last+1):
		var x: float=float(j)*100.0
		var a: float=maxf(left,x)
		var b: float=minf(right,x+100)
		if b<=a: continue
		box(g,Rect2(a,top+14,b-a,floor-top-32),Color("2c3943") if j%3==0 else Color("25333e"),0.6)
		line(g,Vector2(a+2,top+17),Vector2(b-2,top+17),Color("4a5a64"),0.7)
		for k in range(7):
			var px: float=a+5+fposmod(float(j*41+k*29),maxf(1.0,b-a-12))
			var py: float=top+25+fposmod(float(j*29+k*43),maxf(1.0,floor-top-60))
			line(g,Vector2(px,py),Vector2(minf(b-1,px+8),py-2),Color("394953"),0.55)
		if j%2==0:
			box(g,Rect2(a,top,8,floor-top),Color("34434e"),0.9)
			box(g,Rect2(a+2,top+2,2,floor-top-4),Color("51616a"),0)
		g.draw_circle(Vector2(a+4,top+22),1.1,COLD)
		g.draw_circle(Vector2(a+4,floor-23),1.1,COLD)
	box(g,Rect2(left,top,right-left,14),Color("35434e"),1.1)
	box(g,Rect2(left,floor-18,right-left,18),Color("1e2831"),0.8)
	line(g,Vector2(left,floor-18),Vector2(right,floor-18),COLD.darkened(0.24),1.0)
	pipe(g,Vector2(left,top+29),Vector2(right,top+29),7,Color("43535b"))
	var mid: float=(left+right)*0.5
	match sector:
		4:
			# Three differentiated machines align to the three real circuit props.
			for j in range(3):
				var x: float=mid+float(j-1)*150.0
				var y: float=top+55
				pipe(g,Vector2(x,y),Vector2(x,floor-35),11,Color("53616a"))
				box(g,Rect2(x-49,y+16,98,105),Color("45535b"),1.7)
				box(g,Rect2(x-42,y+22,84,42),Color("283740"),1.0)
				if j==0:
					for k in range(5):
						line(g,Vector2(x-34,y+28+float(k)*6),Vector2(x+34,y+28+float(k)*6),Color("a28b68"),2.4)
				elif j==1:
					g.draw_circle(Vector2(x,y+43),15,Color("526779"))
					for k in range(5):
						var a: float=float(k)*TAU/5.0
						line(g,Vector2(x,y+43),Vector2(x,y+43)+Vector2.from_angle(a)*13,Color("92aaa9"),3)
				else:
					for k in range(3):
						box(g,Rect2(x-28+float(k)*19,y+29,13,26),Color("697781"),0.7)
				console(g,Rect2(x-23,y+71,46,40),AMBER)
		5:
			for j in range(5):
				var x: float=left+100+float(j)*195
				var h: float=floor-top-70
				box(g,Rect2(x-40,top+45,80,h),Color("39494f"),1.6)
				box(g,Rect2(x-31,top+56,62,h-20),Color("243e48"),1)
				var wy: float=top+56+(h-20)*(0.25+float(j%3)*0.12)
				g.draw_rect(Rect2(x-29,wy,58,top+36+h-wy),Color("42636a"))
				line(g,Vector2(x-29,wy),Vector2(x+29,wy),Color("7b9c9b"),1.6)
				pipe(g,Vector2(x,top+29),Vector2(x,top+45),9,Color("657379"))
				pipe(g,Vector2(x+40,floor-30),Vector2(x+74,floor-30),10,Color("4b5960"))
		6:
			for j in range(3):
				var x: float=mid+float(j-1)*150
				box(g,Rect2(x-58,top+50,116,94),Color("384b58"),1.5)
				box(g,Rect2(x-51,top+57,102,80),Color("1e303e"),0.9)
				for k in range(4):
					line(g,Vector2(x-43,top+70+float(k)*11),Vector2(x+float((k*17+j*11)%38),top+70+float(k)*11),Color("728e9c"),1.3)
				console(g,Rect2(x-28,floor-53,56,31),Color("8aa8ac"))
		7:
			var p:=Vector2(mid+180,top+(floor-top)*0.45)
			for k in range(4):
				g.draw_arc(p,170-float(k)*14,0,TAU,64,Color("414e5c") if k%2==0 else RED,5,true)
			for j in [-1,1]:
				var x: float=p.x+float(j)*205
				box(g,Rect2(x-21,top+40,42,floor-top-68),Color("35424d"),1.5)
				box(g,Rect2(x-8,top+52,16,floor-top-92),RED,1)
				glow(g,Vector2(x,top+90),32,Color("b54850"))
			for j in range(5):
				line(g,Vector2(mid-270+float(j)*95,top+13),Vector2(p.x-100+float(j)*45,p.y-146),Color("46525e"),4)
	# Sparse localized practical lights, not a full-screen color filter.
	for j in range(first,last+1):
		if j%3!=0: continue
		var x: float=float(j)*100+48
		if x<left+18 or x>right-18: continue
		var color: Color=Color("aabdbb") if sector==6 else (Color("b8484b") if sector==7 else AMBER)
		poly(g,[Vector2(x-11,top+17),Vector2(x+11,top+17),Vector2(x+44,top+100),Vector2(x-44,top+100)],Color(color,0.05),0)
		box(g,Rect2(x-14,top+12,28,5),Color("38424b"),0.7)
		line(g,Vector2(x-10,top+18),Vector2(x+10,top+18),color,2)
		glow(g,Vector2(x,top+20),25,color)

func room(g,left: float,right: float,ground: float,height: float) -> void:
	var x: float=left+10
	var top: float=ground-height
	var w: float=right-x
	box(g,Rect2(x,top,w,height),Color("62564f"),0)
	box(g,Rect2(x,top+4,w,7),Color("514641"),0)
	for j in range(ceili(w/12)):
		var xx: float=x+float(j)*12
		line(g,Vector2(xx,top+12),Vector2(xx,ground-7),Color("534943"),0.6)
	box(g,Rect2(x,ground-7,w,7),Color("3d3534"),0.8)
	window(g,Rect2(x+104,top+12,44,38),false)
	box(g,Rect2(x+101,top+9,50,3),Color("554a41"),0.6)
	for j in range(3):
		box(g,Rect2(x+19+float(j)*23,top+20,16,19),Color("836d58"),0.8)
		box(g,Rect2(x+22+float(j)*23,top+23,10,13),Color("384a55"),0)
	box(g,Rect2(x+11,top+53,62,4),Color("80634a"),0.8)
	for j in range(6):
		box(g,Rect2(x+15+float(j)*8,top+39-float(j%2)*4,5,14+float(j%2)*4),Color("455a62") if j%2==0 else Color("81705b"),0.6)
	box(g,Rect2(x+171,top+44,27,3),WOOD,0.6)
	box(g,Rect2(x+183,top+34,5,10),Color("3d494d"),0.6)
	poly(g,[Vector2(x+175,top+34),Vector2(x+195,top+34),Vector2(x+190,top+23),Vector2(x+180,top+23)],Color("aa8d66"),0.7)
	glow(g,Vector2(x+185,top+34),30,AMBER)
	# Ceiling trim and rug painted into the room, never new collision.
	box(g,Rect2(x,top,w,4),Color("837267"),0.6)
	box(g,Rect2(x+75,ground-3,69,3),Color("741b25").darkened(0.25),0)
