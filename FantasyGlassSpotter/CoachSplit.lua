-- On-demand, per-session planning. One move, two farming legs, no auto-switch.
local _,ns=...
local fmt=string.format
local minLeg=120
local epsilon=1e-9

-- Let a mixed plan learn individual farms even when no single source
-- produces every material. Only expose members of the native zone loops.
function ns:CoachSpecialists(c,ids,rows)
 if #ids<2 then return end
 local seen={}
 for _,r in ipairs(rows) do
  local a=r.nodes or r.npcs
  if #a==1 then seen[r.map.."/"..a[1]]=true end
 end
 local skin=c.mode=="Skin"
 local db=skin and self.foreverSkinning or self.foreverLoot
 for i=1,#rows do
  local loop=rows[i]
  for _,name in ipairs(loop.nodes or loop.npcs) do
   local k=loop.map.."/"..name
   if not seen[k] then
    seen[k]=true
    if loop.nodes then
     local flat=self.foreverNodes[name][loop.map]
     rows[#rows+1]={map=loop.map,nodes={name},coverage=1,spots=#flat/2}
    else
     local r={map=loop.map,npc=name,npcs={name},skin=skin,details={},targets=#ids,
       units=0,coverage=0,samples=math.huge,spots=#self.foreverSpawns[name][loop.map]/2}
     for _,id in ipairs(ids) do
      local t=db[id] and db[id][name]
      local yield=t and t[2]>0 and 100*t[3]/t[2] or 0
      r.details[#r.details+1]={item=id,units=yield}
      if yield>0 then
       r.samples=math.min(r.samples,t[2]);r.units=r.units+yield;r.coverage=r.coverage+1
      end
     end
     if r.coverage>0 then self:PersonalizeFarmPlan(r);rows[#rows+1]=r end
    end
   end
  end
 end
end

local function rank(a,b)
 if a.lowest~=b.lowest then return a.lowest>b.lowest end
 if a.score~=b.score then return a.score>b.score end
 if a.finish~=b.finish then return a.finish<b.finish end
 if a.travel~=b.travel then return a.travel<b.travel end
 if a.first~=b.first then return a.first>b.first end
 return a.key<b.key
end

-- Whole-minute departure choices. At most 180 minutes, five materials
-- and 128 timed records. Allocate only the winning forecast per farm.
local function solve(r,goals,left,base,stay)
 local available=left-r.travel
 local best,avg,depart,net,finish=-1,-1,nil,nil,math.huge
 local paid=r.cost>0
 if paid and not stay.value then return end
 for first=minLeg,available-minLeg,60 do
  local second=available-first
  local lowest,total,value,used=1,0,0,0
  for _,g in ipairs(goals) do
   local rate=r.paces[g.id] or 0
   local remaining=g.need*3600-g.rate*first
   local units=math.min(g.need,(g.rate*first+rate*second)/3600)
   if remaining>0 then used=math.max(used,rate>0 and remaining/rate or math.huge) end
   local share=units/g.need
   if share<lowest then lowest=share end
   if lowest+epsilon<base.lowest+.05 or lowest<best then break end
   total=total+share
   if value and units>0 then value=g.price and value+units*g.price or nil end
  end
  local score=100*total/#goals
  local done=lowest==1 and first+r.travel+math.min(math.max(minLeg,used),second) or left
  if lowest+epsilon>=base.lowest+.05 and score+5+epsilon>=math.max(base.score,stay.score)
    and (not paid or (value and value-r.cost>stay.value))
    and (lowest>best or (lowest==best and (score>avg or (score==avg and done<=finish)))) then
   finish=done
   best,avg,depart,net=lowest,score,first,value and (value-r.cost)/10000
  end
 end
 if not depart then return end
 local p={key=r.key,map=r.map,origin=r.origin,title=r.title,first=depart,second=math.max(0,finish-r.travel-depart),finish=finish,
   score=avg,lowest=best,cost=r.cost,travel=r.travel,tripType=r.tripType,gold=net,
   gain=(best-base.lowest)*100,items={},route=r}
 for _,g in ipairs(goals) do
  local first=math.min(g.need,g.rate*depart/3600)
  local second=best==1 and g.need-first or math.min(g.need-first,(r.paces[g.id] or 0)*p.second/3600)
  p.items[#p.items+1]={id=g.id,need=g.need,first=first,second=second,gap=math.max(0,g.need-first-second)}
 end
 return p
end

function ns:RankCoachSplits(c,s,a,rows,stats)
 local stay=stats.stay
 local base=stay
 local goals,options,plans={},{},{}
 local timed,known,room=0,0,0
 for _,q in ipairs(c.items) do
  local need=q.qty-self.CoachHave(s,q.id)
  if need>0 then
   goals[#goals+1]={id=q.id,need=need,rate=a.paces[q.id] or 0,price=stats.coachPrices[q.id]}
  end
 end
 if #goals<2 or not stay then return plans,"Keep at least two targets open." end
 if stay.lowest>=1 then return plans,"Staying here already covers the list." end
 for _,r in ipairs(rows) do
  if not r.active and r.qualified and r.paces then
   timed=timed+1
   if r.travel and r.forecast then
    known=known+1
    local f=r.forecast
    if stats.left-r.travel>=minLeg and
      (r.cost==0 or (stay.value and f.value and f.value-r.cost>stay.value)) and
      (f.lowest>base.lowest or (f.lowest==base.lowest and f.score>base.score)) then base=f end
    if stats.left-r.travel>=2*minLeg then
     room=room+1
     options[#options+1]=r
    end
   end
  end
 end
 if timed==0 then return plans,"Record 10 min at another farm with these targets." end
 if known==0 then return plans,"Travel unknown. Set Trip in Compare." end
 if room==0 then return plans,"Need 2 min at each farm after travel." end
 if base.lowest+.05>1+epsilon then return plans,"A single farm already covers over 95% of every target." end
 for _,r in ipairs(options) do
  local p=solve(r,goals,stats.left,base,stay)
  if p then
   p.label=fmt("Stay %d min, then %s",p.first/60,p.title)
   p.sub=fmt("%s   /   %.1f min travel   /   %.1f min farming",self.GetMapName(p.map),p.travel/60,p.second/60)
   p.metric=fmt("+%.1f pts",p.gain)
   plans[#plans+1]=p
  end
 end
 table.sort(plans,rank)
 if #plans==0 then return plans,"No split clears the coverage, time and cost checks." end
 return plans,"Gain in the least-covered item vs the best single farm."
end

function ns:CoachSplits()
 local c=self:FarmProfile().coach
 local s=self.farmSession
 if not c.key or #c.items<2 then return {},"Set a plan for two to five materials." end
 if not s then return {},"Start a session on a matching route." end
 if not self.db.settings.record or not self.db.settings.bundled then return {},"Enable recording and bundled data." end
 if (s.coachMute or 0)>GetTime() then return {},"Stay is active. Advice is muted." end
 local a=self:CoachLive(c,s)
 if not a then return {},"Follow a matching route in this zone." end
 local _,_,ids,left=self:CoachProgress()
 if #ids<2 then return {},"Fewer than two unfinished targets." end
 if left<2*minLeg then return {},"Less than four minutes remain." end
 if #a.windows<5 or not a.paces then return {},fmt("Learning this farm. %d/5 complete minutes.",#a.windows) end
 local rows,stats,msg=self:CoachCompare()
 if not stats.current or stats.current~=a.key or not stats.stay then return {},msg end
 return self:RankCoachSplits(c,s,a,rows,stats)
end

function ns:CoachRemind(selection)
 local plans,msg=self:CoachSplits()
 local p=plans[1]
 if not p then return false,msg end
 if selection then
  p=nil
  for _,v in ipairs(plans) do
   if v.key==selection.key and v.origin==selection.origin and v.first==selection.first and
    v.cost==selection.cost and v.travel==selection.travel and not v.route.active then p=v;break end
  end
  if not p then return false,"Estimate changed. Review Split again." end
 end
 local a=self.farmSession.coach
 a.split={due=GetTime()+p.first,title=p.title,map=p.map,open=#p.items}
 return true,fmt("Reminder in %d min. No automatic route change.",p.first/60)
end
function ns:CancelCoachSplit()
 local a=self.farmSession and self.farmSession.coach
 if a and a.split then a.split=nil;return "Split reminder cleared." end
 return "No split reminder set."
end
-- A reminder belongs only to this uninterrupted sampling window. Recheck
-- progress before prompting. Never take a stale forecast as a switch order.
function ns:CoachSplitTick(c,s,a,t)
 local reminder=a.split
 if not reminder then return end
 if t<(s.coachMute or 0) or self.CoachElapsed(s)>=c.minutes*60 then a.split=nil;return end
 local open=0
 for _,g in ipairs(c.items) do if self.CoachHave(s,g.id)<g.qty then open=open+1 end end
 if open==0 then a.split=nil;return end
 if t>=reminder.due or open<reminder.open then
  a.split=nil
  a.nextCheck=t+300
  self:Print("Coach   "..(open==1 and "One target left." or open<reminder.open and "A target is complete." or "Split reminder for "..reminder.title.." in "..self.GetMapName(reminder.map)..".").." Recheck /fgs coach before moving.")
 end
end
function ns:PrintCoachSplit()
 local plans,msg=self:CoachSplits()
 local p=plans[1]
 if not p then return self:Print(msg) end
 self:Print(p.label.."   /   "..p.sub.."   /   "..p.metric)
 self:Print(fmt("Least covered %.1f%%   /   List %.1f%%   /   Trip %.2fg",100*p.lowest,p.score,p.cost/10000))
 for _,g in ipairs(p.items) do
  self:Print(fmt("%s   ~%.1f here + %.1f there   /   %d needed",self:ItemName(g.id) or g.id,g.first,g.second,g.need))
 end
 self:Print("Use /fgs coach remind to set one reminder for the best current split.")
end
