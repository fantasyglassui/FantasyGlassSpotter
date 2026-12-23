local _,ns=...
-- Opt-in timing; no clock calls in normal rendering.
local active,stats=false,{}
local first,last
local function memory()
 if type(UpdateAddOnMemoryUsage)~="function" or type(GetAddOnMemoryUsage)~="function" then return end
 local ok,total=pcall(function()
  UpdateAddOnMemoryUsage()
  return GetAddOnMemoryUsage("FantasyGlassSpotter")+(GetAddOnMemoryUsage("FantasyGlassSpotter_Data") or 0)
 end)
 if ok and type(total)=="number" then return total end
end
function ns:ProfileCall(label,fn,...)
 if not active then return pcall(fn,...) end
 local start=debugprofilestop()
 local ok,err=pcall(fn,...)
 local ms=math.max(0,debugprofilestop()-start)
 local s=stats[label] or {n=0,total=0,max=0,errors=0}; stats[label]=s
 s.n=s.n+1; s.total=s.total+ms; s.max=math.max(s.max,ms); if not ok then s.errors=s.errors+1 end
 return ok,err
end
function ns:PerformanceLines()
 local out={'Performance capture: '..(active and 'running' or 'stopped')}
 for _,label in ipairs({'world map','minimap','farm tracker','loot window','dashboard','coach'}) do local s=stats[label]; if s then out[#out+1]=string.format('%s: %d calls, mean %.3f ms, peak %.3f ms, %d errors',label,s.n,s.total/s.n,s.max,s.errors) end end
 if first then
  out[#out+1]=string.format("Core + Data at start %.1f KiB",first)
  if last then out[#out+1]=string.format("At stop %.1f KiB (%+.1f KiB)",last,last-first) end
 end
 return out
end
function ns:PerformanceCommand(arg)
 if arg=='start' then if type(debugprofilestop)~='function' then return self:Print('Client timing API unavailable.') end; stats={};first=memory();last=nil;active=true
 elseif arg=='stop' then if active then last=memory() end;active=false end
 for _,line in ipairs(self:PerformanceLines()) do self:Print(line) end
end
