local _,ns=...
-- These counters belong to this login. No update frame or timers while idle.
local fmt=string.format
local labels={"world map","minimap","farm tracker","loot window","dashboard","coach"}
local stats={}
local running,first,last,started,duration,deadline,fault
local revision=0
local function finite(v)return type(v)=="number" and v>=0 and v<math.huge end
local function memory()
 if type(UpdateAddOnMemoryUsage)~="function" or type(GetAddOnMemoryUsage)~="function" then return end
 local ok,total=pcall(function()
  UpdateAddOnMemoryUsage()
  return GetAddOnMemoryUsage("FantasyGlassSpotter")+(GetAddOnMemoryUsage("FantasyGlassSpotter_Data") or 0)
 end)
 if ok and finite(total) then return total end
end
local function timer()
 if type(debugprofilestop)~="function" then return end
 local ok,v=pcall(debugprofilestop)
 if ok and finite(v) then return v end
end
function ns:StopPerformance()
 if not running then return end
 running=nil;deadline=nil
 duration=math.max(0,GetTime()-started)
 last=memory()
 revision=revision+1
end
function ns:StartPerformance(timed)
 if running then return false,"Capture already running." end
 if not timer() then return false,"Client timing API unavailable." end
 if timed and not (C_Timer and type(C_Timer.After)=="function") then return false,"Client timer unavailable." end
 local token={}
 if timed then
  -- An early stop followed by a new capture must survive the old callback.
  local ok=pcall(C_Timer.After,30,function()
   if running==token then ns:StopPerformance() end
  end)
  if not ok then return false,"Client timer unavailable." end
 end
 first,last,stats=memory(),nil,{}
 started,duration,fault=GetTime(),nil,nil
 running=token;deadline=timed and (started+30) or nil
 revision=revision+1
 return true
end
function ns:ProfileCall(label,fn,...)
 if not running then return pcall(fn,...) end
 local token,start=running,timer()
 local ok,err=pcall(fn,...)
 if token~=running then return ok,err end
 local finish=timer()
 if not start or not finish then
  fault="Timing API lost. Capture stopped."
  self:StopPerformance()
  return ok,err
 end
 local ms=math.max(0,finish-start)
 local s=stats[label] or {n=0,total=0,max=0,errors=0}
 stats[label]=s;s.n=s.n+1;s.total=s.total+ms;s.max=math.max(s.max,ms)
 if not ok then s.errors=s.errors+1 end
 revision=revision+1
 return ok,err
end
function ns:PerformanceState()
 return running~=nil,revision,stats,first,last,started,duration,deadline,fault
