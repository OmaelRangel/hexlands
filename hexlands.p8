pico-8 cartridge // http://www.pico-8.com
version 29
__lua__
--init y reset (upd y drw gral)
function _init()
	debug=false
	cartdata("hexlands")
--dset(0,10)
-- for i=11,16 do dset(i,flr(rnd(12))) end

	sprites={0, 2, 4, 6, 8,10,12,14,
	        32,34,36,38,40,42,44,46,
	        64,66,68,70,72,74,76,78,
	        96,98,100,102,104,106}
	paths={
	{2,5},{3,6},{1,4},{2,5},{3,6},{1,4},{3,5},{4,6},
	{1,5},{2,6},{1,3},{2,4},{4,5},{5,6},{1,6},{1,2},
	{2,3},{3,4},{5,5},{6,6},{1,1},{2,2},{3,3},{4,4},
	{5,5},{6,6},{1,1},{2,2},{3,3},{4,4}
	}
 poke(0x5f2d, 1)--encender mouse
 --variables para el mouse:
 mx,my,mb,mbprev,mbtimeout
                    = 0,0,0,0,0
 --global scoreboard:
 round,score,timer=1,0,70
 bonust=0--at score you get +t

	hiscore=dget(11)--cambiar a 11
	hiscores={}
	for i=1,6 do hiscores[i]=dget(10+i)end
	update_hiscores()

 --global juice variables
 delay,delay2,shake,
     startanimation=0,0,0,false
 ticks=0
 retries=0
 creategrid()
	--sfx(7)
	music(0)
 printh("----debug starts----")
 reset()
 boxes=nil
 --que escena cargar:
 --_upd,_drw=_upd_splash,_drw_splash
 _upd,_drw=_upd_intro,_drw_intro
 --_upd,_drw=_upd_play,_drw_play
 --_upd,_drw=_upd_bonus,_drw_bonus
end
function reset()
 hexstart=0--el primer tipo 4
 hexend=0--el primer tipo 5
 cleanhexes()
