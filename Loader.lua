--[[CoolHub]]
local N,C,U,O,E,W=Instance.new,Color3.fromRGB,UDim2.new,UDim2.fromOffset,Enum,Color3.new(1,1,1)
local CF={repo="ilianazarov2011-ui/CoolHub",branch="main",firebase="https://very-cool-946a-default-rtdb.firebaseio.com",toggleKey=E.KeyCode.RightShift,collapseOnLaunch=true,syncInterval=60}
local Pl,CG,UI,HS,TW,RN,TP,LT=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("UserInputService"),game:GetService("HttpService"),game:GetService("TweenService"),game:GetService("RunService"),game:GetService("TeleportService"),game:GetService("Lighting")
local LP=Pl.LocalPlayer
local RQ=(syn and syn.request)or http_request or request or(http and http.request)
local MR={"https://raw.githubusercontent.com/%s/%s/%s","https://cdn.jsdelivr.net/gh/%s@%s/%s","https://fastly.jsdelivr.net/gh/%s@%s/%s","https://gcore.jsdelivr.net/gh/%s@%s/%s","https://testingcf.jsdelivr.net/gh/%s@%s/%s"}
local function hg(u)
 local a,b=pcall(function()return game:HttpGet(u,true)end)
 if a and type(b)=="string"then return b end
 if RQ then local c,r=pcall(function()return RQ({Url=u,Method="GET",Headers={["Cache-Control"]="no-cache"}})end) if c and r then return r.Body or r.body end end
end
local function lk(s)
 if type(s)~="string"or#s<40 then return false end
 local h=string.lower(string.sub(s,1,300))
 if string.find(h,"<!doctype",1,true)or string.find(h,"<html",1,true)then return false end
 if string.find(h,"404: not found",1,true)then return false end
 return true
end
local function nv(n)
 local o,s={n},{[n]=true}
 local b,e=string.match(n,"^(.+)%.(%a+)$") if not b then return o end
 for _,c in ipairs({string.lower(b),string.upper(b),string.lower(string.sub(b,1,1))..string.sub(b,2)})do
  for _,x in ipairs({e,string.upper(e),string.lower(e)})do
   local f=c.."."..x
   if not s[f]then s[f]=true;table.insert(o,f)end
  end
 end
 return o
end
local function gf(n)
 local le="файл не найден: "..n
 for _,v in ipairs(nv(n))do for _,t in ipairs(MR)do
  local b=hg(string.format(t,CF.repo,CF.branch,v).."?t="..tostring(os.time()))
  if lk(b)then return b end
  le="не удалось получить "..v
 end end
 error(le)
end
local cp=loadstring or load
local function hj(u,m,p)
 local b=p and HS:JSONEncode(p)or nil
 if RQ then local a,r=pcall(function()return RQ({Url=u,Method=m or"GET",Body=b,Headers={["Content-Type"]="application/json"}})end) if a and r and r.Body then return true,r.Body end end
 if m=="GET"or not m then local a,r=pcall(function()return game:HttpGet(u)end) return a,r end
 return false
