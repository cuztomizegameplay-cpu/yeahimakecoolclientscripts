local ReplicatedStorage=game:GetService("ReplicatedStorage")
local folder=ReplicatedStorage:FindFirstChild("MeleesSet")or Instance.new("Folder")
folder.Name="MeleesSet"
folder.Parent=ReplicatedStorage

local lists={
{"ACT Trophy","Balloon Sword","Promo"},
{"Ban Hammer","Crowbar","Promo"},
{"Let The Skies Fall","Mop","Remains of a Comet"},
{"Da Melee","Calculator","Bundle"},
{"Assimilator","Can Mace","Bundle"},
{"Pumpkin Staff","Paddle","Epic"},
{"Moderation Hammer","Sledgehammer","Promo"},
{"Rubber Hammer","Makeshift Axe","Epic"},
{"Killbrick Melee","Machete","Rare"},
{"Bouquet","Baton","Common","Valentines"},
{"Bat","Newspaper","Common","Summer"},
{"Bloxy","Combat Knife","Promo"},
{"Swordfish","Fish","Epic","Christmas"},
{"Icicle","Tactical Knife","Epic","Christmas"},
{"Wrench","Rusty Pipe","Epic","Summer"},
{"The Darkheart","Classic Sword","Quest Item"},
{"The Firebrand","Candleabra","Quest Item"},
{"The Illumina","Kukri","Quest Item"},
{"Guitar","Coral Blade","Quest Item"},
{"Toy Tree","Blade","Rare"},
{"Space Katana","Katana","Legendary","Galactic Assault"},
{"OG Space Katana","Katana","Legendary-Old","Galactic Assault"},
{"Scythe","Bat Axe","Epic","Halloween"},
{"Seal","Crowbar","Bundle"},
{"Handy Candy","Kunai","Epic","Halloween"}
}

local added=0
local skipped=0

for _,data in ipairs(lists)do
local source,target,rarity,event=data[1],data[2],data[3],data[4]
if not folder:FindFirstChild(target)then
local entry=Instance.new("StringValue")
entry.Name=target
entry.Value=source

local rarityValue=Instance.new("StringValue")
rarityValue.Name="Rarity"
rarityValue.Value=rarity
rarityValue.Parent=entry

local eventValue=Instance.new("StringValue")
eventValue.Name="Event"
eventValue.Value=event or ""
eventValue.Parent=entry

entry.Parent=folder
added+=1
else
warn("Skipped duplicate target:",target,"for",source)
skipped+=1
end
end

print("Melee entries added:",added,"Skipped:",skipped)