end
function ns:PerformanceLines()
 local out={'Performance capture: '..(running and 'running' or 'stopped')}
 if fault then out[#out+1]=fault end
 for _,label in ipairs(labels) do
  local s=stats[label]
  if s then out[#out+1]=fmt('%s: %d calls, mean %.3f ms, peak %.3f ms, %d errors',label,s.n,s.total/s.n,s.max,s.errors) end
 end
 if first then
  out[#out+1]=fmt("Core + Data at start %.1f KiB",first)
  if last then out[#out+1]=fmt("At stop %.1f KiB (%+.1f KiB)",last,last-first) end
 end
 return out
end
function ns:PerformanceCommand(arg)
 if arg=="start" then
  local ok,msg=self:StartPerformance()
  if not ok then return self:Print(msg) end
 elseif arg=="stop" then self:StopPerformance() end
 for _,line in ipairs(self:PerformanceLines()) do self:Print(line) end
end

-- This page reads the same opt-in counters as /fgs farmperf. Stop the
-- capture before printing the report so chat rendering isn't sampled.
function ns:PerformanceView(f,ui,w)
 local box,btn,text,txt,block=w.box,w.btn,w.text,w.txt,w.block
 local pane=box(f,22,123,507,357,"panel")
 local side=box(f,541,123,277,357,"panel")
 text(pane,17,16,280,16,"strong","Farming workload")
 text(pane,282,20,209,11,"dim","Milliseconds per call","RIGHT")
 local headers={"Activity","Calls","Average","Peak","Errors"}
 local widths={146,65,92,88,72}
 local fields={}
 local x=18
 for j,title in ipairs(headers) do
  text(pane,x,54,widths[j],11,"label",title,j==1 and "LEFT" or "RIGHT")
  x=x+2+widths[j]
 end
 for i,key in ipairs(labels) do
  local row=box(pane,12,77+(i-1)*35,483,33,i%2==1 and "inset" or nil)
  local cells={}
  fields[i]=cells
  local left=6
  for j,width in ipairs(widths) do
   cells[j]=text(row,left,9,width,12,j==1 and "text" or j==4 and "num-money" or "num",
    j==1 and key:gsub("^%l",string.upper) or "-",j==1 and "LEFT" or "RIGHT")
   left=left+width+2
  end
 end
 local detail=block(pane,18,302,470,45,12,"dim")
 local state=text(side,16,17,241,11,"accent")
 local clock=text(side,16,43,238,22,"strong")
 local track=w.stripe(side,16,80,245,4,"border",.23)
 local fill=w.stripe(side,16,80,245,4,"accent",1)
 local note=block(side,16,99,246,64,13,"dim")
 local stamp,notice,update
 local action=btn(side,16,171,245,34,"Capture 30 sec",function()
  local active=ns:PerformanceState()
  if active then ns:StopPerformance();notice=nil
  else local ok,msg=ns:StartPerformance(true);notice=not ok and msg or nil end
  update(true)
 end,"primary")
 local report=btn(side,16,212,245,30,"Print results",function()ns:PerformanceCommand("")end)
 text(side,17,264,244,11,"label","Core and Data memory")
 local mem=text(side,17,286,242,13,"num")
 local change=text(side,17,310,242,12,"dim")
 update=function(force)
  local active,serial,data,before,after,start,elapsed,finish,failure=ns:PerformanceState()
  if not force and stamp==serial and not active then return end
  if stamp~=serial and active then notice=nil end
  stamp=serial
  local sec=active and math.max(0,GetTime()-start) or elapsed or 0
  local remaining=finish and math.max(0,math.ceil(finish-GetTime()))
  txt(state,active and "CAPTURING" or start and "CAPTURE STOPPED" or "LOCAL DIAGNOSTICS")
  txt(clock,remaining and remaining.." sec left" or start and ns.RunTime(sec).." measured" or "Ready to test")
  local fraction=active and finish and math.min(1,sec/30) or not active and start and 1 or 0
  track:SetShown(start~=nil)
  fill:SetShown(fraction>0)
  if fraction>0 then fill:SetWidth(math.max(1,245*fraction)) end
  txt(note,notice or failure or (active and (finish and "Keep farming. The timer stops automatically, even with this window closed." or
   "Manual capture is active. Stop it here or use /fgs farmperf stop.") or
   "Sample normal play for 30 seconds. Results stay local until the next capture or reload."))
  local name=active and "Stop capture" or "Capture 30 sec"
  if action:GetText()~=name then action:SetText(name) end
  report:SetEnabled(not active and start~=nil)
  txt(mem,before and fmt("%.1f KiB at start",before) or start and "Unavailable" or "No sample yet")
  txt(change,after and before and fmt("%.1f KiB at stop (%+.1f)",after,after-before) or active and "Measured again at stop" or "")
  local most,errors
  errors=0
  for i,k in ipairs(labels) do
   local s=data[k]
   local row=fields[i]
   txt(row[2],s and tostring(s.n) or "-");txt(row[3],s and fmt("%.3f",s.total/s.n) or "-")
   txt(row[4],s and fmt("%.3f",s.max) or "-");txt(row[5],s and tostring(s.errors) or "-")
   if s then
    if not most or s.total>data[most].total then most=k end
    errors=errors+s.errors
   end
  end
  txt(detail,errors>0 and fmt("%d caught errors. Use /fgs report for details.",errors) or
   most and fmt("Most measured time in %s (%.2f ms total). A dash means no calls were sampled.",most,data[most].total) or
   "Try a route, open the world map or collect loot during capture. Times cover these addon functions only.")
 end
 return {open=function()notice=nil;update(true)end,tick=function()update(false)end}
end
