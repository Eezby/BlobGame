local HttpService = game:GetService("HttpService")

local CFRAME_LOCATION = CFrame.new(0, 10e6, 0)

local ObjectCacheStatic = {}
ObjectCacheStatic.__index = ObjectCacheStatic
ObjectCacheStatic.__type = "ObjectCache"

export type CacheObject = {
	available: boolean,
	object: Instance
}

export type ObjectCache = {
	template: Instance,
	pool: {
		[number]: CacheObject
	},
	cacheParent: Instance
}

local function anchorInstance(instance: Instance, value: boolean)
	if instance:IsA("BasePart") then
		instance.Anchored = value
	elseif instance:IsA("Model") and instance.PrimaryPart ~= nil then
		instance.PrimaryPart.Anchored = value
	end
end

function ObjectCacheStatic.new(template: Instance, numberOfCopies: number?, cacheParent: number?): ObjectCache
	numberOfCopies = numberOfCopies or 0
	cacheParent = cacheParent or workspace
	
	local cache: ObjectCache = {
		template = template,
		pool = {},
		cacheParent = cacheParent
	}
	
	setmetatable(cache, ObjectCacheStatic)
	
	template:PivotTo(CFRAME_LOCATION)
	for i = 1,numberOfCopies do
		cache:Expand()
	end
	
	return cache
end

function ObjectCacheStatic:Expand(): CacheObject
	local newObject: CacheObject = {
		available = true,
		instance = self.template:Clone()
	}
	
	anchorInstance(newObject.instance, true)
	newObject.instance.Parent = self.cacheParent
	
	table.insert(self.pool, newObject)
	
	return newObject
end

function ObjectCacheStatic:GetObject(): Instance
	local chosenObject = nil

	for _,object in self.pool do
		if not object.available then continue end
		chosenObject = object
		break
	end
	
	if not chosenObject then
		chosenObject = self:Expand()
	end

	chosenObject.available = false
	chosenObject.instance:SetAttribute("SessionId", HttpService:GenerateGUID(false))
	
	return chosenObject.instance
end

function ObjectCacheStatic:ReturnObject(instance: Instance): boolean
	anchorInstance(instance, true)
    instance.Parent = self.cacheParent
	instance:PivotTo(CFRAME_LOCATION)
	instance:SetAttribute("SessionId", nil)
	
	for _,object in self.pool do
		if object.instance == instance then
			object.available = true
			return true
		end
	end
	
	return false
end

function ObjectCacheStatic:Destroy()
	for _,object in self.pool do
		object.instance:Destroy()
	end
	
	self.pool = nil
	self.template = nil
	self.cacheParent = nil
end

return ObjectCacheStatic