--de las sig 2 escoge como crear

 --generatemap()
 local seed=flr(rnd(#maps))+1
 if(debug)printh("using map: "..seed)
 readmap(seed)--leer de maps[1]
end
function _update()
 ticks+=1
 newgrounds_update()
 
 _upd()--ver pestana 4
 if debug then
	 if(btn(⬅️))timer-=1
	 if(btn(➡️))timer+=1
	 if(btnp(⬆️))round+=1
	 if(btnp(⬇️))round-=1
	 if btnp(❎) then
			local medal={
				spawntime=time(),
				name="my cool medal",
				sprite=208
			}
			add(ng_medal_popups,medal)
		end
	end--debug
end
function _draw()
 _drw()--ver pestana 5
 for s in all(_fxs)do s:drw()end
 
 if(shake>0)then
  camera(rnd(2)-1,rnd(2)-1)
  shake-=1
 elseif shake==0 then
  camera(0,0)
 else
  shake=0
 end
 newgrounds_medal_popups()
-- pal(14,128+9,1)
-- pal(11,128+10,1)

--printoc("unlicensed version",10,1,10)
--printoc("test build 1.3",88,1,10)
--printoc("property of gnomael.com",112,1,10)
end
-->8
--hexes: make/draw/update
function m_hex(typ,rot)
 local id=#hexes+1
 if(typ==4)hexstart=id
 if(typ==5)hexend=id
 s={x=5+14*((id-1)%8)
       +7*(flr(((id-1)/8))%2),
    y=10+(flr((id-1)/8))*13,
    w=14,h=16,
    active=false,
    connected=(typ==4) and true or false,
    --selected=false,--(rnd()>.9)and true or false,
    id=id,typ=typ,rot=rot%6,
  draw=d_hex,
  update=function(s)
   --click on hitzone
   if(mx>s.hitx and mx<s.hitx+s.hitw
       and
      my>s.hity and my<s.hity+s.hith
       and s.typ!=0)
   then
    if(s.active==false)sfx(0)
    s.active=true
    local wasconn=s.connected
    if (mb==1) then
     s.rot=(s.rot+1)%6
     sfx(1)
     disconnectall()
     checknconnect(hexstart)
    elseif (mb==2) then
     s.rot=(s.rot-1)%6
     sfx(2)
     disconnectall()
     checknconnect(hexstart)
    end
    if(mb>0 and not wasconn and s.connected)then
     for i=0,s.typ==5 and 99 or 6 do
      m_dust(s.x+5,s.y+7,
             rnd(8)-4,rnd(8)-4,
             30,{8,9,10})
     end
    end
    
   else
    s.active=false
   end--/hitzone
  end
 }
 s.hitx,s.hity,s.hitw,s.hith=
            s.x-1,s.y+1,13,13
 add(hexes,s)
 return s
end
function d_hex(s)
 local hexpos=1+((s.typ-1)*6+s.rot)
 local sprite=sprites[hexpos]
 if(s.typ==0)then
  pal(2,1)
  sprite=110
-- elseif s.typ==6 then
--  sprite=108 
 else
  pal(1,0)
  if(s.typ<4)then
   pal(11,12)pal(3,13)
  end
 end
 if(s.active)pal(11,9)pal(3,2)pal(9,2)
 if(s.connected)then
  if(time()*4%2>1)pal(9,8)pal(10,9)
 end
 spr(sprite,s.x,s.y,2,2)
 pal()
 --print((s.id),s.x+3,s.y+6,14)
 --print(side6num(s.id) and side6num(s.id) or "",s.x,s.y+2,4)
end

-->8
--hexmath
function row(id)--get row
 return flr((id-1)/8)+1
end
function col(id)--get col
 return (id-1)%8+1
end

function sidexid(id,xside)
 if(xside==1)then
  if(row(id)<=1)return nil
  if(row(id)%2==0 and col(id)>=8)return nil
  return id-8+((row(id)+1)%2)
 elseif(xside==2)then
  if(col(id)>=8)return nil
  return id+1
 elseif(xside==3)then
  if(row(id)>=8)return nil
  if(row(id)%2==0 and col(id)>=8)return nil
  return id+8+((row(id)+1)%2)
 elseif(xside==4)then
  if(row(id)>=8)return nil
  if(row(id)%2==1 and col(id)<=1)return nil
  return id+8-1+((row(id)+1)%2)
 elseif(xside==5)then
  if(col(id)<=1)return nil
  return id-1
 elseif(xside==6)then
  if(row(id)<=1)return nil
  if(row(id)%2==1 and col(id)<=1)return nil
  return id-8-1+((row(id)+1)%2)
 end
 return nil
end
function aside1check(id)
 local sideid=sidexid(id,1)
 if(not sideid)return false
 return
  ((id2paths(sideid)[1]==4
    or id2paths(sideid)[2]==4)
   and hexes[sideid].connected)
end
function side2check(id)
 local sideid=sidexid(id,2)
 if(not sideid)return false
 return
  ((id2paths(sideid)[1]==5
    or id2paths(sideid)[2]==5)
   and hexes[sideid].connected)
end
function side3check(id)
 local sideid=sidexid(id,3)
 if(not sideid)return false
 return
  ((id2paths(sideid)[1]==6
    or id2paths(sideid)[2]==6)
   and hexes[sideid].connected)
end
function side4check(id)
 local sideid=sidexid(id,4)
 if(not sideid)return false
 return
  ((id2paths(sideid)[1]==1
    or id2paths(sideid)[2]==1)
   and hexes[sideid].connected)
end
function side5check(id)
 local sideid=sidexid(id,5)
 if(not sideid)return false
 local path1,path2=id2paths(sideid)[1],id2paths(sideid)[2]
 return (
  (path1==2  or path2==2)
   and hexes[sideid].connected)
end
function side6check(id)
 local sideid=sidexid(id,5)
 if(not sideid)return false
 return
  ((id2paths(sideid)[1]==3
    or id2paths(sideid)[2]==3)
   and hexes[sideid].connected)
end

--return all paths of hex#id
function id2paths(id)

 if(hexes[id].typ==0)return{0,0}
-- if(hexes[id].typ==6)return{1,2,3,4,5,6}
 local posinarray=
							   (hexes[id].typ-1)*6
							   +hexes[id].rot+1
 return {paths[posinarray][1],
         paths[posinarray][2]}
end
function idactive()--mouseoverid
 for i=1,#hexes do
  if(hexes[i].active)return i
 end
 return -1
end
function countconnected()
 local j=0
 for i=1,#hexes do
  if(hexes[i].connected)j+=1
 end
 return j
end
function disconnectall()
 for i=1,#hexes do
  if(i!=hexstart)hexes[i].connected=false
 end
end
function opsideid(id)
  return (id+2)%6+1
end
--check and turns on the whole path
--side es por donde entra
function checknconnect(id,
                      entryside)
 local path1,path2=
            id2paths(id)[1],
            id2paths(id)[2]
 local exitside
            =(path1!=entryside)
              and path1 or path2
 if(not entryside)then
 --si no tiene side es el start

 else
 --si tiene es una recursion
	 if(not(path1==entryside
	        or path2==entryside))then
	  --printh("hex "..id.." not connected on side "..(entryside and entryside or "nil"))
	  return false
	 else
	  printh("hex "..id.." connected on side "..(entryside and entryside or "nil"))
	  hexes[id].connected=true
	  --checar si se llego a meta
	  if(hexes[id].typ==5) return true
	 end
 end
 printh("checknconnect("..id
       ..","..(entryside and entryside or "nil")
       ..")->"..exitside)
 --todo:optimizar en tokens esto:
 if(exitside==1)then
  if(sidexid(id,1)) then
	  checknconnect(sidexid(id,1),4)
  else return false end
 elseif(exitside==2)then
  if(sidexid(id,2)) then
  checknconnect(sidexid(id,2),5)
  else return false end
 elseif(exitside==3)then
  if(sidexid(id,3)) then
   checknconnect(sidexid(id,3),6)
  else return false end
 elseif(exitside==4)then
  if(sidexid(id,4)) then
   checknconnect(sidexid(id,4),1)
  else return false end
 elseif(exitside==5)then
  if(sidexid(id,5)) then
   checknconnect(sidexid(id,5),2)
  else return false end
 elseif(exitside==6)then
  if(sidexid(id,6)) then
   checknconnect(sidexid(id,6),3)
  else return false end
 end
end
-->8
--maps
maps={
	--{
 -- {1,0,0},{2,0,0},{3,0,0},{4,0,0},{5,0,0},{6,0,0},{7,0,0},{8,0,0},
 --   {9,0,0},{10,0,0},{11,0,0},{12,0,0},{13,4,3},{14,1,5},{15,1,0},{16,5,0},
 -- {17,0,0},{18,0,0},{19,0,0},{20,0,0},{21,0,0},{22,0,0},{23,0,0},{24,0,0},
 --   {25,0,0},{26,0,0},{27,0,0},{28,0,0},{29,0,0},{30,0,0},{31,0,0},{32,0,0},
 -- {33,0,0},{34,0,0},{35,0,0},{36,0,0},{37,0,0},{38,0,0},{39,0,0},{40,0,0},
 --   {41,0,0},{42,0,0},{43,0,0},{44,0,0},{45,0,0},{46,0,0},{47,0,0},{48,0,0},
 -- {49,0,0},{50,0,0},{51,0,0},{52,0,0},{53,0,0},{54,0,0},{55,0,0},{56,0,0},
 --   {57,0,0},{58,0,0},{59,0,0},{60,0,0},{61,0,0},{62,0,0},{63,0,0},{64,0,0},
	--}, 
 {{3,1,4},{4,4,4},{11,1,2},{19,2,4},{27,1,4},{36,1,1},{43,2,5},{44,3,1},{51,1,5},{58,5,2},},
 {{36,2,5},{37,2,0},{43,4,1},{45,2,1},{53,1,5},{57,5,1},{58,1,3},{59,1,3},{60,2,2},},
 {{10,5,4},{11,4,3},{18,1,5},{19,2,5},{20,3,1},{25,2,4},{26,2,4},{34,2,3},{35,3,1},},
 {{20,2,5},{21,1,3},{22,2,0},{27,1,2},{30,2,3},{31,5,2},{35,1,5},{42,3,3},{43,4,5},},
 {{10,2,5},{11,2,0},{18,1,5},{20,5,3},{25,2,4},{34,1,4},{36,4,4},{42,2,3},{43,2,2},},
 {{22,3,5},{29,1,5},{30,2,3},{31,3,0},{37,3,3},{38,4,5},{39,1,2},{46,1,5},{54,5,4},},
 {{11,2,5},{12,1,0},{13,5,1},{19,1,2},{20,4,2},{21,3,0},{26,3,3},{27,1,3},{28,2,2},},
 {{19,4,4},{26,3,3},{27,3,0},{35,3,3},{36,3,0},{43,1,5},{50,5,5},{51,1,5},{58,3,2},},
 {{7,5,5},{12,3,4},{13,1,0},{14,2,2},{21,2,3},{22,1,3},{23,2,0},{30,4,2},{31,3,1},},
 {{23,4,4},{30,1,2},{37,3,4},{38,2,2},{45,1,1},{46,5,2},{54,1,1},{55,2,1},{62,3,2},},
 {{2,5,2},{3,2,5},{4,2,0},{10,3,2},{12,1,4},{21,1,1},{22,4,3},{29,2,3},{30,3,1},},
 {{7,4,4},{14,1,2},{22,1,2},{29,1,2},{37,2,4},{44,5,1},{45,2,1},{52,3,3},{53,2,2},},
 {{18,5,3},{19,2,0},{21,2,5},{22,3,0},{27,1,4},{28,4,1},{29,1,2},{36,2,3},{37,2,2},},
 {{9,4,4},{17,3,3},{18,1,0},{19,3,0},{26,1,2},{34,1,5},{41,2,4},{50,2,3},{51,5,4},},
 {{12,3,4},{13,4,5},{21,2,3},{22,1,0},{23,1,0},{24,3,0},{31,1,2},{39,1,2},{46,5,0},},
 {{9,5,5},{18,1,4},{19,2,5},{20,1,3},{21,1,3},{22,1,3},{23,1,3},{24,4,5},{26,3,2},},
 {{12,3,5},{20,1,2},{21,1,1},{27,1,2},{29,1,1},{35,4,1},{38,1,1},{46,1,1},{55,5,1},},
 {{3,2,5},{4,1,0},{5,1,3},{6,3,0},{10,2,4},{13,5,5},{19,1,4},{20,4,4},{27,3,2},},
 {{19,5,5},{20,2,0},{28,1,1},{37,1,4},{38,4,2},{39,2,0},{45,2,3},{46,1,3},{47,3,1},},
 {{34,2,5},{35,1,0},{36,3,0},{41,3,3},{42,4,5},{43,1,2},{51,3,3},{52,1,0},{53,5,1},},
 {{6,3,5},{13,2,4},{14,1,4},{15,4,3},{22,1,4},{23,2,3},{24,3,1},{30,1,1},{39,5,3},},
 {{27,3,4},{28,5,2},{36,2,1},{43,2,4},{52,2,3},{53,3,0},{54,4,4},{60,3,3},{61,2,2},},
 {{1,5,2},{9,2,3},{10,3,0},{18,1,5},{25,1,2},{33,2,4},{41,1,1},{50,2,3},{51,4,5},},
 {{4,3,4},{5,1,3},{6,5,5},{11,3,5},{12,2,1},{18,4,3},{19,1,5},{20,3,2},{26,3,2},},
 {{4,5,4},{12,2,1},{20,2,4},{27,3,4},{28,3,1},{36,1,4},{44,1,4},{53,2,3},{54,4,5},},
 {{12,3,4},{13,5,0},{21,2,1},{26,3,5},{28,1,5},{34,1,2},{35,2,3},{36,2,2},{41,4,1},},
 {{18,5,4},{26,1,4},{35,2,3},{36,1,3},{37,1,3},{38,1,0},{39,1,0},{40,3,0},{47,4,1},},
 {{3,4,2},{4,1,0},{5,1,3},{6,2,0},{14,2,3},{15,1,3},{16,3,0},{24,1,2},{31,5,1},},
 {{20,3,4},{21,1,3},{22,1,0},{23,1,0},{24,3,0},{28,1,1},{31,1,5},{37,5,5},{39,4,1},},
 {{14,3,5},{22,4,1},{23,1,1},{31,1,4},{39,2,5},{40,3,1},{45,5,5},{46,1,2},{54,3,2},},
 {{31,5,4},{39,1,5},{45,2,5},{46,2,2},{53,3,3},{54,2,0},{56,4,4},{62,2,3},{63,2,2},},
 {{15,4,2},{16,3,0},{24,1,2},{27,5,1},{28,1,0},{29,2,0},{31,1,2},{38,2,3},{39,2,2},},
 {{5,4,4},{12,1,2},{20,3,3},{21,2,0},{29,2,1},{37,2,4},{45,2,3},{46,2,0},{55,5,5},},
 {{8,4,3},{16,2,1},{21,5,5},{22,3,4},{23,1,3},{24,2,2},{28,3,3},{29,1,3},{30,3,1},},
 {{2,4,4},{9,3,3},{10,1,0},{11,1,0},{12,3,0},{20,2,4},{26,5,5},{27,1,0},{28,3,1},},
 {{7,5,1},{14,1,2},{22,2,4},{30,1,4},{31,4,2},{32,3,0},{39,1,4},{40,1,5},{47,3,2},},
 {{26,5,5},{29,4,3},{34,2,4},{38,2,1},{42,1,4},{45,1,5},{51,2,3},{52,1,3},{53,2,2},},
 {{9,5,5},{18,2,3},{19,2,0},{21,3,4},{22,1,0},{23,4,5},{27,2,3},{28,1,3},{29,3,1},},
 {{12,2,5},{13,1,3},{14,1,0},{15,2,0},{18,4,2},{19,1,3},{20,2,2},{24,2,1},{31,5,4},},
 {{5,2,5},{6,4,5},{9,3,4},{10,5,0},{12,1,5},{18,1,4},{20,1,5},{26,2,3},{27,2,2},},
 {{40,5,5},{45,2,5},{46,1,0},{47,1,3},{48,3,1},{53,2,4},{54,4,3},{61,2,3},{62,3,1},},
}
function creategrid()
 if(hexes)return
 hexes={}
 for i=1,64 do--automap
  m_hex(0,flr(rnd(6)))
 end
end
function readmap(mapnum)
 cleanhexes()
 local id
 for i=1,#maps[mapnum]do
  id=maps[mapnum][i][1]
	 hexes[id].typ=maps[mapnum][i][2]
  hexes[id].rot=maps[mapnum][i][3]
  if(hexes[id].typ==4)hexstart=id
  if(hexes[id].typ==5)hexend=id
 end
 fillnshufflemap()
end
--todo en 0,excepto leavehex
function cleanhexes(leavehex)
 leavehex=leavehex or -1
 for i=1,#hexes do
  if(i!=leavehex)hexes[i].typ=0
 end
end
function fillnshufflemap()
 for i=1,#hexes do
  hexes[i].connected=(i==hexstart)

  if(hexes[i].typ==0)then
   if(rnd()>.03)then
    hexes[i].typ=flr(rnd(3))+1
--   else
--    if(rnd()>.5)hexes[i].typ=6
   end
  end
  hexes[i].rot=flr(rnd(6))
 end
end
function generatemap()
 local len,sid,i=7
 local rndrot=flr(rnd(6))
 --m_hex(4,3+rndrot)--starthex
 i=1
 repeat
  cleanhexes()
	 hexstart=flr(rnd(64))+1
	 rndrot=flr(rnd(6))
	 hexes[hexstart].typ=4
	 hexes[hexstart].rot=rndrot
	 printh("start: "..hexstart)

	 printh("try "..i..":"..rndrot)
	 sid=sidexid(hexstart,rndrot)
  if(sid)printh(sid)
  i+=1
	until sid
 printh("generatemap-length:"..len)
 printh("sideid"..sid)
 repeat --se muere cuando llega a una orilla
  local l=
     expandmap(sidexid(hexstart,rndrot),
           opsideid(rndrot),len)
  printh("length:"..l)
 until (l and l<1)

 printh("----------------")
 local str=""
 str=("{")
 for i=1,#hexes do
  if(hexes[i].typ!=0)then
   str=str..("{"..i..","
    ..hexes[i].typ
    ..","
    ..hexes[i].rot
    .."},")
  end
 end
 str=str..("},")
 printh(str)
end
function expandmap(id,entryside,
         lenleft)
 if(not id)return lenleft
 if(lenleft<1)then
  hexes[id].typ=5
  hexes[id].connected=false
  hexend=id

  --fillnshufflemap()
  return lenleft
 end
 local i=0--todo:add rnd offset
 local offset = flr(rnd(18))
 printh("'->ExpandMap(id:"..id..","..entryside..","..lenleft..")")
 repeat
  local i2=((i+offset)%18)
  local typ1,rot1=flr(i2/6)+1,
                i2%6
  --local posinarray=
		--					   (hexes[id].typ-1)*6
		--					   +hexes[id].rot+1
  hexes[id].typ=typ1
  hexes[id].rot=rot1
  path1=id2paths(id)[1]
  path2=id2paths(id)[2]
   printh("\t'->try:"..i
       .."   typ="..typ1..", rot="..rot1)
   printh("\t\t'->id: "..id
          ..", p1: "..path1
          ..", p2: "..path2)
  i+=1
 until (i>=18 or
   path1==entryside or
   path2==entryside)
 if i>=18 then
  hexes[id].typ=0
  return nil
 else
  local newentryside=((path1==entryside) and path2 or path1)
  newentryside=(newentryside+2)%6+1
  printh("\t\t\t'->newentryside: "..newentryside)
  local sideid=sidexid(id,(newentryside+2)%6+1)
  if(not sideid or hexes[sideid].typ!=0) return lenleft
  printh("\t\t\t'->sideid: "..sideid)
  return expandmap(sideid,newentryside,lenleft-1)
 end
end
-->8
--update functions
_perc=0
function _upd_splash()
 if t()>2 then
   music(0)
   _perc=0
   _upd,_drw=_upd_intro,_drw_intro
 end
 if _perc<1 then
 	_perc+=.03
 end
end
function _upd_intro()
 if delay==0 then
	 get_mouse()-- +abajo:obtiene mb
	 if (mb!=0) then
	  delay=15
   sfx(2)
   shake=2
   pointer_dust()
	 end
	else
	 delay-=1
	 if(delay<1)then
	  hiscores_og={}
	 	for i=1,6 do
	 		hiscores_og[i]=hiscores[i]
	 	end
	 	_upd,_drw,ticks=_upd_play,_drw_play,0
	 end
	end
end

function _upd_bonus()
 if not boxes then
  boxes={}
  prize=-1
  for i=0,2 do
   local s={x=12+i*36,y=56,t=-i*8,
	   upd=function(s)
	    s.t+=1
	    
	   end
	  }
   add(boxes,s)
  end
 end
end
function _upd_play()
 if delay==0 then
  --cada 3 niveles pasa mas rapido
  timer-=ceil(round/3) * 1/30
	 get_mouse()
	 for h in all(hexes)do
	  h:update()
	 end
	 if(hexes[hexend].connected)then
	  --win!
	  delay=10
	  shake=5
	  sfx(4)
	  local cnt=countconnected()
	  bonust=cnt*5--cuanto es el bonus
	  bonust+=round
	  
	  score+=cnt
	  if score>=200 then--medal  
				ng_unlock_medal(3)
			end
	  if cnt<4 then--medal
				ng_unlock_medal(4)
			elseif cnt>11 then
				ng_unlock_medal(5)
	  end
	 end-- ^ endgame condition
	else
	 delay-=1
	 if(delay<1)then
	  delay=10--falling score
	  startanimation=false--exit animation
 	  
			update_hiscores()
 	 _upd,_drw,ticks=_upd_score,_drw_score,0
	 end
 end

 if timer<0.0001 then
  sfx(6) --gameover!
  delay=15
  shake=35
	 _upd,_drw,ticks=_upd_gameover,
	           _drw_gameover,0
 end
end
function _upd_score()
 get_mouse()
 if(bonust>0 and delay<1)then
  bonust-=1
  timer+=1
 end
 if delay > 0 then
  delay-=1
 else
	 if (mb!=0) and bonust<1 then
	  sfx(2)
	  delay2=15
	  shake=3
	  startanimation=true
	  pointer_dust()
	 end
	 if(startanimation)then
		 if(delay2>0)then
		  delay2-=1
		 else
		  reset()
		  startanimation=false
	   round+=1
	   if round==20 then--medal  
			 	ng_unlock_medal(2)
		  elseif round==10 then
			 	ng_unlock_medal(1)		  
		  end
		  _upd,_drw,ticks=_upd_play,_drw_play,0
		 end
	 end
 end
 --mas de 60 segundos aqui
 if ticks==3600 then--medal  
				ng_unlock_medal(7)
	end
end
function update_hiscores(gameover)
 if(gameover)then
  hiscores={}
  for i=1,6 do
  	hiscores[i]=hiscores_og[i]
  end
 end
 if(score>hiscore)then
  hiscore=score
  dset(0,hiscore)
--	   ng_post_score(_scoreboard,score)
 end
 add(hiscores,score)
 sort(hiscores,function(a,b)
   return a<b
 end)
	for i=1,6 do
		dset(10+i,hiscores[i])
	end
end
function _upd_gameover()
 get_mouse()
 if delay > 0 then
  delay-=1
 else
	 if (mb!=0) then
	  delay2=15
	  shake=3
	  sfx(2)
	  startanimation=true
	  pointer_dust()
	 end
	 if(startanimation)then
		 if(delay2>0)then
		  delay2-=1
		 else
		  sfx(3)
				update_hiscores(true)--for gover re uses hiscores_og
		  score,timer,round=0,60,1
		  retries+=1
		  if retries>=10 then--medal  
				 ng_unlock_medal(8)
				end
		  _upd,_drw,ticks=_upd_intro,_drw_intro,0
		  reset()
		  startanimation=false
		 end
	 end
 end
end
--lo sig se usa en los _upd
function get_mouse()
 --mouse control
 mbprev=mb
 mx,my,mb=stat(32),stat(33),
          stat(34)
 if(mb!=0)then
  if(mb==mbprev)mb=0mbtimeout=10
 else
  mbtimeout=0
 end
 if(mbtimeout>0) then
  mbtimeout=mbtimeout-1
  mb=0
 end--/mouse control
end
-->8
--draws
function _drw_splash()
 cls(0)
 circfill(64,64,38*_perc,12)
 ovalfill(64-56*_perc,66-18*_perc,64+56*_perc,66+18*_perc,11)
 printoc("cool",56,8,10)
 printoc("math",64,8,10)
 printoc("games",72,8,10)
 printoc("coolmathgames.com",118,7,1)
end
function _drw_intro()
 cls(1)
 local ofy,credits=10,{"by @gnomael","and @marroquinarts","special thanks to","irregulargorilla"}

 draw_bg2()
 --spro(141,102,4,3,4)
 if(ticks%100<10)ofy=ticks%100
 if(ticks%100>90)ofy=-ticks%10
 printoc(credits[(ticks\100)%#credits +1],129-ofy,0,3)         

 draw_rwin(28,32,72,68,12,0)
 for i=0,64 do
  spr(200,35+rnd(3)-1,
          40+rnd(3)-1,8,2)
 end
 pal(7,1)
 srand(time())
 spr(200,35,40,8,2)
 spr(72+((delay>0) and 2 or 0),
      50,70,2,2)
 spr(96,64,70,2,2)
 pal()
 printoc("     red        ",62,8,0)
 printoc("            blue",62,12,0)
 printoc("link     to     ",62,7,0)
 if (time()*2)%1>.3 then
  printoc("click to rotate",89,7,1)
 end
 spr(72+((delay>0) and 2 or 0),
      50,70,2,2)
 spr(96,64,70,2,2)
 printoc("high score: "..hiscore,
         4,6,0)

 local any=0
 for i=1,8 do
  local val=dget(i) or 0 
  local x,y=4,10+i*12
  if(val==1)then
   any+=1
   spro(191+i,x,y)
   if(mx>x and mx<x+8
		    and
		   my>y and my<y+8
		    and s.typ!=0)then
   printo(_medals[i].." medal",mx+6,my,7,0)
   end
  end
 end
 for i=1,8 do
  local val=dget(i) or 0 
  local x,y=4,10+i*12
  if(val!=1)then  
  	if(any>0)spro(209,x,y)
   if(mx>x and mx<x+8
		    and
		   my>y and my<y+8
		    and s.typ!=0)then
    printo(i<6 and _medals[i].." locked medal"
               or "locked secret medal",
           mx+6,my,7,0)
   end
  	
  end
  
 end
 if my<30 and mx>30 and mx<97 then
   if(_perc<1)_perc+=.1
 else
   if(_perc>0)_perc-=.1
 end
 if _perc>0 then
 	 draw_rwin(42,10,46,58*_perc,3,0) 
 	 for i=1,_perc*6 do
 	 	printo(i..". ",50,10+i*8,6,0)
 	 	printo(hiscores[i],65,10+i*8,7,0)
 	 end
 end
 draw_pointer()
 --pal(14,-4,1)
end
function _drw_play()
 cls(1)
 draw_bg()--funcion esta + abajo
 for h in all(hexes)do
  h:draw()
 end
 
 draw_timer()
 draw_pointer()
end
function _drw_bonus()
 cls(0)
 pal(1,0)pal(0,1)
 draw_bg()--funcion esta + abajo
 pal()
 for h in all(hexes)do
  h:draw()
 end
 spro(136,44,16,5,4)
 
 --bomb
 palt(0,false)palt(14,true)
 spro(236,64,64,2,2)
 palt()
 
 local lapse=6
 if(ticks%60==0)lapse+=ticks\60
 --if boxes then
	 for s in all(boxes) do
	  s:upd()
	  if(s.t%lapse>2)	 spro(128,s.x,s.y,4,4)
	  print(s.t,s.x,s.y,7)
		end

	--end

 --draw_timer()
 draw_pointer()
end
function draw_timer()
 local barsc={[0]=8,10,11}
 local of,w=3,119--offset
 
 if(timer>100*(#barsc+1)) then
  timer=100*(#barsc+1)-.1

		ng_unlock_medal(6)
			
 end
 local tim2,bars=timer%100,timer\100
-- if(bars>#barsc)then
--  bars,timer,tim2=#barsc-1,300,99
-- end
 --local
 rectfill(0+of,0+of,
          120+of,of+5,bars==10 and 14 or 9)
 if(bars>0) rectfill(1+of,1+of,w+of,of+5-1,barsc[bars-1])
 rectfill(1+of,1+of,
          1+of+(tim2/100)*w,of+4,
          (timer<35 and bars<2 and (time()*2)%1>.7)
          and 2 or barsc[bars])
 printoc("round: "..round
     .."\tscore: "..score
     .."\ttime: "
        ..flr(timer),
      119,6,5)
--?bars,1,1,8     
--?tim2,1,10,8     
end
function _drw_score()
 cls(1)
 --pal(1,0)pal(12,1)pal(11,3)
 draw_bg()
 draw_timer()
 for h in all(hexes)do
  h:draw()
 end
 pal()
 local lerped=lerp(delay/10)*100
 draw_rwin(26,30-lerped,76,72,
            10,9)
 draw_rwin(28,32-lerped,72,68,
            1,9)
 printoc("round: "..round,
          40-lerped,7,5)
 if(score>hiscore)then
  printoc("high score: "..score,
          50-lerped,9,5)
 else
  printoc("score: "..score,
          50-lerped,7,5)
 end
 printoc("bonus time: "
--        ..countconnected()*5,
										..bonust,
          60-lerped,7,5)

 spr(72+((delay2>0) and 2 or 0),
      50,70-lerped,2,2)
 spr(96,64,70-lerped,2,2)
 if(bonust<1 and (time()*2)%1>.3) then
  printoc("click to continue",
           90-lerped,6,5)
 end
 draw_pointer()
end
function _drw_gameover()
 cls(1)
 draw_bg()--funcion esta + abajo
 for h in all(hexes)do
  h:draw()
 end
 draw_timer()

 local lerped=lerp(delay/10)*100
 --if(delay)printh(delay.." lerp: "..lerped)
 draw_rwin(26,30-lerped,76,72,
            10,9)
 draw_rwin(28,32-lerped,72,68,
            1,9)

 printoc("round: "..round,
          50-lerped,7,5)
 if(score>hiscore)then
  printoc("high score: "..score,
          60-lerped,9,5)
 else
  printoc("score: "..score,
          60-lerped,7,5)
 end
 printoc("timeout!",
          40-lerped,8,9)

 spr(72+((delay2>0) and 2 or 0),
      50,70-lerped,2,2)
 spr(96,64,70-lerped,2,2)
 
 if (time()*2)%1>.3 then
  printoc("click to restart",
          90-lerped,6,5)
 end
 draw_pointer()
end
--lo sig se usa en los _drw
function draw_bg()
 srand(1)
 for i=1,30 do
  for j=1,30 do
   if(rnd()>.5)print("ˇ",i*4-1,j*4,0)
  end
 end
 srand(time())
 rect(1,1,126,126,0)
 --rect(15,21,111,106,0)
end
function draw_bg2()
 srand(flr(time()/.5))
 for i=1,30 do
  for j=1,30 do
   if(rnd()>.5)print("░",i*4-1,j*4,3)
  end
 end
 srand(time())
 rect(1,1,126,126,0)
 --rect(15,21,111,106,0)
end
function draw_pointer()
 spr(208,stat(32),stat(33))
end
-->8
--libs
--fxs
_fxs={}
function pointer_dust()
     for i=0,16 do
      m_dust(mx,my,
             rnd(8)-4,rnd(12)-6,
             30,{8,9,10})
     end
end
function m_fx(x,y,dx,dy,life,c)
 s={x=x,y=y,dx=dx,dy=dy,
    life=life,c=c or {},ci=0,
    drw=function(s)
     u_fx(s)
--     circ(s.x,s.y,2.5,s.cnow)
    end,
    destroy=x_fx
   }
 add(_fxs,s) return s
end
function x_fx(s)
 del(_fxs,s)
end
function u_fx(s)
 s.cnow,s.cnow2=s.c[ceil(s.ci)%#s.c+1],
                s.c[ceil(s.ci+2)%#s.c+1]
 s.ci+=.25
 if(s.life<0 or s.y>128)s:destroy()return
 s.x+=s.dx
 s.y+=s.dy
 s.life-=1
end
dusts={}
function m_dust(x,y,dx,dy,life,c)
	local s=m_fx(x,y,dx,dy,life,c)
	s.upd=function(s)
  u_fx(s)
  s.y+=(30-s.life)--grav
 end
	s.drw,s.destroy=function(s)
		s:upd() pset(s.x,s.y,s.cnow)
	end,function(s)--destroy
		del(dusts,s) x_fx(s)
	end
	add(dusts,s) return s
end
points={}
function m_points(x,y,txt,life)
 
 local s=m_fx(x,y,0,-.3,
         life or 45,
         (#txt>3)and {14} or {11})
s.txt=txt..""
 s.drw,s.destroy=function(s)
 	u_fx(s) 
 	printo(s.txt,s.x,s.y,
 	 (ticks%15>7) and s.cnow or 6,1)
 end,function(s)--destroy
 	del(points,s) x_fx(s)
 end
 add(points,s)return s
end
hearts={}
function m_heart(x,y,dx,dy,life)
	local s=m_fx(x,y,dx,dy,life,{8,12,8,7,8,7})
	s.drw,s.destroy=function(s)
		u_fx(s) printo("♥",s.x,s.y,s.cnow,cnoww)
	end,function(s)--destroy
		del(hearts,s) x_fx(s)
	end
	add(hearts,s) return s
end



function spro(sp,x,y,a,b,h,v,transparent)
 local a=a or 1
 local b=b or 1
 local h=h or false
 local v=v or false
 local transp=transparent or 0
 outline=1
 --palr(transp)
 pal()
 for i=0,15 do pal(i,outline) end
 for i=-1,1 do for j=-1,1 do
  spr(sp,x+i,y+j,a,b,h,v)
 end end
 pal()
 --palr(transp)
 spr(sp,x,y,a,b,h,v)
end
function printo(str, x, y, c0, c1)
	local xx,yy
	for xx = -1, 1 do
	 for yy = -1, 1 do
	 print(str, x+xx, y+yy, c1)
	 end
	end
	print(str,x,y,c0)
end
function printoc(str,y,c0,c1)
 local xs=0
 for i=0,#str do
  if(sub(str,i,i)=="❎")xs+=1
 end
 local x=(128-(#str*4+xs*4)+2)/2

 printo(str,x,y,c0,c1)
end

function printc(str,y,c0)
 local xs=0
 for i=0,#str do
  if(sub(str,i,i)=="❎")xs+=1
 end
 local x=(128-(#str*4+xs*4)+2)/2

 print(str,x,y,c0)
end


-------------------------------
function draw_rwin(_x,_y,_w,_h,_c1,_c2)
 -- would check screen bounds but may want to scroll window on?
 if (_w<12 or _h<12) return(false) -- min size
 -- okay draw inside
 rectfill(_x+3,_y+1,_x+_w-3,_y+_h-1,_c1) -- x big middle bit
 line(_x+2,_y+3,_x+2,_y+_h-3,_c1) -- x left edge taller
 line(_x+1,_y+5,_x+1,_y+_h-5,_c1) -- x left edge shorter
 line(_x+_w-2,_y+3,_x+_w-2,_y+_h-3,_c1) -- x right edge taller
 line(_x+_w-1,_y+5,_x+_w-1,_y+_h-5,_c1) -- x right edge shorter
 --now the border left side
 line(_x,_y+5,_x,_y+_h-5,_c2) -- x longest leftmost edge
 line(_x+1,_y+3,_x+1,_y+4,_c2) -- x 2 left top
 line(_x+1,_y+_h-4,_x+1,_y+_h-3,_c2) -- x 2 left btm
 pset(_x+2,_y+2,_c2)  -- x 1 top dot
 pset(_x+2,_y+_h-2,_c2)  -- x 1 btm dot
 line(_x+3,_y+1,_x+4,_y+1,_c2)  -- x 2 top curve
 line(_x+3,_y+_h-1,_x+4,_y+_h-1,_c2)  -- x 2 btm curve
 --now the border right side
 line(_x+_w,_y+5,_x+_w,_y+_h-5,_c2) -- x longest leftmost edge
 line(_x+_w-1,_y+3,_x+_w-1,_y+4,_c2) -- x 2 left top
 line(_x+_w-1,_y+_h-4,_x+_w-1,_y+_h-3,_c2) -- x 2 left btm
 pset(_x+_w-2,_y+2,_c2)  -- x 1 top dot
 pset(_x+_w-2,_y+_h-2,_c2)  -- x 1 btm dot
 line(_x+_w-3,_y+1,_x+_w-4,_y+1,_c2)  -- x 2 top curve
 line(_x+_w-3,_y+_h-1,_x+_w-4,_y+_h-1,_c2)  -- x 2 btm curve
 -- top and bottom!
 line(_x+5,_y,_x+_w-5,_y,_c2) -- x top
 line(_x+5,_y+_h,_x+_w-5,_y+_h,_c2) -- x bottom
end

function lerp(x)
 return x*x*x
end
function sort(a,cmp)
   for i=1,#a do
       local j = i
       while j > 1 and cmp(a[j-1],a[j]) do
           a[j],a[j-1] = a[j-1],a[j]
     j = j - 1
       end
   end
end

-->8
_scoreboard=9219
--medals:
--1: level 10    59991
--2: level 20    59992
--3: score 200   59993
--4: short path  59994
--5: long path   59995
--6: fill bar    59996
--7: no continue 59997
--8: 20 govers   59998
_medalsid={
"59991",
"59992",
"59993",
"59994",
"59995",
"59996",
"59997",
"59998"
}
_medals={
"reached round 10",--done
"reached round 20",--done
"big score",--done 100
"shortest path",--done
"long long path",--done
"all the time",--done
"half time rest",--done
"perseverance"--done
}
function ng_unlock_medal(num)
 if(num<1 or num>8)return
 local id,name,sprite=_medalsid[num],_medals[num],191+num
 printh("unlocking medal "..num)
 local val=dget(num) or 0
 printh(val)
 if(val!=1)then
  dset(num,1)
  printh("unlocked medal "..num)
--	 if(debug)then 
	  
	  add(ng_medal_popups,{spawntime=time(),name=name,sprite=sprite})
--	 else
--		 add(ng_active_medals,{id=id,name=name,sprite=sprite})
--		end
	end
end

function ng_post_score(id,score,decimal_places)
	ng_post_score_id=id
	ng_post_score_value=score
	ng_post_score_decimals=decimal_places
end

function ng_get_scoreboard(id,skip)
	ng_get_scoreboard_id=id
	ng_get_scoreboard_skip=skip
	ng_active_scoreboard={name="...loading...",skip=skip or 1}
end

ng_active_medals={}
ng_medal_popups={}
function newgrounds_update()
	local mtype=peek(0x5f81)
	if (mtype==1) ng_username=ng_readstring(2)
	if (mtype==2) ng_read_medal_response()
	if (mtype==3) ng_read_scoreboard_start()
	if (mtype==4) ng_read_scoreboard_item()

	if (mtype!=0) memset(0x5f80,0,128)
	if peek(0x5f80)==0 then
		if #ng_active_medals>0 and not ng_current_medal then
			ng_current_medal=ng_active_medals[1]
			del(ng_active_medals,ng_current_medal)
			local id=ng_current_medal.id
			poke(0x5f80,1)
			ng_write_string_digits(id,2)
		elseif ng_get_scoreboard_id then
			poke(0x5f80,3)
			ng_write_string_digits(ng_get_scoreboard_id,2)
			ng_write_number(ng_get_scoreboard_skip or 1,3+#ng_get_scoreboard_id,0)
			ng_get_scoreboard_id=nil
		elseif ng_post_score_id then
			poke(0x5f80,4)
			ng_write_string_digits(ng_post_score_id,2)
			ng_write_number(ng_post_score_value,3+#ng_post_score_id,ng_post_score_decimals or 0)
			ng_post_score_id=nil
		end
	end

	for popup in all(ng_medal_popups) do
		if time()>popup.spawntime+4.1 then
			del(ng_medal_popups,popup)
		end
	end
end

function newgrounds_medal_popups()
	local yoffset=0
	for popup in all(ng_medal_popups) do
		local width=#popup.name*4+2
		local t=mid(abs(time()-popup.spawntime-2)-1,1)
		t=1-t*t
		yoffset=(yoffset-13)*t
		local y=129+yoffset
		
		rectfill(126-width,y,126,y+8,0)
		rect(126-width,y,126,y+8,5)
		print(popup.name,128-width,y+2,6)
		printo("unlocked!",128-width,y+2-8,6,1)
		if (popup.sprite!=0) spr(popup.sprite,117-width,y)
	end
end

function newgrounds_draw_active_scoreboard()
	if (not ng_active_scoreboard) return
	fillp(0b1111000011110000)
	rectfill(8,28,119,100,1)
	fillp()
	rect(8,28,119,100,1)
	print(ng_active_scoreboard.name,64-#ng_active_scoreboard.name*2,30,12)
	print("⬅️prev  next➡️   ⬇️close",15,94,13)
	for i=1,#ng_active_scoreboard do
		local entry=ng_active_scoreboard[i]
		local y=30+6*i
		local scorewidth=#entry.score*4
		local namex=#entry.position*4+12
		local namespace=116-scorewidth-namex
		local maxscroll=max(#entry.username*4-namespace)
		local scroll=mid(time()*6%(maxscroll+12)-6,maxscroll)
		print(entry.position,10,y,12)
		clip(namex,y,namespace,6)
		print(entry.username,namex-scroll,y,13)
		clip()
		print(entry.score,119-scorewidth,y,7)
	end
	if (btnp(0) and ng_active_scoreboard.skip>1) ng_get_scoreboard(ng_active_scoreboard.id,ng_active_scoreboard.skip-10)
	if (btnp(1)) ng_get_scoreboard(ng_active_scoreboard.id,ng_active_scoreboard.skip+10)
	if (btnp(3)) ng_active_scoreboard=nil
end

function ng_read_scoreboard_start()
	local addr
	ng_active_scoreboard={}
	ng_active_scoreboard.name,addr=ng_readstring(2)
	ng_active_scoreboard.id,addr=ng_readstring(addr)
	ng_active_scoreboard.skip=ng_readstring(addr)+0
end

function ng_read_scoreboard_item()
	local addr=3+peek(0x5f82)
	local entry={
		position=ng_readstring(2),
		username=ng_readstring(addr)
	}
	entry.score=ng_readstring(addr+1+#entry.username)
	add(ng_active_scoreboard,entry)
end

function ng_read_medal_response()
	ng_current_medal.spawntime=time()
	if (peek(0x5f82)==1) add(ng_medal_popups,ng_current_medal)
	ng_current_medal=nil
end

function ng_readstring(offset)
	offset+=0x5f80
	local count=peek(offset)
	local output=""
	for i=1,count do
		-- if you get an error here:
		-- make sure to use pico8 0.2.0
		-- (or later!)
		output=output..chr(peek(offset+i)+32)
	end
	return output,offset-0x5f7f+count
end

function ng_write_string_digits(digits,offset)
	offset+=0x5f80
	-- if you get an error here:
	-- did you forget to send your
	-- id-number as a string value?
	poke(offset,#digits)
	for i=1,#digits do
		poke(offset+i,sub(digits,i,i)+0)
	end
end

function ng_write_number(number,offset,decimal_places)
	number=max(number)
	offset+=0x5f80
	poke(offset,5+decimal_places)
	for i=1,5+decimal_places do
		poke(offset+i,number/10^(5-i)%10)
		if (i==5) number%=1
	end
end
__gfx__
00000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb310000000
0000bbbb310000000000bbbb310000000000bbbb450000000000bbbb310000000000bbbb310000000000bbbb450000000000bbbb310000000000bbbb31000000
000bbbbbb3100000000a9bbbb3100000000bbbb9a9500000000bbbbbb3100000000a9bbbb3100000000bbbb9a9500000000bbbbbb3100000000a9bbbb3100000
00b3b3b3bb31000000aa9bbbbb31000000bbbbb9aa41000000b3bb3b3b31000000aaa9bbbb31000000bbbb9aaa41000000bbbbb3bb31000000aaa9bbbb310000
0bbbbb3bbbb310000b9aa9b3bbb310000bbb3b9aa9b310000bbbbbb3bbb310000b9aa9bb3bb310000b3bbb9aa9b310000bbb3bbb3bb310000b9aa9bb3bb31000
bbbbbbbbbbbb3100bbb9aa9bb3bb3100b3bbb9aa9bbb3100bbbbbbbbbbbb3100bbb9aa9bbb3b3100bbb3b9aa9bbb3100bbbbbbbbbbbb3100bbb9aa9bbbbb3100
9999999999994200bbb9aa9bbb3b3100bbbbb9aa9bbb31009999999999994200bbb9aa9bb3bb3100bb3bb9aa9bbb31009999999bbbbb3100bbb9aaa9bbbb3100
aaaaaaaaaaaa9500bbbb9aa9bbbb3100bb3b9aa9bbbb3100aaaaaaaaaaaa9500b3bb9aa9bb3b3100bbbb9aa9b3bb3100aaaaaaa9bbbb3100b3bb9aa9bbbb3100
aaaaaaaaaaaa9500bbb39aa9bbbb3100bbbb9aa9bb3b3100aaaaaaaaaaaa9500bbbb9aa9bbbb3100b3bb9aa9bb3b3100aaaaaaaa9bbb3100bb3b9aaa9bbb3100
9999999999994200bbbbb9aa9bbb3100bbb9aa9bbbbb31009999999999994200bb3bb9aa9bbb3100bbb9aa9bb3bb3100999999aa9bbb3100bbbb9aa9bbbb3100
bbbbbbbbbbbb3100bbbbb9aa9bbb3100bbb9aa9bbbbb3100bbbbbbbbbbbb3100bbb3b9aa9bbb3100bbb9aa9bbbbb3100bbbbbb9aa9bb3100bbb9aaa9b3bb3100
0bb3bb3bbbb310000b3bbb9aa9b310000b9aa9b3bbb310000bbb3bb3bbb310000b3bbb9aa9b310000b9aa9bbbbb310000bb3bb9aa9b310000b9aaa9b3bb31000
00bbb3b3bb31000000bbbb9aaa41000000aaa9bbbb31000000bbbb3b3b31000000bbbb9aaa41000000aaa9bb3b31000000bb3bb9aa41000000aaa9bbbb310000
000bbbbbb3100000000bbbb9a9500000000a9bbbb3100000000bbbbbb3100000000bbbb9a9500000000a9bbbb3100000000bbbb9a9100000000a9bbbb3100000
0000bbbb310000000000bbbb450000000000bbbb310000000000bbbb310000000000bbbb450000000000bbbb310000000000bbbb410000000000bbbb31000000
00000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb310000000
00000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb310000000
0000bbbb410000000000bbbb310000000000bbbb450000000000bbbb310000000000bbbb310000000000bbbb3100000000009bbb950000000000bbb945000000
000bbbb9a9100000000a9bbbb3100000000bbbb9a9500000000bbbbbb3100000000bbbbbb3100000000a9bbbb3100000000a9bb9aa500000000bbb9aa9500000
00bb3b9aaa41000000aaa9b3bb31000000bbbb9aaa41000000bbbb3bbb31000000bbbbbbbb31000000aaa9bb3b31000000aaa99aaa91000000b3b9aaaa410000
0bb3bb9aa9b310000b9aa9bb3bb310000bb3bb9aa9b310000bbbb3bbbbb310000bbbb3bbbbb3100009aaaa9bbbb310000b9aa99aa9bb10000bbb9aaaa9b31000
bbbbb9aaa9bb3100bbb9aa9bbbbb3100bb3bb9aa9bbb3100bbbbbbbbbbbb3100bbbbbbbbbbbb3100bb9aaa99bbbb3100bb9aaaaaa9bb3100bbb9aaaa9bbb3100
999999aa9bbb3100bbb9aaa999994200bbbb9aaa9bbb3100bbbbb9999999420099999999bb3b31009999aaa9bbbb3100bbb9aaaa9bbb3100bbb9aaa999993100
aaaaaaaa9bbb3100bbbb9aaaaaaa9500bbbb9aa9bbbb3100bbbb9aaaaaaa9500aaaaaaaa9bbb3100aaaaaaa9bb3b3100bbb9aaaa9bbb3100b3b9aaaaaaaa9500
aaaaaaa9bb3b3100bbbbb9aaaaaa9500bbb9aaa9b3bb3100b3bb9aaaaaaa9500aaaaaaaa9b3b3100aaaaaaa9bbbb3100b3bb9aa9bb3b3100bbb9aaaaaaaa9500
9999999bbbbb3100bb3bbb9999994200bbbb9aa9bb3b3100bbb9aaa99999420099999aaa9bbb31009999999bbb3b3100bbbbb99bbbbb3100bb3b999999993100
bbbbbbbbbbbb3100bbb3bbbbbbbb3100bb3b9aaa9bbb3100bbb9aa9bbbbb3100bbb9aaaa9bbb3100bbbbbbbbbbbb3100bbbbbbbbbbbb3100bbbbbbbbbbbb3100
0bbbbbb3bbb310000bbbbb3bbbb310000bbbb9aaa9b310000b9aa9bb3bb310000b9aaaa9bbb310000bbbb3bbbbb310000bbbbbbbbbb310000bbbbbb3bbb31000
00bbbb3bbb31000000bbbbbbbb31000000bbbb9aaa41000000aaa9b3bb31000000aaaa9b3b31000000bbbbbbbb31000000bbb3b3bb31000000bbbbbbbb310000
000bbbbbb3100000000bbbbbb3100000000bbbb9a9500000000a9bbbb3100000000aa9bbb3100000000bbbbbb3100000000bbbbbb3100000000bbbbbb3100000
0000bbbb310000000000bbbb310000000000bbbb450000000000bbbb3100000000009bbb310000000000bbbb310000000000bbbb310000000000bbbb31000000
00000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb310000000
00000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb310000000
0000bbbb310000000000bbbb310000000000bbbb310000000000bbbb310000000000bbbb450000000000bbbb310000000000bbbb310000000000bbbb31000000
000bbbbbb3100000000bbbbbb3100000000bbbbbb3100000000a9bbbb3100000000bbbb9a4500000000bbbbbb3100000000bbbbbb3100000000bbbbbb3100000
00bbbbbbbb31000000bb3b3bbb31000000bbbb3bbb31000000aaa9bbbb31000000bbbb9aaa41000000bbb3bbbb31000000bbbbb3bb31000000b3bb3bbb310000
0bbbbbb3bbb310000bbbbbbbbbb310000bbbbbbbbbb3100009aaa9bbbbb310000bb3bb9aa9b310000bbbbbbbbbb310000bbbbbbbbbb310000bbbbbbbbbb31000
bb3bbbbbbbbb3100bbbbbbbbbbbb3100bbbbbbbbb3bb3100bb9aaa9bbbbb3100bbbbb9aaa9bb3100bbb3bbbbbbbb3100bbb3bbbbbbbb3100bbbbbbbbbbbb3100
bbbb999999994200b3bbb99bbb3b31009999988bbbbb3100bb9aa88b3bbb3100b3bbb88a9bbb3100bbbbb88999994200bbbbb88bbbbb3100bb3bb88bbbbb3100
b3b9aaaaaaaa9500bbbb9aa9bbbb3100aaaa8f82bb3b3100bbb98f82bb3b3100bbbb8f82bbbb3100bbbb8f82aaaa9500bb3b8f82bb3b3100bbbb8f82bbbb3100
bbb9aaaaaaaa9500bbbb9aaa9bbb3100aaaa8882bbbb3100b3bb8882bbbb3100bbbb8882bb3b3100bbbb8882aaaa9500bbbb88829bbb3100bbbb8882bb3b3100
bbb9aaa999994200bbb9aaaa9bbb31009999922bbbbb3100bbbbb22bbb3b3100bbbbb22bbbbb3100bbbbb22999994200bbbbb22a9bbb3100bbbb922bbbbb3100
bbb9aaaa9bbb3100bb9aa99aa9bb3100bbbbbbbbbbbb3100bbbbbbbbbbbb3100bbbbbbbbbbbb3100bb3bbbbbbbbb3100bbbbb9aaa9bb3100bbb9aa9bbbbb3100
0bbb9aaaa9b310000b9aa99aa9b310000bbbbbbb3bb310000bbbbbbbbbb310000bbbbbb3bbb310000bbbbbb3bbb310000bbbbb9aa9b310000bb9aa9b3bb31000
00bbb9aaaa41000000aa9bb9aa41000000bbb3bbbb31000000bb3bbbbb31000000bbb3bbbb31000000bb3bbbbb31000000b3bbb9aa410000009aa9bbbb310000
000b3b9aa9500000000a9bb9a9500000000bbbbbb3100000000bbbbbb3100000000bbbbbb3100000000bbbbbb3100000000bbbb9a4500000000aa9bbb3100000
0000bbb9450000000000bbbb450000000000bbbb310000000000bbbb310000000000bbbb310000000000bbbb310000000000bbbb9200000000009bbb31000000
00000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb310000000
00000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb3100000000000055500000000
0000bbbb310000000000bbbb310000000000bbbb450000000000bbbb310000000000bbbb310000000000bbbb310000000000bbbb310000000000500050000000
000bbbbbb3100000000a9bbbb3100000000bbbb9a4500000000bbbbbb3100000000bbbbbb3100000000bbbbbb3100000000bbbbbb31000000005000005000000
00bbbb3bbb31000000aaa9bbbb31000000bbbb9aaa41000000bbb3bbbb31000000bbbbb3bb31000000b3bb3bbb31000000b111111b3100000050000000500000
0bbbbbbbbbb3100009aaa9bbbbb310000bb3bb9aa9b310000bbbbbbbbbb310000bbbbbbbbbb310000bbbbbbbbbb310000b14444441b310000500000000050000
bbbbbbbbb3bb3100bb9aaa9bbbbb3100bbbbb9aaa9bb3100bbb3bbbbbbbb3100bbb3bbbbbbbb3100bbbbbbbbbbbb3100bb1c111161bb31005000000000005000
99999ccbbbbb3100bb9aaccb3bbb3100b3bbbcca9bbb3100bbbbbcc999994200bbbbbccbbbbb3100bb3bbccbbbbb3100bb1c111161bb31005000000000005000
aaaac6cdbb3b3100bbb9c6cdbb3b3100bbbbc6cdbbbb3100bbbbc6cdaaaa9500bb3bc6cdbb3b3100bbbbc6cdbbbb3100bb31cff61b3b31005000000000005000
aaaacccdbbbb3100b3bbcccdbbbb3100bbbbcccdbb3b3100bbbbcccdaaaa9500bbbbcccd9bbb3100bbbbcccdbb3b3100bbbb1c61bbbb31005000000000005000
99999ddbbbbb3100bbbbbddbbb3b3100bbbbbddbbbbb3100bbbbbdd999994200bbbbbdda9bbb3100bbbb9ddbbbbb3100bbb161161bbb31005000000000005000
bbbbbbbbbbbb3100bbbbbbbbbbbb3100bbbbbbbbbbbb3100bb3bbbbbbbbb3100bbbbb9aaa9bb3100bbb9aa9bbbbb3100bb1cffff61bb31005000000000005000
0bbbbbbb3bb310000bbbbbbbbbb310000bbbbbb3bbb310000bbbbbb3bbb310000bbbbb9aa9b310000bb9aa9b3bb310000b14444441b310000500000000050000
00bbb3bbbb31000000bb3bbbbb31000000bbb3bbbb31000000bb3bbbbb31000000b3bbb9aa410000009aa9bbbb31000000b111111b3100000050000000500000
000bbbbbb3100000000bbbbbb3100000000bbbbbb3100000000bbbbbb3100000000bbbb9a4500000000aa9bbb3100000000bbbbbb31000000005000005000000
0000bbbb310000000000bbbb310000000000bbbb310000000000bbbb310000000000bbbb9200000000009bbb310000000000bbbb310000000000500050000000
00000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb31000000000000bb3100000000000055500000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000077000000000077000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000077707777770777000000
000eeeeeeeeeeeeeeeeeeeeeeeeee000000eeeeeeeeeeeeeeeeeeeeeeeeee0000777700000007000007700000077000770007770000077777777777777000000
0088eeeeeeeeeeeeeeeeeeeeeeee88000088eeeeeeeeeeeeeeeeeeeeeeee88000777777000077700007770077077000770077777000077777000077777000000
00888eeeeeeeeeeeeeeeeeeeeee8880000888eeeeeeeeeeeeeeeeeeeeee888000770077700777770007770077077000770777077000007700000000770000000
00888822222222222222222222888800008888dddddddddddddddddddd8888000770007707777777007777077077000770777000000007700000000770000000
0088822222222227722222222228880000888dddddddddd77dddddddddd888000770077707770077707777077077000770077000000077007700770077000000
008882222222227aa72222222228880000888ddddddddd7aa7ddddddddd888000777777007700007707777077077000770077700000077077007700077000000
0088822222222aaaaaa222222228880000888ddddddddaaaaaadddddddd888000777777707700007707707777077000770007770000077077707770077000000
008882222222aaa99aaa22222228880000888dddddddaaa99aaaddddddd888000770077707700007707707777077000770000770000077077707770077000000
00888222222aaa9229aaa2222228880000888ddddddaaa9dd9aaadddddd888000770007707700007707707777077700770000777000077007700770077000000
0088822222aaa922229aaa222228880000888dddddaaa9dddd9aaaddddd888000770007700770077707700777007700770000077000077700000000777000000
008882222aaa9222222aaaa22228880000888ddddaaa9ddddddaaaadddd888000770077700777777007700777007777770770077000077700000000777000000
008882222aaa2222222aaa922228880000888ddddaaadddddddaaa9dddd888000777777000077770007700077000777700777777000007770000007770000000
0088822229aa222222aaa9222228880000888dddd9aaddddddaaa9ddddd888000777770000007700007700077000077000077770000000777000077770000000
00888222229aa2222aaa92222228880000888ddddd9aaddddaaa9dddddd888000000000000000000000000000000000000000000000000077777777700000000
008882222229aa22aaa922222228880000888dddddd9aaddaaa9ddddddd888000000000000000000000000000000000000000000000000000007777000000000
008882222222222aaa9222222228880000888ddddddddddaaa9dddddddd888000777700000007000007700077077000000770000000000000777770000000000
00888222222222aaa92222222228880000888dddddddddaaa9ddddddddd888000777777000077700007700077077700770777000000000007777000000000000
00888222222222aaa22222222228880000888dddddddddaaadddddddddd888000770077700777770007700077077700770777700000000000000000000000000
0088822222222299922222222228880000888ddddddddd999dddddddddd888000770007707777777007700077077770770777770000000000000000000000000
0088822222222222222222222228880000888dddddddddddddddddddddd888000770077707770077707700077077770770770777007770770007077707070000
0088822222222227222222222228880000888dddddddddd7ddddddddddd888000777777007700007707700077077770770770077007000700777000707770000
00888222222222aaa22222222228880000888dddddddddaaadddddddddd888000777777707700007707700077077077770770077007000700707007000070000
00888222222229aaa92222222228880000888dddddddd9aaa9ddddddddd888000770077707700007707700077077077770770077007770700777077700070000
0088822222222299922222222228880000888ddddddddd999dddddddddd888000770007707700007707770077077077770770077000000000000000000000000
00888822222222222222222222888800008888dddddddddddddddddddd8888000770007700770077700770077077007770770777000000007077070007007770
00881111111111111111111111118800008811111111111111111111111188000770007700777777000777777077007770777770007770777070707070707000
00811111111111111111111111111800008111111111111111111111111118000770007770077770000077770077000770777700007070707070707077000700
00011111111111111111111111111000000111111111111111111111111110000770000770007700000007700077000770777000007770777070007007707770
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000070000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000007770000000000000000000
01111110011111109999999001188110088999900444444004444440044444400000000000000000000000000000000000000000000000000000000000000000
11111111111111111aaaaa11118f88118f88aaa91c0000611c0000611c0000610770077077770007700000077000000077000077000000770000000777000000
1889999999999cc1919a91911188821188829a991cffff611c0000611c0000610770077077770007700077077000000077000077700770777000007777700000
8f88aaaaaaaac6cd19aaa91111922911122aa91111cff61111cff61111c006110770077077000007700077077000000077000077700770777700077707700000
8888aaaaaaaacccd19aaa911119cc91119a99cc1111c6111111c6111111c61110770077077000007700077077000000770700077770770777770077700000000
1229999999999dd1919a919111c6cc119a9ac6cc1160061111600611116ff6110770077077000000770770077000000770700077770770770777007700000000
11111111111111111119111111cccd119aaacccd1c0000611cffff611cffff610777777077770000777700077000000777700077770770770077007770000000
011111100111111009999910011dd11009999dd00444444004444440044444400777777077770000077000077000000777770077077770770077000777000000
76000000000660001111111111111111111111111111111111111111111111110770077077000000777700077000007770770077077770770077000077000000
77600000006006001111111111111111111111111111111111111111111111110770077077000000770770077000007700770077077770770077000077700000
77760000006006001111111111111111111111111111111111111111111111110770077077000007700770077000007700077077007770770777000007700000
77776000011111101111111111111111111111111111111111111111111111110770077077000007700077077000007700077077007770777770077007700000
77660000055555501111111111111111111111111111111111111111111111110770077077777707700077077777707700077077000770777700077777700000
76760000055555501111111111111111111111111111111111111111111111110770077077777707700077077777707700077077000770777000007777000000
00776000055555501111111111111111111111111111111111111111111111110000077000000000000000000000000000000000000000000000000000000000
00666000011111101111111111111111111111111111111111111111111111110000077000000000000000000000000000000000000000000000000000000000
eeeeeeee444eea9eeeeeeeee444eeeae0099aaaa7aa9900000000000000000000889999999999900004444444444400000444444444440000044444444444000
eeeeeee44e444a7eeeeeeee44e449a9e000099999990000000000008800000008f82aaa9aaaaaa90022444444444220002244444444422000224444444442200
eeeee000011e4979eeeee0000114979e099009aaa900990000000028f80000008882aaaa9aaaa9a9002222222222200000222222222220000022222222222000
eeeee011511e449eeeeee011511e49ee990909aa7909099000000028880000000229999999999aa900c000000000600000c000000000600000c0000000006000
eeee00000000eeeeeeee00000000e4ee90009aaa7a90009000000092290000000000000000009aa900c9f0000009600000c000000000600000c0000000006000
eee1111111111eeeeee1111111111eee9009aaaaa7a900900000009aa90000000000000000009aa900cffff9ffff600000c000000000600000c0000000006000
ee011111551111eeee011111551111ee9009aaaaaaa900900000009aa90000000099999999999aa90006f9fff9f6000000069f000ff600000006000000060000
ee011111155111eeee011111155111ee90099aaaaa99009000000099a900000009aaaaaa9aaaa9a900006ff9ff60000000006ff9f96000000000600000600000
e00111111151111ee00111111151111e990099aaa99009900000009a990000009a9aaaa9aaaaaa900000060f060000000000060f060000000000060006000000
e00111111111111ee00111111111111e0990009a900099000000009aa90000009aa9999999999900000060000060000000006000006000000000600000600000
e00011111111110ee00011111111110e0099009a900990000000009aa90000009aa900000000000000060000000600000006000900060000000600f9f0060000
e00001111511100ee00001111511100e0009999a999900000000009cc90000009aa900000000000000c000000000600000c009fff900600000cf9f9f9fff6000
ee000001111000eeee000001111000ee0000009a90000000000000dc6c0000009aa9999999999cc000c222222222600000c9fff9fff9600000c9ffffff9f6000
eee0000000000eeeeee0000000000eee0000009a90000000000000dccc0000009a9aaaa9aaaac6cd024ccc66666c4200024cf9fffffc4200024cf9f9f9fc4200
eeee00000000eeeeeeee00000000eeee00aaaaaaaaaaa0000000000dd000000009aaaaaa9aaacccd024444444444420002444444444442000244444444444200
eeeee000000eeeeeeeeee000000eeeee009999999999900000000000000000000099999999999dd0002222222222200000222222222220000022222222222000
__label__
11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111
10000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001
10111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111101
10199999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999991101
10198888888888888889999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999991101
10198888888888888889999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999991101
10198888888888888889999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999991101
10198888888888888889999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999991101
10199999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999991101
10101011111111101010101010111110101111111110101111111111111111111110101010111110101010111111111111101010101111111111111010111101
1011011010ccd01101100010ccd01011011010ccd01101101011ccd01111111111ccd01000101011ccd00010101111ccd01101100010ccd01111111101101001
101111110ccccd011111011ccccd011111110ccccd011111011ccccd011111111cccc4510111011cccc4511101111ccccd011111011ccccd0111111111110101
10111111a9ccccd0111111ccccccd0111111ccccccd0111111ccccccd0111111cccc9a95111111cccc9a95111111ccccccd0111111ccccccd011111111111101
1010101aa9cccccd00111ccccccccd01111ccccdcccd01101ccdcdcccd01111cccc9aaa400101ccccc9aa401111cdccdcdcd00101ccccccccd00101010111101
101101c9aa9cdcccd010ccccccdcccd010ccccdcccccd011ccccccccccd011ccdcc9aa9cd010cccdc9aa9cd010ccccccdcccd010ccccdcccccd0011000101001
10111ccc9aa9ccdccd0ccdcccccccccd0ccccccccccccd0ccccccccccccd0ccdcc9aa9cccd0cdccc9aa9cccd0ccccccccccccd0ccccccccccccd011101110101
10111ccc9aa9cccdcd0cccc9999999942ccccc999999942cdccc99cccdcd0cccc9aaa9cccd0ccccc9aa9cccd09999999999994299999999ccdcd011111111101
10101cccc9aa9ccccd0cdc9aaaaaaaa95cccc9aaaaaaa95cccc9aa9ccccd0cccc9aa9ccccd0ccdc9aa9ccccd0aaaaaaaaaaaa95aaaaaaaa9cccd001010111101
10110cccd9aa9ccccd0ccc9aaaaaaaa95cdcc9aaaaaaa95cccc9aaa9cccd0ccc9aaa9cdccd0cccc9aa9ccdcd0aaaaaaaaaaaa95aaaaaaaa9cdcd011000101001
10111ccccc9aa9cccd0ccc9aaa9999942ccc9aaa9999942ccc9aaaa9cccd0cccc9aa9ccdcd0ccc9aa9cccccd09999999999994299999aaa9cccd011101110101
10111ccccc9aa9cccd0ccc9aaaa9cccd0ccc9aa9cccccd0cc9aa99aa9ccd0ccdc9aaa9cccd0ccc9aa9cccccd0ccccccccccccd0ccc9aaaa9cccd011111111101
101010cdccc9aa9cd010ccc9aaaa9cd010c9aa9ccdccd011c9aa99aa9cd010cccc9aaa9cd011c9aa9cdcccd011cccdccdcccd011c9aaaa9cccd0111010111101
1011011cccc9aaa400100ccc9aaaa400001aaa9cdccd01101aa9cc9aa400001cccc9aaa400111aaa9ccccd00101ccccdcdcd00111aaaa9cdcd00101101101001
10111111cccc9a950ccd01cdc9aa951ccd01a9ccccd01ccd01a9cc9a951ccd01cccc9a950ccd01a9ccccd01ccd01ccccccd00ccd01aa9cccd01ccd0111110101
101111111cccc451cccc451ccc9451cccc451ccccd01ccccd01cccc451ccccd01cccc451ccccd01ccccd01ccccd01ccccd01cccc4519cccd01ccccd011111101
1011111010ccd01cccc9a950ccd01cccc9a950ccd01a9ccccd01ccd01ccccccd01ccd01a9ccccd01ccd01ccccccd00ccd01cccc9a950ccd01a9ccccd00111101
10111111011010ccccc9aa400110cccc9aaa401000aa9cccccd01011cdccdcdcd01111aaa9ccccd01011cdcdcdccd01010cccc9aaa400010aaa9cdccd0101001
1011111111110cccdc9aa9cd011cdccc9aa9cd010c9aa9cdcccd011ccccccdcccd011c9aa9ccdccd011cccccdccccd010ccdcc9aa9cd011c9aa9ccdccd010101
101111111111cdccc9aa9cccd0cccdc9aa9cccd0ccc9aa9ccdccd0ccccccccccccd0ccc9aa9cccccd0ccccccccccccd0ccdcc9aa9cccd0ccc9aa9cccccd01101
101111111111ccccc9aa9cccd0ccdcc9aa9cccd0ccc9aa9cccdcd099999999999942ccc9aaa9ccccd099999999999942cccc9aaa9cccd0ccc9aaa99999421101
101111111111ccdc9aa9ccccd0cccc9aa9cdccd0cccc9aa9ccccd0aaaaaaaaaaaa95cdcc9aa9ccccd0aaaaaaaaaaaa95cccc9aa9ccccd0cccc9aaaaaaa951001
101111111111cccc9aa9ccdcd0cdcc9aa9ccdcd0cccd9aa9ccccd0aaaaaaaaaaaa95ccdc9aaa9cccd0aaaaaaaaaaaa95ccc9aaa9cdccd0ccccc9aaaaaa950101
101111111111ccc9aa9cccccd0ccc9aa9ccdccd0ccccc9aa9cccd099999999999942cccc9aa9ccccd099999999999942cccc9aa9ccdcd0ccdccc999999421101
101010111110ccc9aa9cccccd0ccc9aa9cccccd0ccccc9aa9cccd0ccccccccccccd0ccc9aaa9cdccd0ccccccccccccd0ccdc9aaa9cccd0cccdccccccccd01101
1011011010110c9aa9cdcccd001c9aa9cccccd010cdccc9aa9cd001cccdccdcccd001c9aaa9cdccd001ccdccdccccd010cccc9aaa9cd001cccccdccccd001001
10111111011111aaa9ccccd00111aaa9ccdcd01111cccc9aaa400111ccccdcdcd01101aaa9ccccd00111cccdcdccd01111cccc9aaa400111ccccccccd0110101
1011111111ccd01a9ccccd01ccd01a9ccccd01bb301cccc9a951ccd01ccccccd01ccd01a9ccccd01ccd01ccccccd01ccd01cccc9a951ccd01ccccccd01111101
101010111ccccd01ccccd01ccccd01ccccd01bbbb301cccc451ccccd00ccccd01ccccd01ccccd01ccccd01ccccd01ccccd00cccc451ccccd01ccccd011111101
10110110ccccccd01ccd01ccccccd01ccd01bbbbbb301ccd01ccccccd01ccd00ccccccd01ccd01a9ccccd01ccd00ccccccd00ccd00ccccccd01ccd0010111101
1011111ccccccccd01111cccccdccd01111bbbbb3bb301111ccccdcccd01011cccccdccd01111aaa9cdccd01111ccccccccd01110cdcdcdccd01111101111101
101111ccccccdcccd011cccdcccdccd011bbbbbbbbbb3011ccccdcccccd011cccdcccdccd011c9aa9ccdccd011ccccdcccccd011cccccdccccd0111111111101
10111ccdcccccccccd0ccccccccccccd0bbb3bbbbbbbb30ccccccccccccd0ccccccccccccd0ccc9aa9cccccd0ccccccccccccd0ccccccccccccd011111111101
10111cccc99999999429999999cccccd0bbbbbccbbbbb30ccccc9999999429999999cccccd0ccc9aaa999994299999999ccdcd09999999999994211111111101
10111cdc9aaaaaaaa95aaaaaaa9ccccd0bb3bc6cdbb3b30cccc9aaaaaaa95aaaaaaa9ccccd0cccc9aaaaaaa95aaaaaaaa9cccd0aaaaaaaaaaaa9511111111101
10111ccc9aaaaaaaa95aaaaaaaa9cccd0bbbbcccd9bbb30cdcc9aaaaaaa95aaaaaaaa9cccd0ccccc9aaaaaa95aaaaaaaa9cdcd0aaaaaaaaaaaa9511111111101
10101ccc9aaa9999942999999aa9cccd0bbbbbdda9bbb30ccc9aaa9999942999999aa9cccd0ccdccc9999994299999aaa9cccd09999999999994201111111101
10110ccc9aaaa9cccd0cccccc9aa9ccd0bbbbb9aaa9bb30ccc9aa9cccccd0cccccc9aa9ccd0cccdccccccccd0ccc9aaaa9cccd0ccccccccccccd011010111101
101111ccc9aaaa9cd011ccdcc9aa9cd011bbbbb9aaa94011c9aa9ccdccd011ccdcc9aa9cd011cccccdccccd011c9aaaa9cccd011ccdccdccccd0111101111101
1011111ccc9aaaa401111ccdcc9aa401111b3bbb9aa921111aaa9cdccd01111ccdcc9aa401111ccccccccd01111aaaa9cdcd01111cccdcdccd01111111111101
10111110cdc9aa951ccd00cccc9a901ccd01bbbbb945199200a9ccccd01ccd01cccc9a901ccd00ccccccd01ccd01aa9cccd01ccd01ccccccd01ccd0111111101
101111110ccc9450ccc9451cccc401ccccd01bbbb9219999201ccccd00cccc451cccc401ccccd01ccccd01ccccd019cccd00ccccd01ccccd00ccccd011111101
1011111111ccd01ccc9aa951ccd01ccccccd01bb301999999201ccd00cccc9a951ccd01a9ccccd01ccd01a9ccccd01ccd01ccccccd01ccd00ccccccd01111101
10111111111111cdc9aaaa401111ccccdcccd0111192929299201111cccc9aaa401111aaa9ccccd01111aaa9ccccd01111ccdcdcccd01111ccccdcccd0111101
1011111111111ccc9aaaa9cd001ccccdcccccd01199999299992011cdccc9aa9cd011c9aa9ccdccd011c9aa9ccdccd011ccccccccccd011ccccdcccccd011101
101111111111ccc9aaaa9cccd0ccccccccccccd099999999999920cccdc9aa9cccd0ccc9aa9cccccd0ccc9aa9cccdcd0ccccccccccccd0ccccccccccccd01101
101111111111ccc9aaa99999d0ccccc99999994222227622222242ccdcc9aa9cccd0ccc9aaa9ccccd0ccc9aa9ccdccd0cdccc99cccdcd0ccccc9999999421101
101111111111cdc9aaaaaaaa95cccc9aaaaaaa95aaaa776aaaaa25cccc9aa9cdccd0cdcc9aa9ccccd0cdcc9aa9ccdcd0cccc9aa9ccccd0cccc9aaaaaaa951101
101010101010ccc9aaaaaaaa95cdcc9aaaaaaa95aaaa7776aaaa25cdcc9aa9ccdcd0ccdc9aaa9cccd0cccc9aa9ccccd0cccc9aaa9cccd0cdcc9aaaaaaa951101
101101100010ccdc99999999d0ccc9aaa999994222227777622242ccc9aa9ccdccd0cccc9aa9ccccd0ccdcc9aa9cccd0ccc9aaaa9cccd0ccc9aaa99999421101
101111110111ccccccccccccd0ccc9aa9cccccd099997766999920ccc9aa9cccccd0ccc9aaa9cdccd0cccdc9aa9cccd0cc9aa99aa9ccd0ccc9aa9cccccd01101
1011111111111ccccccdcccd011c9aa9ccdccd01199276769992011c9aa9cccccd011c9aaa9cdccd011cdccc9aa9cd011c9aa99aa9cd011c9aa9ccdccd011101
10101010101111ccccccccd01010aaa9cdccd0111199927769201010aaa9ccdcd01111aaa9ccccd01111cccc9aaa401111aa9cc9aa401010aaa9cdccd0111101
1011011000ccd01ccccccd0055500a9ccccd00ccd01999666200ccd00a9ccccd00ccd01a9ccccd01bb301cccc9a951ccd01a9cc9a951ccd00a9ccccd01111101
101111110ccccd01ccccd015011501ccccd00cccc4519999201ccccd01ccccd00ccccd01ccccd01bbbb301cccc451ccccd01cccc451ccccd01ccccd011111101
10111111a9ccccd01ccd01511111511ccd01cccc9a95199201a9ccccd01ccd01ccccccd01ccd01bbbbbb301ccd01ccccccd01ccd01ccccccd01ccd0111111101
1011111aaa9ccccd0110151111111511111cccc9aaa401101aa9cccccd01111cdccdcdcd00111b3bb3bbb300101cccccdccd01111cdccdcdcd01111010111101
101111c9aa9ccdccd01151101011115111cdccc9aa9cd011c9aa9cdcccd010ccccccdcccd010bbbbbbbbbb3001cccdcccdccd011ccccccdcccd0101101101001
10111ccc9aa9cccccd051111011111151cccdc9aa9cccd0ccc9aa9ccdccd0ccccccccccccd0bbbbbbbbbbbb30ccccccccccccd0ccccccccccccd011111110101
10111ccc9aaa9ccccd051111111111151ccdcc9aa9cccd0ccc9aa9cccdcd099999999999942bb3bb88bbbbb309999999cccccd09999999999994211111111101
10101cdcc9aa9ccccd051111111111151cccc9aa9cdccd0cccc9aa9ccccd0aaaaaaaaaaaa95bbbb8f82bbbb30aaaaaaa9ccccd0aaaaaaaaaaaa9501010111101
10110ccdc9aaa9cccd051011111111150cdcc9aa9ccdcd0cccd9aa9ccccd0aaaaaaaaaaaa95bbbb8882bb3b30aaaaaaaa9cccd0aaaaaaaaaaaa9501000101001
10111cccc9aa9ccccd050111111111151ccc9aa9ccdccd0ccccc9aa9cccd099999999999942bbbb922bbbbb30999999aa9cccd09999999999994211101110101
10111ccc9aaa9cdccd051111111111151ccc9aa9cccccd0ccccc9aa9cccd0ccccccccccccd0bbb9aa9bbbbb30cccccc9aa9ccd0ccccccccccccd011111111101
101111c9aaa9cdccd01050111111115111c9aa9cccccd010cdccc9aa9cd010cccdccdcccd011bb9aa9b3bb3011ccdcc9aa9cd010cccdccdcccd0111111111101
1011111aaa9ccccd0010051010111511111aaa9ccdcd00110cccc9aaa400001ccccdcdcd011119aa9bbbb301111ccdcc9aa401110ccccdcdcd00101111111101
10111111a9ccccd00ccd01510111511ccd01a9ccccd00ccd01cccc9a951ccd01ccccccd01ccd01aa9bbb301ccd01cccc9a901ccd01ccccccd01ccd0111111101
101111111ccccd01ccccd015111511cccc451ccccd01ccccd01cccc451ccccd01ccccd01cccc4019bbb301ccccd01cccc401ccc9451ccccd01ccc94511111101
1011111111ccd01ccccccd0055501cccc9a950ccd01ccccccd01ccd01a9ccccd00ccd01cccc9a900bb301a9ccccd00ccd01ccc9aa950ccd01ccc9aa951111101
10111111111101cccccdccd00110ccccc9aa401000cdcdcdccd01011aaa9cdccd01000ccdc9aaa400110aa9cccccd01000cdc9aaaa400010cdc9aaaa40111101
1011111111111cccdcccdccd011cccdc9aa9cd010cccccdccccd011c9aa9ccdccd010ccdcc9aa9cd011c9aa9cdcccd010ccc9aaaa9cd011ccc9aaaa9cd011101
101111111111ccccccccccccd0cdccc9aa9cccd0ccccccccccccd0ccc9aa9cccccd0ccccc9aaa9ccd0ccc9aa9ccdccd0ccc9aaaa9cccd0ccc9aaaa9cccd01101
1010101111109999999cccccd0ccccc9aa9cccd099999999999942ccc9aaa9999942999999aa9cccd0ccc9aa9cccdcd0ccc9aaa99999d0ccc9aaa99999d01101
101101101011aaaaaaa9ccccd0ccdc9aa9ccccd0aaaaaaaaaaaa95cccc9aaaaaaa95aaaaaaaa9cccd0cccc9aa9ccccd0cdc9aaaaaaaa95cdc9aaaaaaaa951001
101111110111aaaaaaaa9cccd0cccc9aa9ccdcd0aaaaaaaaaaaa95ccccc9aaaaaa95aaaaaaa9ccdcd0cccd9aa9ccccd0ccc9aaaaaaaa95ccc9aaaaaaaa950101
101111111111999999aa9cccd0ccc9aa9cccccd099999999999942ccdccc999999429999999cccccd0ccccc9aa9cccd0ccdc99999999d0ccdc99999999d01101
101111101010cccccc9aa9ccd0ccc9aa9cccccd0ccccccccccccd0cccdccccccccd0ccccccccccccd0ccccc9aa9cccd0ccccccccccccd0ccccccccccccd01101
1011111101100ccdcc9aa9cd001c9aa9cdcccd010ccdccdccccd011cccccdccccd011ccccccdcccd011cdccc9aa9cd011ccccccdcccd001ccccccdcccd011101
10111111111101ccdcc9aa400111aaa9ccccd01111cccdcdccd01111ccccccccd01111ccccdcccd01111cccc9aaa401111ccccccccd00111ccccccccd0111101
1011111111ccd01cccc9a901ccd01a9ccccd01ccd01ccccccd01ccd01ccccccd01ccd01ccccccd01ccd01cccc9a951ccd01ccccccd01ccd01ccccccd01111101
101111101ccccd00cccc401ccccd00ccccd01ccccd01ccccd01ccccd00ccccd01ccccd01ccccd01ccccd00cccc451ccccd01ccccd01ccccd01ccccd010111101
10111111a9ccccd00ccd00a9ccccd01ccd00ccccccd01ccd01ccccccd01ccd01ccccccd01ccd01ccccccd01ccd00a9ccccd01ccd01ccccccd01ccd0101101001
1011111aaa9ccccd01110aaa9cdccd01011ccccdcccd01111ccccccccd01011ccccdcccd01111ccccccccd01011aaa9ccdcd01111ccccdcccd01111111110101
101111c9aa9ccdccd011c9aa9ccdccd011ccccdcccccd011ccccdcccccd011ccccdcccccd011ccccccdcccd0119aaaa9ccccd011ccccdcccccd0111111111101
10111ccc9aa9cccdcd0ccc9aa9cccccd0ccccccccccccd0ccccccccccccd0ccccccccccccd0ccdcccccccccd0cc9aaa99ccccd0ccccccccccccd011111111101
10111ccc9aa9ccdccd0ccc9aaa9999942ccccc99999994299999999ccdcd0ccccc999999942cccc99999999429999aaa9ccccd0ccccc99999994211111111101
10111cdcc9aa9ccdcd0cccc9aaaaaaa95cccc9aaaaaaa95aaaaaaaa9cccd0cccc9aaaaaaa95cdc9aaaaaaaa95aaaaaaa9ccdcd0cccc9aaaaaaa9511111111101
10111cccc9aa9ccccd0ccccc9aaaaaa95cdcc9aaaaaaa95aaaaaaaa9cdcd0cdcc9aaaaaaa95ccc9aaaaaaaa95aaaaaaa9ccccd0cdcc9aaaaaaa9511111111101
10111ccdcc9aa9cccd0ccdccc99999942ccc9aaa999994299999aaa9cccd0ccc9aaa9999942ccc9aaa99999429999999cccdcd0ccc9aaa999994201111111101
10111cccdc9aa9cccd0cccdccccccccd0ccc9aa9cccccd0ccc9aaaa9cccd0ccc9aa9cccccd0ccc9aaaa9cccd0ccccccccccccd0ccc9aa9cccccd011010111101
101111cdccc9aa9cd011cccccdccccd011c9aa9ccdccd011c9aaaa9cccd001c9aa9ccdccd011ccc9aaaa9cd001ccccdcccccd011c9aa9ccdccd0111101111101
1011111cccc9aaa401111ccccccccd01111aaa9cdccd01111aaaa9cdcd01111aaa9cdccd01111ccc9aaaa401111ccccccccd01111aaa9cdccd01111111111101
10101011cccc9a951ccd00ccccccd01ccd00a9ccccd01ccd00aa9cccd01ccd00a9ccccd01ccd01cdc9aa951ccd01ccccccd01ccd01a9ccccd01ccd0010111101
101101101cccc450ccccd01ccccd00ccccd00ccccd00ccccd019cccd00ccccd00ccccd00ccccd01ccc9451ccccd01ccccd01ccccd01ccccd01ccccd000101001
1011111101ccd01a9ccccd01ccd00ccccccd01ccd01ccccccd01ccd00ccccccd01ccd01ccccccd01ccd01a9ccccd01ccd01ccccccd01ccd01a9ccccd01110101
10111111111111aaa9cdccd01111cdccdcdcd01111cdccdcdcd01111cdcdcdccd01111cdcdcdccd01111aaa9ccdcd01111ccccccccd01111aaa9ccccd0111101
1011111010101c9aa9ccdccd011ccccccdcccd011ccccccdcccd001cccccdccccd001cccccdccccd0119aaaa9ccccd001ccccccdcccd011c9aa9ccdccd011101
101111110110ccc9aa9cccccd0ccccccccccccd0ccccccccccccd0ccccccccccccd0ccccccccccccd0cc9aaa99ccccd0ccdcccccccccd0ccc9aa9cccccd01001
101111111111ccc9aaa9999942999999999999429999999999994299999999999942999999999999429999aaa9ccccd0cccc9999999942ccc9aaa9ccccd00101
101111111111cccc9aaaaaaa95aaaaaaaaaaaa95aaaaaaaaaaaa95aaaaaaaaaaaa95aaaaaaaaaaaa95aaaaaaa9ccdcd0cdc9aaaaaaaa95cdcc9aa9ccccd01101
101010111111ccccc9aaaaaa95aaaaaaaaaaaa95aaaaaaaaaaaa95aaaaaaaaaaaa95aaaaaaaaaaaa95aaaaaaa9ccccd0ccc9aaaaaaaa95ccdc9aaa9cccd01101
101101101011ccdccc99999942999999999999429999999999994299999999999942999999999999429999999cccdcd0ccc9aaa9999942cccc9aa9ccccd01001
101111110111cccdccccccccd0ccccccccccccd0ccccccccccccd0ccccccccccccd0ccccccccccccd0ccccccccccccd0ccc9aaaa9cccd0ccc9aaa9cdccd00101
1011111111111cccccdccccd011cccdccdcccd011cccdccdcccd011ccdccdccccd011ccdccdccccd011ccccdcccccd011ccc9aaaa9cd011c9aaa9cdccd011101
10101010101010ccccccccd01011ccccdcdcd01010ccccdcdcd01011cccdcdccd01111cccdcdccd01010ccccccccd01111ccc9aaaa401111aaa9ccccd0111101
101101100010001ccccccd0101101ccccccd0010001ccccccd0101101ccccccd0011111ccccccd0000100ccccccd0010101cdc9aa95010111a9ccccd01101001
1011111101110111ccccd011111101ccccd001110111ccccd011111101ccccd001111111ccccd011011101ccccd001110111ccc94511011111ccccd011110101
10111111111111111ccd01111111111ccd01111111111ccd01111111111ccd01111111111ccd01111111111ccd01111111111ccd01111111111ccd0111111101
10101011111111101010101111101011111010111110101111111110101111101011111111101010101111101011111111101011111010111110101010111101
10110110101155555555555555555555101101105555011015555555555555555555501111115555501055555555555555555110101155555555511000101001
10111111011156665566565656655665555511115665111155665566556656665666555511115666511156665666566656665555011156655656511101110101
10111111111156565656565656565656556511115565111156555655565656565655556511115656511155655565566656555565111155655656511111111101
10101011111056655656565656565656555510111565111056665650565656655665155511115656501115651565565656651555111115655666501111111101
10110110101156565656565656565656556501105565511155565655565656565655556510115656511015655565565656555565101155655556501010111101
10111111011156565665556656565666555511115666511156655566566556565666555501115666511105655666565656665555011156665156511101111101
10111111111155555555155555555555511111115555511155551555555555555555511111115555511115555555555555555111111155555155511111111101
10111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111101
10000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001
11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111

__sfx__
0001000012040093000c3000000000000193000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000300001135013350153401732000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
01030000133400f3401d3201f33000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000001475014750000000000011750000001675000000000000000000000000000000011750007001475014750000000000011750000001675000000000000000000000000001675000000127500000000000
000800001a150221301e3402217022370000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000200000000000000163601c330000000000000000000000000000000143601b3400000000000000000000000000133601a34000000000000000000000000000000013360183400000000000000000035000350
000400001b0502005003000010002000000000180501c050000000000000000000001405018050000000000000000000000e05011050000000000000000000000b0500a050090500805007050060400504005030
000900002b32036310000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__music__
00 41420344

