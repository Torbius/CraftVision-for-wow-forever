-- Run from repository root with generated Data files present.
local F={}
for line in io.lines('CraftVision/CraftVision.toc') do
 if line:match('%.lua$') and not line:match('UI.lua$') and not line:match('Auction.lua$') then assert(loadfile('CraftVision/'..line))('CraftVision',F) end
end
F.db={recipes={},prices={},vendors={},seen={}}
F.Price=function(id) return id%100+1,'Test',0 end
F.AuctionPrice=function(id) return id%100+1,'Test',0 end
F.Bags=function() return 0 end
local total=0; local sources=0; local count=0
for id,p in pairs(F.foreverDB.professions) do
 F.profID=id; F.skill=120; F.cap=300; F.rows={};F.byID={}; F.browseUnlearned=false
 F.Catalog.Rebuild(); local rows=F.Catalog.Rows(); count=count+1
 local n=0; for _ in pairs(p.recipes) do n=n+1 end
 assert(#rows==n, 'incomplete catalog')
 assert(F.Catalog.Count(id)==nil)
 for _,r in ipairs(rows) do
  assert(r.catalogOnly and r.learnState=='unchecked' and r.id>0 and r.name and type(r.icon)=='number')
  assert(F.Craft.Count(r)==nil)
  for _,k in ipairs({'all','trainer','vendor','drop','quest','auction','automatic'}) do F.Catalog.HasSource(r,k) end
  local lines=F.Catalog.SourceLines(r);assert(#lines>=2);sources=sources+1
  if r.full then assert(r.o<=r.y and r.y<=r.g and r.g<=r.grey) end
  if r.cost then assert(r.cost>=0) end
 end
 local best=F.Best(F.rows);assert(best==nil)
 local plan=F.Plan(F.rows,120,150,300);assert(plan.reached==120)
 local first=rows[1]; local learned={id=first.id,name=first.name,mats={},complete=false,at=120,gain=1}
 F.rows={learned}; F.byID={[first.id]=learned}; F.db.recipes[tostring(id)]={rows=F.rows}
 F.Catalog.Rebuild(); assert(#F.Catalog.Rows()==n); assert(F.Catalog.Get(first.id)==learned);assert(learned.learnState=='learned')
 F.browseUnlearned=true; F.Catalog.Rebuild(); assert(F.Catalog.Get(first.id).catalogOnly)
 if F.foreverDB.gathering[id] then for _,skill in ipairs({0,1,120,300}) do assert(#F.Catalog.GatherLines(id,skill)>0) end end
 total=total+n
end
assert(count==12 and total>1000); print('Catalog tests:',total,'recipes',count,'professions',sources,'source panels')