end
local function sp(s)local o={}for p in(s.."|"):gmatch("([^|]*)|")do o[#o+1]=p end return o end
local function cl(s)local t=sp(s)return C(tonumber(t[1]),tonumber(t[2]),tonumber(t[3]))end
local GP=(type(gethui)=="function"and gethui())or CG
if not pcall(function()return GP.Name end)then GP=LP:WaitForChild("PlayerGui")end
local od=GP:FindFirstChild("CoolHub_Loader") if od then od:Destroy()end
local CN={}
local function bd(s,f)local c=s:Connect(f)table.insert(CN,c)return c end
local SG=N("ScreenGui") SG.Name,SG.ResetOnSpawn,SG.IgnoreGuiInset,SG.DisplayOrder="CoolHub_Loader",false,true,10000
SG.ZIndexBehavior=E.ZIndexBehavior.Sibling SG.Parent=GP
bd(SG.Destroying,function()for _,c in ipairs(CN)do pcall(function()c:Disconnect()end)end end)
local PSt,PGr,PFl,PGl,CP={},{},{},{},{}
local function mk(k,p,pr,r,s,t,ki)
 local o=N(k)
 for a,b in pairs(p or{})do o[a]=b end
 if r then N("UICorner",o).CornerRadius=UDim.new(0,r)end
 if s then local st=N("UIStroke",o) st.Color,st.Thickness,st.ApplyStrokeMode=s,t or 1,E.ApplyStrokeMode.Border st.LineJoinMode=E.LineJoinMode.Round end
 if pr then o.Parent=pr end
 if ki=="stroke"then table.insert(PSt,o)elseif ki=="fill"then table.insert(PFl,o)elseif ki=="grad"then table.insert(PGr,o)end
 return o
end
local function L(p,q)return mk("TextLabel",q,p)end
local function B(p,q,r,s,t)return mk("TextButton",q,p,r,s,t)end
local function F(p,q,r,s,t)return mk("Frame",q,p,r,s,t)end
local function tw(o,t,p,s,d)local a=TW:Create(o,TweenInfo.new(t,s or E.EasingStyle.Quint,d or E.EasingDirection.Out),p)a:Play()return a end
local function ne(pr,sz,po,r,c,z)
 local g=F(pr,{Size=sz+U(0,8,0,8),Position=po-O(4,4),BackgroundColor3=c,BackgroundTransparency=0.84,BorderSizePixel=0,ZIndex=z-1},r+4)
 table.insert(PGl,g)
 return B(pr,{Size=sz,Position=po,BackgroundColor3=C(18,19,22),AutoButtonColor=false,Text="",ZIndex=z},r,c,1.4,"stroke"),g
end
local PB=setmetatable({},{__mode="k"}) local PBs=setmetatable({},{__mode="k"}) local SB=setmetatable({},{__mode="k"})
local function pr(o,a)
 a=a or 0.965 local b=PB[o] if not b then b=o.Size PB[o]=b end
 if PBs[o]then return end PBs[o]=true
 tw(o,0.07,{Size=U(b.X.Scale*a,b.X.Offset*a,b.Y.Scale*a,b.Y.Offset*a)},E.EasingStyle.Quad)
 task.delay(0.09,function()tw(o,0.22,{Size=b},E.EasingStyle.Back,E.EasingDirection.Out)task.delay(0.24,function()PBs[o]=nil end)end)
end
local function rp(b,c)
 local cr=b:FindFirstChildOfClass("UICorner")
 local r=cr and math.clamp(cr.CornerRadius.Offset,6,20)or 8
 local f=F(b,{Size=O(8,8),Position=U(0.5,-4,0.5,-4),BackgroundColor3=c or W,BackgroundTransparency=0.72,BorderSizePixel=0,ZIndex=b.ZIndex+1},99)
 tw(f,0.42,{Size=O(r*6,r*6),Position=U(0.5,-r*3,0.5,-r*3),BackgroundTransparency=1},E.EasingStyle.Quad,E.EasingDirection.Out)
 task.delay(0.45,function()if f.Parent then f:Destroy()end end)
end
local function fs(o,c)
 local st=o:FindFirstChildOfClass("UIStroke") if not st then return end
 if not SB[st]then SB[st]={c=st.Color,t=st.Thickness}end
 local b=SB[st] st.Color=c or W st.Thickness=b.t+1.2
 tw(st,0.4,{Color=b.c,Thickness=b.t},E.EasingStyle.Quad,E.EasingDirection.Out)
end
local function sh(o)
 local b=o.Position
 for i=1,4 do local d=(i%2==0)and 7 or-7 task.delay((i-1)*0.055,function()tw(o,0.055,{Position=b+O(d,0)},E.EasingStyle.Sine)end)end
 task.delay(0.24,function()tw(o,0.14,{Position=b},E.EasingStyle.Back,E.EasingDirection.Out)end)
end
local function ir(f,p)local a,s=f.AbsolutePosition,f.AbsoluteSize return p.X>=a.X and p.Y>=a.Y and p.X<=a.X+s.X and p.Y<=a.Y+s.Y end
local St={theme="auto"}
local TH={}
for ln in([=[
standard|Стандарт|COOLHUB // CLASSIC|228,230,236|14,15,17|74,76,82|0.95|54,56,62|28,29,33|226,228,234|30,31,35|15,16,18|12,13,14|9,10,11
winter|Зима|COOLHUB // WINTER|112,216,245|10,16,20|232,50,58|0.84|70,140,170|18,32,40|140,225,250|26,42,52|13,19,24|12,16,20|9,12,15
halloween|Хэллоуин|COOLHUB // HALLOWEEN|255,152,52|20,12,6|160,70,235|0.84|150,95,40|38,24,12|255,180,100|44,29,15|18,13,10|18,12,9|13,9,7
valentine|Валентин|COOLHUB // VALENTINE|255,118,164|24,8,14|190,30,85|0.84|160,70,105|40,18,28|255,150,190|46,22,33|19,11,15|20,10,14|14,8,10
]=]):gmatch("[^\n]+")do
 local f=sp(ln)
 TH[f[1]]={label=f[2],header=f[3],accent=cl(f[4]),accentText=cl(f[5]),border=cl(f[6]),glowT=tonumber(f[7]),cardStroke=cl(f[8]),btnBg=cl(f[9]),btnText=cl(f[10]),cardA=cl(f[11]),cardB=cl(f[12]),panel=cl(f[13]),side=cl(f[14])}
end
local function st()
 local d=tonumber(os.date("%m%d"))or 0
 if d>=1201 or d<=114 then return "winter"end
 if d>=1001 and d<=1105 then return "halloween"end
 if d>=207 and d<=218 then return "valentine"end
 return "standard"
end
local function at()return TH[St.theme=="auto"and st()or St.theme]or TH.standard end
local SV="CoolHub/stats.json"
local function df()return{minutesTotal=0,runsTotal=0,runsSfoth=0,runsAftermath=0,runsResidence=0,genRepairs=0,repairs=0,maxHubPeers=0,utilClicks=0,sessions=0,maxAirStreak=0,teleports=0,resets=0,framesUsed=0,copied=0,themesUsed=0,dualScript=false,usedGojo=false,usedBigJoin=false,unlocked={},equipped="default",theme="auto"}end
local function sv()if not writefile then return end pcall(function()writefile(SV,HS:JSONEncode(St))end)end
local ld=df()
if isfile and isfile(SV)then
 local a,r=pcall(function()return readfile(SV)end)
 if a and r then local b,d=pcall(function()return HS:JSONDecode(r)end) if b and type(d)=="table"then for k,v in pairs(d)do if ld[k]~=nil then ld[k]=v end end end end
end
if type(ld.unlocked)~="table"then ld.unlocked={}end
for k,v in pairs(ld)do St[k]=v end
local AL={}
for ln in([=[
t5m|⏱️ Пять минут|Провести в хабе 5 минут|minutesTotal|5
t15m|🌱 Росток|Провести в хабе 15 минут|minutesTotal|15
t1h|⚡ Постоялец|Провести в хабе 1 час|minutesTotal|60
t3h|🔥 Разогрев|Провести в хабе 3 часа|minutesTotal|180
t6h|🕯️ Завсегдатай|Провести в хабе 6 часов|minutesTotal|360
t12h|🔥 Ветеран|Провести в хабе 12 часов|minutesTotal|720
t24h|🌙 Сутки|Провести в хабе 24 часа|minutesTotal|1440
t48h|🌑 Двое суток|Провести в хабе 48 часов|minutesTotal|2880
t72h|🌒 Трое суток|Провести в хабе 72 часа|minutesTotal|4320
t100h|🏛️ Легенда хаба|Провести в хабе 100 часов|minutesTotal|6000
r1|🚀 Первый запуск|Запустить любой скрипт|runsTotal|1
r3|🎯 Три запуска|Запустить скрипты 3 раза|runsTotal|3
r5|🎮 Пять запусков|Запустить скрипты 5 раз|runsTotal|5
r10|🕹️ Десять запусков|Запустить скрипты 10 раз|runsTotal|10
r25|📀 Двадцать пять|Запустить скрипты 25 раз|runsTotal|25
r50|💿 Пятьдесят|Запустить скрипты 50 раз|runsTotal|50
r100|🗄️ Сто запусков|Запустить скрипты 100 раз|runsTotal|100
r250|🏆 Двести пятьдесят|Запустить скрипты 250 раз|runsTotal|250
r500|🧿 Пятьсот|Запустить скрипты 500 раз|runsTotal|500
s1|⚔️ Первый меч|Запустить Dark SFOTH|runsSfoth|1
s3|🗡️ Три клинка|Запустить Dark SFOTH 3 раза|runsSfoth|3
s5|🛡️ Пять клинков|Запустить Dark SFOTH 5 раз|runsSfoth|5
s10|🌪️ Вихрь стали|Запустить Dark SFOTH 10 раз|runsSfoth|10
s25|🏵️ Мастер клинка|Запустить Dark SFOTH 25 раз|runsSfoth|25
s50|🏵️ Полсотни клинков|Запустить Dark SFOTH 50 раз|runsSfoth|50
af1|☣️ Вход в зону|Запустить AFTERMATH|runsAftermath|1
af10|🛡️ Выживший|Запустить AFTERMATH 10 раз|runsAftermath|10
af25|☢️ Сталкер пустоши|Запустить AFTERMATH 25 раз|runsAftermath|25
af50|🎖️ Ветеран зоны|Запустить AFTERMATH 50 раз|runsAftermath|50
af100|☠️ Хозяин зоны|Запустить AFTERMATH 100 раз|runsAftermath|100
res1|🏚️ Первый рейд|Запустить Residence Massacre|runsResidence|1
res3|🔦 Три рейда|Запустить Residence 3 раза|runsResidence|3
res5|🩸 Пять рейдов|Запустить Residence 5 раз|runsResidence|5
res10|🧱 Десять рейдов|Запустить Residence 10 раз|runsResidence|10
res25|🏚️ Хозяин особняка|Запустить Residence 25 раз|runsResidence|25
res50|🕯️ Полсотни рейдов|Запустить Residence 50 раз|runsResidence|50
gen1|💡 Искра|Починить генератор|genRepairs|1
gen5|🔌 Проводник|Починить 5 генераторов|genRepairs|5
gen10|⚡ Электрик|Починить 10 генераторов|genRepairs|10
gen25|🔧 Мастер-электрик|Починить 25 генераторов|genRepairs|25
gen50|🛠️ Инженер|Починить 50 генераторов|genRepairs|50
gen100|🏭 Главный энергетик|Починить 100 генераторов|genRepairs|100
gen250|🌐 Повелитель тока|Починить 250 генераторов|genRepairs|250
gen500|🔋 Живое электричество|Починить 500 генераторов|genRepairs|500
rep1|🩹 Первый ремонт|Починить что-либо 1 раз|repairs|1
rep50|🧰 Ремонтник|Починить что-либо 50 раз|repairs|50
peer1|🤝 Не один|Быть на сервере с пользователем CoolHub|maxHubPeers|1
peer5|👥 Компания|Быть на сервере с 5 пользователями CoolHub|maxHubPeers|5
peer10|🎉 Толпа|Быть на сервере с 10 пользователями CoolHub|maxHubPeers|10
ach5|⭐ Пять ачивок|Открыть 5 достижений|achCount|5
ach10|🌟 Десять ачивок|Открыть 10 достижений|achCount|10
ach20|✨ Двадцать ачивок|Открыть 20 достижений|achCount|20
ach30|💫 Тридцать ачивок|Открыть 30 достижений|achCount|30
ach40|🔰 Сорок ачивок|Открыть 40 достижений|achCount|40
ach50|🎖️ Пятьдесят ачивок|Открыть 50 достижений|achCount|50
ach60|🏅 Шестьдесят ачивок|Открыть 60 достижений|achCount|60
ach70|🥇 Семьдесят ачивок|Открыть 70 достижений|achCount|70
ach80|👑 Восемьдесят ачивок|Открыть 80 достижений|achCount|80
ach85|💎 Почти всё|Открыть 85 достижений|achCount|85
u1|🖱️ Первый клик|Нажать утилиту|utilClicks|1
u5|🖲️ Пять утилит|Нажать утилиты 5 раз|utilClicks|5
u10|⌨️ Десять утилит|Нажать утилиты 10 раз|utilClicks|10
u50|🧩 Пятьдесят утилит|Нажать утилиты 50 раз|utilClicks|50
u100|🛠️ Сто утилит|Нажать утилиты 100 раз|utilClicks|100
sess1|🚪 Первая сессия|Запустить хаб|sessions|1
sess2|🚪 Две сессии|Запустить хаб 2 раза|sessions|2
sess5|🚪 Пять сессий|Запустить хаб 5 раз|sessions|5
sess20|🚪 Двадцать сессий|Запустить хаб 20 раз|sessions|20
air5|🪂 Пять секунд|Пять секунд в воздухе|maxAirStreak|5
air8|🪁 Восемь секунд|Восемь секунд в воздухе|maxAirStreak|8
air15|🎈 Пятнадцать секунд|Пятнадцать секунд в воздухе|maxAirStreak|15
air30|🌬️ Тридцать секунд|Тридцать секунд в воздухе|maxAirStreak|30
tp1|🌀 Первый прыжок|Телепортироваться|teleports|1
tp10|🌀 Десять прыжков|Телепортироваться 10 раз|teleports|10
tp30|🌍 Тридцать прыжков|Телепортироваться 30 раз|teleports|30
rst1|♻️ Первый сброс|Сбросить персонажа|resets|1
rst3|♻️ Три сброса|Сбросить персонажа 3 раза|resets|3
fr1|🖼️ Первая рамка|Надеть любую рамку|framesUsed|1
fr3|🖼️ Три рамки|Сменить рамку 3 раза|framesUsed|3
fr10|🖼️ Десять рамок|Сменить рамку 10 раз|framesUsed|10
cp1|📋 Копировщик|Скопировать ссылку на игру|copied|1
th1|🎨 Первая тема|Сменить тему|themesUsed|1
th3|🎨 Три темы|Сменить тему 3 раза|themesUsed|3
gojo|👁️ Шесть Глаз|Активировать образ Годжо|usedGojo|1
bigjoin|👑 Наследие|Активировать образ BigJoinRU|usedBigJoin|1
dual1|🔀 Двойной запуск|Запустить SFOTH и AFTERMATH в одной сессии|dualScript|1
ludoman|🎰 Лудоман|Сменить рамку 20 раз|framesUsed|20
]=]):gmatch("[^\n]+")do local f=sp(ln) AL[#AL+1]={key=f[1],name=f[2],desc=f[3],stat=f[4],goal=tonumber(f[5])}end
local FL={}
for ln in([=[
default|Стандарт|240,240,240|130,130,130|2|
rookie|Росток|95,235,140|35,145,80|2.4|t15m
regular|Постоялец|80,210,255|30,115,220|2.6|t1h
veteran|Ветеран|255,155,45|215,50,35|2.8|t12h
master|Мастер|195,90,255|95,45,210|3.0|t48h
legend|Легенда|255,215,90|200,110,20|3.1|t100h
champion|Чемпион|120,255,200|20,160,120|3.2|r50
mythic|Мифик|255,90,140|120,20,90|3.2|r100
love|Валентин|255,140,190|210,40,110|3.0|ach50
void|Пустота|80,80,110|10,10,20|3.4|af25
prism|Призма|255,120,255|90,200,255|3.4|res10
infinity|Бесконечность|120,255,255|60,90,255|3.5|gen50
jackpot|Джекпот|255,225,80|255,140,20|3.5|ludoman
crown|Корона|255,240,120|200,140,20|3.6|ach70
top3|Топ-3 лидерборда|255,195,90|195,115,45|3.0|peer1
top1|Король лидерборда|255,235,85|255,155,20|3.4|peer5
chair|Абсолютный стул|255,230,75|255,120,25|3.4|r250
plat|Абсолютная платина|220,250,255|255,210,115|3.5|ach85
dev|Разработчик|120,255,150|20,120,60|3.0|
]=]):gmatch("[^\n]+")do local f=sp(ln) FL[#FL+1]={id=f[1],name=f[2],c1=cl(f[3]),c2=cl(f[4]),thick=tonumber(f[5]),achKey=(f[6]~=""and f[6]or nil)}end
local function fbi(i)for _,f in ipairs(FL)do if f.id==i then return f end end return FL[1]end
local function ifo(f)return not f.achKey or St.unlocked[f.achKey]==true end
local function an(k)for _,a in ipairs(AL)do if a.key==k then return a.name end end return k end
local function cu()local n=0 for _,a in ipairs(AL)do if St.unlocked[a.key]then n+=1 end end return n end
local function gri()
 local n=cu()
 if n>=85 then return "ПЛАТИНА",C(220,250,255)end
 if n>=70 then return "ЛЕГЕНДА",C(255,215,90)end
 if n>=50 then return "МАСТЕР",C(195,90,255)end
 if n>=30 then return "ВЕТЕРАН",C(255,155,45)end
 if n>=15 then return "БОЕЦ",C(80,210,255)end
 if n>=5 then return "НОВИЧОК",C(95,235,140)end
 return "ГОСТЬ",C(160,160,160)
end
local function gac(a)
 if a.stat=="achCount"then return cu()end
 if a.stat=="dualScript"then return St.dualScript and 1 or 0 end
 if a.stat=="usedGojo"then return St.usedGojo and 1 or 0 end
 if a.stat=="usedBigJoin"then return St.usedBigJoin and 1 or 0 end
 return tonumber(St[a.stat])or 0
end
local TT=F(SG,{Size=O(360,58),Position=U(0.5,0,1,84),AnchorPoint=Vector2.new(0.5,1),BackgroundColor3=C(12,12,13),Visible=false,ZIndex=400},10,C(255,215,70),1.6)
F(TT,{Size=U(0,3,1,-12),Position=O(8,6),BackgroundColor3=C(255,215,70),BorderSizePixel=0,ZIndex=401},2)
local thd=L(TT,{Size=U(1,-26,0,14),Position=O(18,8),BackgroundTransparency=1,Text="ДОСТИЖЕНИЕ",TextColor3=C(150,150,150),Font=E.Font.GothamBold,TextSize=9,TextXAlignment=E.TextXAlignment.Left,ZIndex=401})
local tbd=L(TT,{Size=U(1,-26,0,30),Position=O(18,22),BackgroundTransparency=1,TextColor3=C(255,215,70),Font=E.Font.GothamBlack,TextSize=12,TextXAlignment=E.TextXAlignment.Left,TextWrapped=true,TextYAlignment=E.TextYAlignment.Top,ZIndex=401})
local TQ,TB={},false
local function tt(t,k)
 TQ[#TQ+1]={t=t,k=k or"ДОСТИЖЕНИЕ"}
 if TB then return end TB=true
 task.spawn(function()
  while #TQ>0 and SG.Parent do
   local i=table.remove(TQ,1)
   thd.Text,tbd.Text=i.k,i.t TT.Visible=true
   tw(TT,0.3,{Position=U(0.5,0,1,-14)},E.EasingStyle.Back) task.wait(2.8)
   tw(TT,0.25,{Position=U(0.5,0,1,84)}) task.wait(0.3) TT.Visible=false
  end
  TB=false
 end)
end
local rA,rF,rP
local function ca()
 local ch=false
 for _,a in ipairs(AL)do
  if not St.unlocked[a.key]and gac(a)>=a.goal then
   St.unlocked[a.key]=true ch=true tt(a.name)
   for _,f in ipairs(FL)do if f.achKey==a.key then task.delay(0.4,function()tt("🔓 "..f.name,"РАМКА ОТКРЫТА")end)end end
  end
 end
 if ch then sv() if rA then rA()end if rF then rF()end if rP then rP()end end
end
_G.CoolHub_AddStat=function(k,v)if type(St[k])=="number"then St[k]+=(v or 1)elseif type(St[k])=="boolean"then St[k]=true end ca()end
getgenv().CoolHub_AddStat=_G.CoolHub_AddStat
_G.CoolHub_SetMax=function(k,v)if type(St[k])=="number"and(v or 0)>St[k]then St[k]=v ca()end end
getgenv().CoolHub_SetMax=_G.CoolHub_SetMax
local Wd,Hd,TPd,SD,GAP,CH=640,360,44,136,10,118
local CW=math.floor((Wd-SD-GAP*3)/2)
local MN=B(SG,{Size=O(46,46),Position=U(0,12,0.5,-23),Text="CH",Font=E.Font.GothamBlack,TextSize=15,BackgroundColor3=C(10,10,11),TextColor3=W,Visible=false,ZIndex=200,AutoButtonColor=false},10,C(232,50,58),1.6)
local mS=MN:FindFirstChildOfClass("UIStroke")
local MW=F(SG,{Size=O(Wd,Hd),BackgroundColor3=C(13,14,16),ZIndex=100,ClipsDescendants=true},14)
local mSc=N("UIScale",MW)
local BR=F(MW,{Size=U(1,0,1,0),BackgroundTransparency=1,ZIndex=102},14,C(232,50,58),1.6)
local bs=BR:FindFirstChildOfClass("UIStroke") bs.ApplyStrokeMode=E.ApplyStrokeMode.Border bs.LineJoinMode=E.LineJoinMode.Round
local bg=F(MW,{Size=U(1,12,1,12),Position=U(0,-6,0,-6),BackgroundColor3=C(232,50,58),BackgroundTransparency=0.9,BorderSizePixel=0,ZIndex=99},19)
local function vp()return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,450)end
local function cw()
 local v,s=vp(),mSc.Scale
 MW.Position=O(math.clamp(MW.AbsolutePosition.X,6,math.max(6,v.X-Wd*s-6)),math.clamp(MW.AbsolutePosition.Y,40,math.max(40,v.Y-Hd*s-10)))
end
local function cs()local v=vp() mSc.Scale=math.clamp(math.min((v.Y-24)/Hd,(v.X-16)/Wd,1),0.5,1)end
local function pw()local v,s=vp(),mSc.Scale MW.Position=O(math.max(8,(v.X-Wd*s)/2),math.max(40,(v.Y-Hd*s)/2))end
cs() pw() bd(workspace:GetPropertyChangedSignal("CurrentCamera"),function()cs()pw()end)
local function bk(x,y,ax,ay)
 for _,sz in ipairs({O(16,2),O(2,16)})do table.insert(PFl,F(MW,{Size=sz,Position=U(x,0,y,0),AnchorPoint=Vector2.new(ax,ay),BackgroundColor3=C(232,50,58),BorderSizePixel=0,ZIndex=103},1))end
end
bk(0,0,0,0)bk(1,0,1,0)bk(0,1,0,1)bk(1,1,1,1)
local SL=F(MW,{Size=U(1,0,1,0),BackgroundTransparency=1,ZIndex=103,ClipsDescendants=true},14)
for i=1,10 do
 local fl=F(SL,{Size=O(math.random(2,4),math.random(2,4)),BackgroundColor3=C(225,245,255),BackgroundTransparency=0.4,BorderSizePixel=0,ZIndex=103},3)
 task.spawn(function()
  while SG.Parent do
   if SL.Visible then
    local x,d=math.random(6,Wd-6),math.random(50,110)/10
    fl.Position=O(x,-8) fl.BackgroundTransparency=0.35
    tw(fl,d,{Position=O(x+math.random(-26,26),Hd+8),BackgroundTransparency=0.9},E.EasingStyle.Linear)
    task.wait(d+math.random(0,30)/10)
   else task.wait(0.8)end
  end
 end)
end
local GL=F(MW,{Size=U(1,-20,0,7),Position=U(0,10,0,TPd-3),BackgroundTransparency=1,ZIndex=109})
local GCol={W,C(112,216,245),C(232,50,58),C(150,240,255)}
local GD={}
for i=1,math.floor(Wd/16)do GD[i]=F(GL,{Size=O(5,5),Position=U(0,(i-1)*16+4,0,0),BackgroundColor3=GCol[(i-1)%#GCol+1],BorderSizePixel=0,ZIndex=109},3)end
task.spawn(function()
 local s=1
 while SG.Parent do
  if GL.Visible then for i,d in ipairs(GD)do d.BackgroundTransparency=(((i+s)%3)==0)and 0 or 0.72 end s+=1 end
  task.wait(0.35)
 end
end)
local HD=F(MW,{Size=U(1,0,0,TPd),BackgroundColor3=C(16,17,19),BorderSizePixel=0,ZIndex=105,ClipsDescendants=true},14)
local HT=L(HD,{Size=U(1,-140,1,0),Position=O(14,0),BackgroundTransparency=1,Text="COOLHUB",Font=E.Font.GothamBlack,TextSize=13,TextColor3=W,TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd,ZIndex=107})
local HG=N("UIGradient",HT) HG.Color,HG.Rotation=ColorSequence.new(W,C(150,155,165)),20
local sn=F(HD,{Size=U(0,70,1,0),Position=O(-100,0),BackgroundColor3=W,BackgroundTransparency=0.93,BorderSizePixel=0,ZIndex=108,Rotation=-16})
N("UIGradient",sn).Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0.35),NumberSequenceKeypoint.new(1,1)})
task.spawn(function()while SG.Parent do sn.Position=O(-100,0) tw(sn,1.1,{Position=O(Wd+40,0)},E.EasingStyle.Quad)task.wait(2.4)end end)
L(HD,{Size=O(34,14),Position=U(1,-110,0.5,-7),BackgroundTransparency=1,Text="v1.0",Font=E.Font.GothamBold,TextSize=8,TextColor3=C(120,124,132),TextXAlignment=E.TextXAlignment.Right,ZIndex=107})
local mB,mg=ne(HD,U(0,30,0,26),U(1,-72,0.5,-13),7,C(150,155,165),106)
mB.Text,mB.Font,mB.TextSize,mB.TextColor3="—",E.Font.GothamBold,13,C(225,228,235) mg.BackgroundTransparency=0.93
local cB,cg=ne(HD,U(0,30,0,26),U(1,-38,0.5,-13),7,C(232,80,90),106)
cB.Text,cB.Font,cB.TextSize,cB.TextColor3="X",E.Font.GothamBlack,12,C(255,120,130) cB.BackgroundColor3=C(30,16,18)
local SDp=F(MW,{Size=U(0,SD,1,-TPd),Position=U(0,0,0,TPd),BackgroundColor3=C(10,11,12),BorderSizePixel=0,ZIndex=105})
F(SDp,{Size=U(1,0,0,1),BackgroundColor3=C(38,40,46),BorderSizePixel=0,ZIndex=106})
local SI=F(SDp,{Size=U(1,-14,1,-14),Position=O(7,7),BackgroundColor3=C(14,15,17),ZIndex=106},12,C(46,48,54),1.2)
local NB={}
for i,d in ipairs({{"🎮","Скрипты"},{"🛠","Утилиты"},{"👤","Профиль"},{"🏆","Достижения"},{"⚙","Настройки"}})do
 local b,g=ne(SI,U(1,-16,0,48),U(0,8,0,8+(i-1)*54),10,C(112,216,245),107)
 g.BackgroundTransparency=0.9
 local ic=L(b,{Size=U(0,22,1,0),Position=O(6,0),BackgroundTransparency=1,Text=d[1],Font=E.Font.GothamBold,TextSize=13,TextColor3=C(140,145,155),ZIndex=108})
 local tx=L(b,{Size=U(1,-32,1,0),Position=O(28,0),BackgroundTransparency=1,Text=d[2],Font=E.Font.GothamBold,TextSize=8,TextColor3=C(140,145,155),TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd,ZIndex=108})
 local bar=F(b,{Size=U(0,2,1,-14),Position=O(0,7),BackgroundColor3=C(112,216,245),BorderSizePixel=0,Visible=false,ZIndex=109},1)
 NB[i]={btn=b,ic=ic,tx=tx,glow=g,bar=bar,icBase=ic.Position}
end
local CT=F(MW,{Size=U(1,-SD,1,-TPd),Position=U(0,SD,0,TPd),BackgroundTransparency=1,ZIndex=104})
local PG={}
for i=1,5 do
 local pg=mk("ScrollingFrame",{Size=U(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor2=C(70,73,80),ScrollBarImageColor3=C(70,73,80),CanvasSize=U(0,0,0,0),Visible=i==1,ZIndex=104},CT)
 local pd=N("UIPadding",pg) pd.PaddingLeft,pd.PaddingRight,pd.PaddingTop,pd.PaddingBottom=UDim.new(0,GAP),UDim.new(0,GAP),UDim.new(0,GAP),UDim.new(0,10)
 PG[i]=pg
end
local function stab(i)
 for k,p in ipairs(PG)do p.Visible=(k==i)end
 local t=at()
 for k,n in ipairs(NB)do
  local on=k==i
  n.btn.BackgroundColor3=on and C(24,26,30)or C(18,19,22)
  n.glow.BackgroundTransparency=on and 0.72 or 0.94
  n.ic.TextColor3=on and t.accent or C(140,145,155)
  n.tx.TextColor3=on and t.accent or C(140,145,155)
  n.bar.BackgroundColor3=t.accent n.bar.Visible=on
  local s=n.btn:FindFirstChildOfClass("UIStroke") if s then s.Transparency=on and 0 or 0.65 end
  if on then n.ic.Position=n.icBase+O(5,0) tw(n.ic,0.3,{Position=n.icBase},E.EasingStyle.Back,E.EasingDirection.Out) rp(n.btn,t.accent) fs(n.btn,t.accent)end
 end
 if i==3 then if rP then rP()end if rF then rF()end end
 if i==4 and rA then rA()end
end
for i,n in ipairs(NB)do bd(n.btn.MouseButton1Click,function()pr(n.btn,0.95)stab(i)end)end
local UC={}
local function pi(id,im)
 local u=UC[id]
 if not u then
  local a,r=hj("https://apis.roblox.com/universes/v1/places/"..id.."/universe")
  if a and type(r)=="string"then local b,d=pcall(function()return HS:JSONDecode(r)end) if b and d and d.universeId then u=d.universeId end end
  UC[id]=u
 end
 im.Image="rbxthumb://type=GameIcon&id="..tostring(u or id).."&w=150&h=150"
end
local MBg=F(MW,{Size=U(1,0,1,0),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=1,Visible=false,ZIndex=300})
local MD=F(MBg,{Size=O(300,0),AutomaticSize=E.AutomaticSize.Y,Position=U(0.5,0,0.5,40),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C(17,18,21),ZIndex=301},14,C(232,50,58),1.4)
local mp=N("UIPadding",MD) mp.PaddingTop,mp.PaddingBottom,mp.PaddingLeft,mp.PaddingRight=UDim.new(0,12),UDim.new(0,12),UDim.new(0,12),UDim.new(0,12)
local ml=N("UIListLayout",MD) ml.Padding,ml.SortOrder=UDim.new(0,8),E.SortOrder.LayoutOrder
local mh=F(MD,{Size=U(1,0,0,34),LayoutOrder=1,BackgroundTransparency=1})
local mi=mk("ImageLabel",{Size=O(34,34),BackgroundColor3=C(24,25,29),Image="",ZIndex=302},mh,8,C(120,124,132),1)
L(mh,{Size=U(1,-42,0,10),Position=O(42,4),BackgroundTransparency=1,Text="ЗАПУСК СКРИПТА",Font=E.Font.GothamBold,TextSize=8,TextColor3=C(140,144,152),TextXAlignment=E.TextXAlignment.Left,ZIndex=302})
local mt=L(mh,{Size=U(1,-42,0,18),Position=O(42,15),BackgroundTransparency=1,Text="",Font=E.Font.GothamBlack,TextSize=13,TextColor3=W,TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd,ZIndex=302})
local mbo=L(MD,{Size=U(1,0,0,0),LayoutOrder=2,AutomaticSize=E.AutomaticSize.Y,BackgroundTransparency=1,Text="",Font=E.Font.Gotham,TextSize=11,TextColor3=C(165,169,177),TextXAlignment=E.TextXAlignment.Left,TextWrapped=true,ZIndex=302})
local mf=L(MD,{Size=U(1,0,0,12),LayoutOrder=3,BackgroundTransparency=1,Text="",Font=E.Font.Code,TextSize=9,TextColor3=C(110,114,122),TextXAlignment=E.TextXAlignment.Left,ZIndex=302})
local mbt=F(MD,{Size=U(1,0,0,30),LayoutOrder=4,BackgroundTransparency=1,ZIndex=302})
local bY,yg=ne(mbt,U(0.5,-4,1,0),U(0,0,0,0),7,C(228,230,236),303)
bY.Text,bY.Font,bY.TextSize,bY.TextColor3="Запустить",E.Font.GothamBold,12,C(228,230,236) bY.BackgroundColor3,bY.ClipsDescendants=C(26,27,31),true
local bN,ng=ne(mbt,U(0.5,-4,1,0),U(0.5,4,0,0),7,C(120,124,132),303)
bN.Text,bN.Font,bN.TextSize,bN.TextColor3="Отмена",E.Font.GothamBold,12,C(200,204,212) ng.BackgroundTransparency=0.94
local pd2,ld2,oa,ab=nil,false,0,nil
local function cbar()if ab then if ab.Parent then ab:Destroy()end ab=nil end end
local function ryb()
 cbar() PB[bY]=U(0.5,-4,1,0) bY.Size,bY.BackgroundColor3=U(0.5,-4,1,0),C(26,27,31)
 bY.TextColor3,bY.Text=C(228,230,236),"Запустить" bN.Visible,bN.Size=true,U(0.5,-4,1,0)
end
local function om(t,b,f,id,cb)
 mt.Text,mbo.Text,mf.Text=t,b,f or"" mf.Visible=f~=nil mi.Image=""
 if id then task.spawn(function()pcall(pi,id,mi)end)end
 pd2,ld2=cb,false oa=os.clock() ryb()
 MBg.Visible,MBg.BackgroundTransparency=true,1 MD.Position,MD.Size=U(0.5,0,0.5,40),O(300,0)
 tw(MBg,0.18,{BackgroundTransparency=0.55},E.EasingStyle.Quad)
 tw(MD,0.34,{Position=U(0.5,0,0.5,0)},E.EasingStyle.Back,E.EasingDirection.Out)
end
local function cm()
 if not MBg.Visible then return end pd2,ld2=nil,false
 tw(MD,0.16,{Position=U(0.5,0,0.5,24)},E.EasingStyle.Quad,E.EasingDirection.In)
 tw(MBg,0.18,{BackgroundTransparency=1})
 task.delay(0.2,function()MBg.Visible=false MD.Size=O(300,0)end)
end
bd(bN.MouseButton1Click,function()if ld2 then return end pr(bN,0.92)rp(bN)cm()end)
bd(bY.MouseButton1Click,function()
 rp(bY) if ld2 or not pd2 then return end pr(bY,0.94)
 local fn=pd2 ld2=true bY.Text,bY.TextColor3="ЗАГРУЗКА",C(160,164,172) bN.Visible=false
 tw(bY,0.22,{Size=U(1,0,1,0)},E.EasingStyle.Quad) PB[bY]=U(1,0,1,0)
 local bar=F(bY,{Size=U(0,0,1,0),BackgroundColor3=W,BackgroundTransparency=0.84,BorderSizePixel=0,ZIndex=303},7) ab=bar
 local shm=F(bar,{Size=U(0,40,1,0),BackgroundColor3=W,BackgroundTransparency=0.7,BorderSizePixel=0,ZIndex=303})
 N("UIGradient",shm).Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0.4),NumberSequenceKeypoint.new(1,1)})
 tw(bar,1.4,{Size=U(0.86,0,1,0)},E.EasingStyle.Quad)
 task.spawn(function()while ab==bar and bar.Parent do shm.Position=O(-40,0) tw(shm,0.6,{Position=U(1,0,0,0)},E.EasingStyle.Linear)task.wait(0.62)end end)
 task.spawn(function()
  local ok,e=pcall(fn) ld2=false
  if not ok then
   warn("[CoolHub] "..tostring(e)) bY.Text,bY.TextColor3="✕  ОШИБКА",C(255,120,128) bar.BackgroundColor3=C(255,80,90) sh(MD)
   task.delay(1.8,function()
    if not MBg.Visible then return end ryb()
    PB[bY],bY.Size=U(1,0,1,0),U(1,0,1,0) bY.Text,bY.TextColor3="Повторить",C(228,230,236)
   end)
  else
   bar.BackgroundColor3=C(110,240,155) tw(bar,0.2,{Size=U(1,0,1,0)}) tw(bY,0.2,{BackgroundColor3=C(24,46,32)})
   bY.Text,bY.TextColor3="✓  ГОТОВО",C(150,255,180) task.delay(0.6,cm)
  end
 end)
end)
bd(UI.InputBegan,function(i)
 if not MBg.Visible or ld2 then return end
 if i.UserInputType~=E.UserInputType.MouseButton1 and i.UserInputType~=E.UserInputType.Touch then return end
 if os.clock()-oa<0.2 then return end
 if not ir(MD,Vector2.new(i.Position.X,i.Position.Y))then cm()end
end)
local dg,ds,sps
bd(HD.InputBegan,function(i)if i.UserInputType~=E.UserInputType.MouseButton1 and i.UserInputType~=E.UserInputType.Touch then return end dg,ds,sps=true,i.Position,MW.AbsolutePosition end)
bd(UI.InputChanged,function(i)
 if not dg then return end
 if i.UserInputType~=E.UserInputType.MouseMovement and i.UserInputType~=E.UserInputType.Touch then return end
 local d=i.Position-ds MW.Position=O(sps.X+d.X,sps.Y+d.Y)
end)
bd(UI.InputEnded,function(i)if i.UserInputType==E.UserInputType.MouseButton1 or i.UserInputType==E.UserInputType.Touch then if dg then dg=false cw()end end end)
local col=false
local function clp()col=true MN.Visible=true MN.Size=O(30,30) tw(MN,0.2,{Size=O(46,46)},E.EasingStyle.Back) MW.Visible=false end
local function exp()col=false MN.Visible,MW.Visible=false,true cs()cw()end
bd(mB.MouseButton1Click,clp) bd(cB.MouseButton1Click,clp) bd(MN.MouseButton1Click,exp)
bd(UI.InputBegan,function(i,gp)
 if gp then return end
 if i.KeyCode==CF.toggleKey then if col then exp()else clp()end
 elseif i.KeyCode==E.KeyCode.Escape and MBg.Visible and not ld2 then cm()end
end)
local function apt()
 local t=at()
 for _,o in ipairs(PSt)do local s=o:FindFirstChildOfClass("UIStroke") if s then s.Color=t.accent end end
 for _,o in ipairs(PGl)do o.BackgroundColor3=t.accent end
 for _,o in ipairs(PGr)do if o:IsA("UIGradient")then o.Color=ColorSequence.new(t.cardA,t.cardB)end end
 for _,o in ipairs(PFl)do o.BackgroundColor3=t.border if o:IsA("TextButton")then o.TextColor3=t.accentText end end
 for _,c in ipairs(CP)do
  c.card:FindFirstChildOfClass("UIStroke").Color=t.cardStroke
  c.icon:FindFirstChildOfClass("UIStroke").Color=t.cardStroke
  c.btn.BackgroundColor3,c.btn.TextColor3=t.btnBg,t.btnText
  c.btn:FindFirstChildOfClass("UIStroke").Color=t.cardStroke
  c.glow.BackgroundColor3=t.accent c.glow.BackgroundTransparency=t.glowT
 end
 bs.Color,bg.BackgroundColor3=t.border,t.border
 MW.BackgroundColor3,SDp.BackgroundColor3=t.panel,t.side HT.Text=t.header
 if mS then mS.Color=t.border MN.BackgroundColor3,MN.TextColor3=t.panel,t.accent end
 local wz=(St.theme=="winter")or(St.theme=="auto"and st()=="winter")
 SL.Visible,GL.Visible=wz,wz
end
local SC={
 {id="sfoth",name="Dark SFOTH",desc="360° хитбокс, пресеты образов и авто-сбор мечей",file="DarkSFOTH.lua",placeIds={114899836055363,487316,1215581239}},
 {id="aftermath",name="Aftermath",desc="ESP игроков и генераторов, авто-починка и анти-инфекция",file="Aftermath.lua",placeIds={100915453230971,112900328111176,13967662135}},
 {id="residence",name="Residence Massacre",desc="ESP аномалий и генераторов, авто-ремонт и яркий свет",file="Residence.lua",placeIds={14437001043,14896802601,16667550979}},
}
local function ih(it)for _,id in ipairs(it.placeIds or{})do if id==game.PlaceId then return true end end return false end
local function lc(it)
 local fn,e=cp(gf(it.file)) if not fn then error(e)end
 local ok,re=pcall(fn)
 pcall(function()
  St.runsTotal+=1
  if it.id=="sfoth"then St.runsSfoth+=1 elseif it.id=="aftermath"then St.runsAftermath+=1 elseif it.id=="residence"then St.runsResidence+=1 end
  if St.runsSfoth>0 and St.runsAftermath>0 then St.dualScript=true end
  sv() ca() sf()
 end)
 if CF.collapseOnLaunch then pcall(clp)end
 if not ok then warn("[CoolHub] скрипт "..it.id..": "..tostring(re)) error(re)end
end
PG[1].CanvasSize=U(0,0,0,GAP*3+CH*2)
for i,it in ipairs(SC)do
 local sl=({ {GAP,GAP},{GAP*2+CW,GAP},{GAP,GAP*2+CH} })[i]
 if sl then
  local okC,eC=pcall(function()
   local t=at()
   local cd=F(PG[1],{Size=O(CW,CH),Position=O(sl[1],sl[2]),BackgroundColor3=C(20,21,24),ClipsDescendants=true,ZIndex=2},11,t.cardStroke,ih(it)and 1.8 or 1)
   local g=N("UIGradient",cd) g.Rotation,g.Color=90,ColorSequence.new(t.cardA,t.cardB) table.insert(PGr,g)
   local cg2=F(cd,{Size=U(1,10,1,10),Position=U(0,-5,0,-5),BackgroundColor3=t.accent,BackgroundTransparency=t.glowT,BorderSizePixel=0,ZIndex=1},15)
   local ic=mk("ImageLabel",{Size=O(42,42),Position=O(9,9),BackgroundColor3=C(24,25,29),Image="",ZIndex=3},cd,8,t.cardStroke,1)
   task.spawn(function()pcall(pi,it.placeIds[1],ic)end)
   L(cd,{Size=U(1,-70,0,18),Position=O(58,21),BackgroundTransparency=1,Text=it.name,Font=E.Font.GothamBlack,TextSize=11,TextColor3=W,TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd,ZIndex=4})
   L(cd,{Size=U(1,-70,0,30),Position=O(58,43),BackgroundTransparency=1,Text=it.desc,Font=E.Font.Gotham,TextSize=9,TextColor3=C(155,159,168),TextWrapped=true,TextYAlignment=E.TextYAlignment.Top,TextTruncate=E.TextTruncate.AtEnd,ZIndex=4})
   local sr=B(cd,{Size=U(1,-18,0,26),Position=U(0,9,1,-35),Text="Старт",Font=E.Font.GothamBlack,TextSize=10,BackgroundColor3=t.btnBg,TextColor3=t.btnText,AutoButtonColor=false,ZIndex=5},6,t.cardStroke,1.3)
   bd(sr.MouseButton1Click,function()pr(sr,0.94)rp(sr,t.accent)fs(cd,t.accent)om(it.name,it.desc,"Файл: "..it.file,it.placeIds[1],function()lc(it)end)end)
   bd(sr.MouseEnter,function()fs(sr,t.accent)end)
   table.insert(CP,{card=cd,icon=ic,btn=sr,glow=cg2})
   bd(cd.MouseEnter,function()tw(cd:FindFirstChildOfClass("UIStroke"),0.12,{Color=t.accent,Transparency=0})tw(cg2,0.15,{BackgroundTransparency=math.max(0.6,t.glowT-0.18)})tw(sr:FindFirstChildOfClass("UIStroke"),0.12,{Transparency=0})end)
   bd(cd.MouseLeave,function()tw(cd:FindFirstChildOfClass("UIStroke"),0.2,{Color=t.cardStroke})tw(cg2,0.2,{BackgroundTransparency=t.glowT})tw(sr:FindFirstChildOfClass("UIStroke"),0.2,{Transparency=0.35})end)
  end)
  if not okC then warn("[CoolHub] карточка "..it.id..": "..tostring(eC))end
 end
end
local function lsf(pg,p)
 local l=N("UIListLayout",pg) l.Padding,l.SortOrder=UDim.new(0,p),E.SortOrder.LayoutOrder
 local function up()pg.CanvasSize=U(0,0,0,l.AbsoluteContentSize.Y+18)end
 up() bd(l:GetPropertyChangedSignal("AbsoluteContentSize"),up) return l
end
local function bu()
 lsf(PG[2],6)
 local UL={
  {"🔄 Переподключиться",function()St.teleports+=1 TP:Teleport(game.PlaceId,LP)end},
  {"🌐 Сменить сервер",function()
   local a,r=hj("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100")
   if not a or type(r)~="string"then error("нет ответа")end
   for _,s in ipairs(HS:JSONDecode(r).data or{})do
    if s.playing<s.maxPlayers and s.id~=game.JobId then St.teleports+=1 TP:TeleportToPlaceInstance(game.PlaceId,s.id,LP)return end
   end
   error("свободных серверов нет")
  end},
  {"📋 Скопировать ссылку",function()if setclipboard then setclipboard("https://www.roblox.com/games/"..game.PlaceId)end St.copied+=1 tt("Ссылка скопирована","УТИЛИТА")end},
  {"💡 Полная яркость",function()LT.Brightness,LT.ClockTime,LT.Ambient=2.4,14,C(150,150,150)end},
  {"♻️ Сбросить персонажа",function()St.resets+=1 if LP.Character then LP.Character:BreakJoints()end end},
  {"🛰️ Инфо о сервере",function()tt("JobId: "..string.sub(game.JobId,1,12),"СЕРВЕР")end},
  {"🧹 Убрать хаб",function()SG:Destroy()end},
 }
 for i,u in ipairs(UL)do
  local b=B(PG[2],{Size=U(1,0,0,34),LayoutOrder=i,Text="  "..u[1],Font=E.Font.GothamBold,TextSize=10,BackgroundColor3=C(20,21,24),TextColor3=C(210,214,222),TextXAlignment=E.TextXAlignment.Left,AutoButtonColor=false},8,C(60,64,72),1)
  bd(b.MouseButton1Click,function()
   pr(b,0.98)rp(b)fs(b,at().accent)St.utilClicks+=1
   local a,e=pcall(u[2]) if not a then tt("Ошибка: "..tostring(e),"УТИЛИТА")end
   ca() sv()
  end)
  bd(b.MouseEnter,function()tw(b:FindFirstChildOfClass("UIStroke"),0.12,{Color=at().accent,Transparency=0})tw(b,0.12,{BackgroundColor3=C(26,28,32)})end)
  bd(b.MouseLeave,function()tw(b:FindFirstChildOfClass("UIStroke"),0.15,{Color=C(60,64,72)})tw(b,0.15,{BackgroundColor3=C(20,21,24)})end)
 end
end
local okU,eU=pcall(bu) if not okU then warn("[CoolHub] утилиты: "..tostring(eU))end
local function bp()
 lsf(PG[3],6)
 local PC=F(PG[3],{Size=U(1,0,0,76),LayoutOrder=1,BackgroundColor3=C(20,21,24)},10,C(60,64,72),1)
 local AH=F(PC,{Size=O(52,52),Position=U(0,10,0.5,-26),BackgroundColor3=C(26,27,31)},99)
 local avs=N("UIStroke",AH) avs.Thickness,avs.ApplyStrokeMode=2.2,E.ApplyStrokeMode.Border
 local avg=N("UIGradient",avs) avg.Color=ColorSequence.new(C(240,240,240),C(130,130,130))
 mk("ImageLabel",{Size=U(1,-4,1,-4),Position=O(2,2),BackgroundTransparency=1,Image="rbxthumb://type=AvatarHeadShot&id="..LP.UserId.."&w=150&h=150"},AH,99)
 L(PC,{Size=U(1,-80,0,16),Position=O(70,10),BackgroundTransparency=1,Text=LP.DisplayName,Font=E.Font.GothamBlack,TextSize=11,TextColor3=W,TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd})
 local rl=L(PC,{Size=U(1,-80,0,14),Position=O(70,28),BackgroundTransparency=1,Text="",Font=E.Font.GothamBold,TextSize=9,TextXAlignment=E.TextXAlignment.Left})
 local al=L(PC,{Size=U(1,-80,0,13),Position=O(70,45),BackgroundTransparency=1,Text="",Font=E.Font.Gotham,TextSize=9,TextColor3=C(150,154,162),TextXAlignment=E.TextXAlignment.Left})
 rP=function()
  local r,c=gri() rl.Text,rl.TextColor3="РАНГ: "..r,c
  al.Text="Достижений: "..cu().." / "..#AL
  local f=fbi(St.equipped) avg.Color,avs.Thickness=ColorSequence.new(f.c1,f.c2),f.thick
 end
 rP()
 local lbB=B(PG[3],{Size=U(1,0,0,30),LayoutOrder=2,Text="🏆 Лидерборд",Font=E.Font.GothamBold,TextSize=10,BackgroundColor3=C(24,23,18),TextColor3=C(255,215,90),AutoButtonColor=false},8,C(120,100,35),1.3)
 L(PG[3],{Size=U(1,0,0,14),LayoutOrder=3,BackgroundTransparency=1,Text="РАМКИ",Font=E.Font.GothamBlack,TextSize=9,TextColor3=C(160,164,172),TextXAlignment=E.TextXAlignment.Left})
 local FRw={}
 local function pt(en)
  local f,lk2,eq=en.f,not ifo(en.f),St.equipped==en.f.id
  en.swStroke.Transparency=lk2 and 0.72 or 0
  en.nm.TextColor3=lk2 and C(150,154,162)or W
  local rs=en.row:FindFirstChildOfClass("UIStroke")
  rs.Color=lk2 and C(50,52,58)or f.c1 SB[rs]={c=rs.Color,t=1}
  if eq then en.st.Text,en.st.TextColor3="НАДЕТА",C(120,255,160)
  elseif lk2 then en.st.Text,en.st.TextColor3="ЗАКРЫТА — "..an(f.achKey),C(120,124,132)
  else en.st.Text,en.st.TextColor3="ОТКРЫТА",C(150,154,162)end
  en.btn.Text=eq and"Надета"or(lk2 and"Закрыта"or"Надеть")
  en.btn.TextColor3=lk2 and C(120,124,132)or C(200,204,212)
 end
 for i,f in ipairs(FL)do
  local rw=B(PG[3],{Size=U(1,0,0,36),LayoutOrder=100+i,BackgroundColor3=C(20,21,24),AutoButtonColor=false,Text=""},8,C(50,52,58),1)
  local sw=F(rw,{Size=O(24,24),Position=U(0,8,0.5,-12),BackgroundColor3=C(13,14,16)},12,f.c1,f.thick)
  N("UIGradient",sw:FindFirstChildOfClass("UIStroke")).Color=ColorSequence.new(f.c1,f.c2)
  local nm=L(rw,{Size=U(1,-90,0,14),Position=O(38,4),BackgroundTransparency=1,Text=f.name,Font=E.Font.GothamBold,TextSize=9,TextColor3=W,TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd})
  local stt=L(rw,{Size=U(1,-90,0,12),Position=O(38,19),BackgroundTransparency=1,Text="",Font=E.Font.Gotham,TextSize=8,TextColor3=C(120,124,132),TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd})
  local bt=B(rw,{Size=O(46,22),Position=U(1,-54,0.5,-11),Text="Надеть",Font=E.Font.GothamBold,TextSize=9,BackgroundColor3=C(30,34,40),TextColor3=C(200,204,212),AutoButtonColor=false},5)
  local en={f=f,row=rw,nm=nm,st=stt,btn=bt,swStroke=sw:FindFirstChildOfClass("UIStroke")}
  FRw[i]=en pt(en)
  bd(rw.MouseButton1Click,function()
   pr(rw,0.98)
   if not ifo(f)then fs(rw,C(255,110,120))sh(rw)task.delay(0.45,function()pt(en)end)tt("Нужно достижение: "..an(f.achKey),"РАМКА ЗАКРЫТА")return end
   rp(rw,f.c1) St.equipped,St.framesUsed=f.id,St.framesUsed+1 sv()
   for _,r in ipairs(FRw)do pt(r)end
   rP() ca()
   tw(avs,0.1,{Thickness=f.thick+3,Color=W},E.EasingStyle.Quad)
   task.delay(0.16,function()tw(avs,0.4,{Thickness=f.thick,Color=f.c1},E.EasingStyle.Back)end)
   local gr=sw:FindFirstChildOfClass("UIStroke"):FindFirstChildOfClass("UIGradient")
   tw(gr,0.35,{Rotation=90},E.EasingStyle.Quad) task.delay(0.36,function()tw(gr,0.4,{Rotation=0})end)
   tt("Надета: "..f.name,"РАМКА")
  end)
 end
 rF=function()for _,r in ipairs(FRw)do pt(r)end end
 local LBg=F(MW,{Size=U(1,0,1,0),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.6,Visible=false,ZIndex=310})
 local LB=F(LBg,{Size=O(340,330),Position=U(0.5,0,0.5,0),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C(7,7,8),ZIndex=311},16,C(232,50,58),1.6)
 L(LB,{Size=U(1,-50,0,18),Position=O(14,12),BackgroundTransparency=1,Text="ЛИДЕРБОРД",Font=E.Font.GothamBlack,TextSize=13,TextColor3=W,TextXAlignment=E.TextXAlignment.Left,ZIndex=312})
 L(LB,{Size=U(1,-50,0,12),Position=O(14,28),BackgroundTransparency=1,Text="ТОП-10 ПО ОЧКАМ",Font=E.Font.GothamBold,TextSize=8,TextColor3=C(130,134,142),TextXAlignment=E.TextXAlignment.Left,ZIndex=312})
 local lbC=B(LB,{Size=O(24,24),Position=U(1,-34,0,10),Text="X",Font=E.Font.GothamBlack,TextSize=11,BackgroundColor3=C(30,16,18),TextColor3=C(255,120,130),AutoButtonColor=false,ZIndex=312},6,C(232,80,90),1.2)
 local lS=mk("ScrollingFrame",{Size=U(1,-24,0,224),Position=O(12,50),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C(90,94,102),CanvasSize=U(0,0,0,0),ZIndex=312},LB)
 N("UIPadding",lS).PaddingTop=UDim.new(0,4)
 local lL=N("UIListLayout",lS) lL.Padding,lL.SortOrder=UDim.new(0,4),E.SortOrder.LayoutOrder
 local lR={}
 for i=1,10 do
  local b2=(i==1 and C(255,199,0))or(i==2 and C(178,178,178))or(i==3 and C(168,102,62))or C(18,19,22)
  local tc=(i>3)and C(225,228,235)or C(16,12,6)
  local rw=F(lS,{Size=U(1,0,0,24),LayoutOrder=i,BackgroundColor3=b2,BorderSizePixel=0,ZIndex=312},5,C(40,42,48),1)
  L(rw,{Size=O(22,24),BackgroundTransparency=1,Text=(i==1 and"👑")or tostring(i),Font=E.Font.GothamBlack,TextSize=9,TextColor3=tc,ZIndex=313})
  local av=mk("ImageLabel",{Size=O(18,18),Position=O(24,3),BackgroundColor3=C(30,32,36),Image="",ZIndex=313},rw,9)
  local nm=L(rw,{Size=U(1,-110,0,24),Position=O(48,0),BackgroundTransparency=1,Text="—",Font=E.Font.GothamBold,TextSize=9,TextColor3=tc,TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd,ZIndex=313})
  local pt2=L(rw,{Size=O(54,24),Position=U(1,-60,0,0),BackgroundTransparency=1,Text="",Font=E.Font.GothamBlack,TextSize=9,TextColor3=tc,TextXAlignment=E.TextXAlignment.Right,ZIndex=313})
  lR[i]={row=rw,nm=nm,pts=pt2,av=av}
 end
 local lbN=L(LB,{Size=U(1,-24,0,14),Position=U(0,12,0,282),BackgroundTransparency=1,Text="",Font=E.Font.Gotham,TextSize=8,TextColor3=C(140,144,152),TextXAlignment=E.TextXAlignment.Left,ZIndex=312})
 local lbR=B(LB,{Size=U(1,-24,0,20),Position=U(0,12,0,298),Text="Обновить",Font=E.Font.GothamBold,TextSize=9,BackgroundColor3=C(24,25,29),TextColor3=C(220,224,232),AutoButtonColor=false,ZIndex=312},6,C(70,74,82),1)
 local function loadLB()
  lbN.Text="Загрузка..."
  task.spawn(function()
   local a,b=hj(CF.firebase.."/users.json")
   if not a or type(b)~="string"then lbN.Text="Не удалось загрузить."return end
   local o2,d=pcall(function()return HS:JSONDecode(b)end)
   if not o2 or type(d)~="table"then lbN.Text="Пока пусто."return end
   local ls={}
   for uid,rc in pairs(d)do if type(rc)=="table"then ls[#ls+1]={id=tonumber(uid)or 0,name=tostring(rc.name or"?"),points=tonumber(rc.points)or 0}end end
   table.sort(ls,function(a1,b1)return a1.points>b1.points end)
   for i,r in ipairs(lR)do
    local rc=ls[i] local s=r.row:FindFirstChildOfClass("UIStroke")
    if rc then
     r.nm.Text=rc.name..(rc.id==LP.UserId and"  (ты)"or"") r.pts.Text=tostring(rc.points)
     r.av.Image=rc.id>0 and("rbxthumb://type=AvatarHeadShot&id="..rc.id.."&w=48&h=48")or""
     s.Color=rc.id==LP.UserId and C(120,255,160)or C(40,42,48) s.Transparency=rc.id==LP.UserId and 0 or 1
    else r.nm.Text,r.pts.Text,r.av.Image,s.Transparency="—","","",1 end
   end
   lbN.Text=#ls==0 and"Ещё никто не запускал."or("Всего участников: "..#ls)
  end)
 end
 local function openLB()
  LBg.Visible,LBg.BackgroundTransparency=true,1 tw(LBg,0.2,{BackgroundTransparency=0.6})
  LB.Size=O(300,316) tw(LB,0.3,{Size=O(340,330)},E.EasingStyle.Back)
  for _,r in ipairs(lR)do r.nm.Text,r.pts.Text,r.av.Image="—","",""end
  loadLB()
 end
 bd(lbB.MouseButton1Click,function()pr(lbB,0.98)rp(lbB,C(255,215,90))openLB()end)
 bd(lbR.MouseButton1Click,function()pr(lbR,0.96)loadLB()end)
 bd(lbC.MouseButton1Click,function()
  pr(lbC,0.9) tw(LB,0.16,{Size=O(320,316)},E.EasingStyle.Quad,E.EasingDirection.In)
  tw(LBg,0.18,{BackgroundTransparency=1}) task.delay(0.2,function()LBg.Visible=false end)
 end)
 bd(UI.InputBegan,function(i)
  if not LBg.Visible then return end
  if i.UserInputType~=E.UserInputType.MouseButton1 and i.UserInputType~=E.UserInputType.Touch then return end
  if not ir(LB,Vector2.new(i.Position.X,i.Position.Y))then LBg.Visible=false end
 end)
end
local okP,eP=pcall(bp) if not okP then warn("[CoolHub] профиль: "..tostring(eP))end
local function ba()
 lsf(PG[4],5)
 local hd=F(PG[4],{Size=U(1,0,0,34),LayoutOrder=1,BackgroundColor3=C(20,21,24)},8,C(60,64,72),1)
 local hT=L(hd,{Size=U(1,-12,1,0),Position=O(9,0),BackgroundTransparency=1,Text="ОТКРЫТО 0 / 0",Font=E.Font.GothamBlack,TextSize=10,TextColor3=C(228,230,236),TextXAlignment=E.TextXAlignment.Left})
 local hF=F(hd,{Size=U(0,0,0,3),Position=U(0,9,1,-7),BackgroundColor3=C(120,255,160),BorderSizePixel=0},2)
 local rs={}
 for i,a in ipairs(AL)do
  local rw=F(PG[4],{Size=U(1,0,0,42),LayoutOrder=i+1,BackgroundColor3=C(20,21,24)},8,C(52,54,60),1)
  L(rw,{Size=U(1,-80,0,15),Position=O(9,5),BackgroundTransparency=1,Text=a.name,Font=E.Font.GothamBold,TextSize=10,TextColor3=C(200,204,212),TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd})
  L(rw,{Size=U(1,-80,0,13),Position=O(9,22),BackgroundTransparency=1,Text=a.desc,Font=E.Font.Gotham,TextSize=8,TextColor3=C(140,144,152),TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd})
  local s=L(rw,{Size=U(0,68,1,0),Position=U(1,-74,0,0),BackgroundTransparency=1,Text="",Font=E.Font.GothamBlack,TextSize=9,TextXAlignment=E.TextXAlignment.Right})
  rs[i]={a=a,row=rw,status=s}
 end
 rA=function()
  local tt2,gt=#AL,cu() hT.Text="ОТКРЫТО "..gt.." / "..tt2
  tw(hF,0.4,{Size=U(math.clamp(gt/math.max(tt2,1),0,1),-18,0,3)})
  for _,r in ipairs(rs)do
   local dn=St.unlocked[r.a.key]
   r.status.Text=dn and"ОТКРЫТО"or(math.min(gac(r.a),r.a.goal).." / "..r.a.goal)
   r.status.TextColor3=dn and C(120,255,160)or C(150,154,162)
   r.row.BackgroundColor3=dn and C(22,30,24)or C(20,21,24)
   local s=r.row:FindFirstChildOfClass("UIStroke")
   s.Color=dn and C(60,130,85)or C(52,54,60) s.Transparency=dn and 0.4 or 1
  end
 end
 rA()
end
local okA,eA=pcall(ba) if not okA then warn("[CoolHub] достижения: "..tostring(eA))end
local function bst()
 lsf(PG[5],6) local n=0
 local function rw(lb,tx,cb)
  n+=1
  local r=F(PG[5],{Size=U(1,0,0,34),LayoutOrder=n,BackgroundColor3=C(20,21,24)},8,C(60,64,72),1)
  L(r,{Size=U(1,-92,1,0),Position=O(9,0),BackgroundTransparency=1,Text=lb,Font=E.Font.GothamBold,TextSize=10,TextColor3=W,TextXAlignment=E.TextXAlignment.Left,TextTruncate=E.TextTruncate.AtEnd})
  local b=B(r,{Size=O(76,22),Position=U(1,-84,0.5,-11),Text=tx,Font=E.Font.GothamBold,TextSize=9,BackgroundColor3=C(30,34,40),TextColor3=C(200,204,212),AutoButtonColor=false},5,C(70,76,86),1)
  bd(b.MouseButton1Click,function()pr(b,0.92)rp(b)cb()end)
  return b
 end
 n+=1
 local thd2=F(PG[5],{Size=U(1,0,0,22),LayoutOrder=n,BackgroundTransparency=1})
 L(thd2,{Size=U(1,0,1,0),BackgroundTransparency=1,Text="Тема оформления",Font=E.Font.GothamBold,TextSize=10,TextColor3=W,TextXAlignment=E.TextXAlignment.Left})
 n+=1
 local tb=F(PG[5],{Size=U(1,0,0,30),LayoutOrder=n,BackgroundTransparency=1})
 local tl=N("UIListLayout",tb) tl.FillDirection,tl.Padding=E.FillDirection.Horizontal,UDim.new(0,5)
 local tbs={}
 local function ptT()
  for _,e in ipairs(tbs)do
   local on=St.theme==e.key
   e.btn.BackgroundColor3=on and C(240,240,240)or C(24,25,29)
   e.btn.TextColor3=on and C(12,12,12)or C(200,204,212)
   local s=e.btn:FindFirstChildOfClass("UIStroke") if s then s.Color=on and W or C(60,64,72)end
  end
 end
 for _,e in ipairs({{"auto","Авто"},{"standard","Стандарт"},{"winter","Зима"},{"halloween","Хэллоуин"},{"valentine","Валентин"}})do
  local b=B(tb,{Size=U(0,88,1,0),Text=e[2],Font=E.Font.GothamBold,TextSize=9,BackgroundColor3=C(24,25,29),TextColor3=C(200,204,212),AutoButtonColor=false,TextTruncate=E.TextTruncate.AtEnd},6,C(60,64,72),1)
  bd(b.MouseButton1Click,function()
   pr(b,0.94) St.theme,St.themesUsed=e[1],St.themesUsed+1 sv() apt() ptT()
   tt("Тема: "..e[2],"ОФОРМЛЕНИЕ") ca()
  end)
  tbs[#tbs+1]={key=e[1],btn=b}
 end
 ptT()
 rw("Сворачивать после запуска",CF.collapseOnLaunch and"Вкл"or"Выкл",function()
  CF.collapseOnLaunch=not CF.collapseOnLaunch
  tt(CF.collapseOnLaunch and"Автосворачивание вкл"or"Автосворачивание выкл","НАСТРОЙКА")
 end)
 rw("Синхронизация","Отправить",function()tt(sf()and"Профиль отправлен"or"Не удалось отправить","СИНХРО")end)
 rw("Сбросить прогресс","Сброс",function()
  om("Сброс прогресса","Достижения, рамки и статистика будут обнулены. Это не отменить.",nil,nil,function()
   St=df() St.unlocked={} sv() apt()
   if rA then rA()end if rF then rF()end if rP then rP()end
   tt("Прогресс сброшен","СБРОС")
  end)
 end)
 rw("Перезагрузить лоадер","Reload",function()
  SG:Destroy()
  local fn=cp(gf("Loader.lua")) if fn then fn()else error("не удалось перезагрузить")end
 end)
end
local okS,eS=pcall(bst) if not okS then warn("[CoolHub] настройки: "..tostring(eS))end
function sf()
 if not LP.UserId or LP.UserId==0 then return false end
 return hj(CF.firebase.."/users/"..LP.UserId..".json","PUT",{userId=LP.UserId,name=LP.DisplayName,points=cu()*10+St.runsTotal+math.floor(St.minutesTotal/5),rank=gri(),frame=St.equipped,ach=cu(),seen=os.time()})
end
local ac,mA,aT=0,0,0
bd(LP.CharacterAdded,function(ch)
 aT=0
 local tg=N("BillboardGui") tg.Name,tg.Size,tg.StudsOffset,tg.AlwaysOnTop="CoolHub_UserTag",U(0,120,0,20),Vector3.new(0,2.6,0),true
 local t=N("TextLabel",tg) t.Size,t.BackgroundTransparency,t.Text,t.Font=U(1,0,1,0),1,"CoolHub",E.Font.GothamBlack
 t.TextSize,t.TextColor3=11,C(235,235,235) tg.Parent=ch:WaitForChild("Head")
end)
bd(RN.Heartbeat,function(dt)
 local ch=LP.Character local hum=ch and ch:FindFirstChildOfClass("Humanoid")
 if hum then
  if hum.FloorMaterial==E.Material.Air then aT+=dt if aT>St.maxAirStreak then St.maxAirStreak=aT ca()end
  else aT=0 end
 end
 ac+=dt mA+=dt
 if mA>=60 then mA-=60 St.minutesTotal+=1 ca()sv()end
 if ac>=0.4 then ac=0 HT.Text=at().header.."  •  "..cu().."/"..#AL end
end)
task.spawn(function()
 while SG.Parent do
  local n=0
  for _,p in ipairs(Pl:GetPlayers())do if p~=LP and p:GetAttribute("CoolHub")then n+=1 end end
  if n>St.maxHubPeers then St.maxHubPeers=n ca()end
  task.wait(6)
 end
end)
task.spawn(function()
 if LP:GetAttribute("CoolHub")==nil then LP:SetAttribute("CoolHub",true)end
 while SG.Parent do pcall(sf)task.wait(CF.syncInterval)end
end)
St.sessions+=1 sv() stab(1) apt() ca() tt("CoolHub загружен","ЗАГРУЗКА") bd(SG.Destroying,sv)
