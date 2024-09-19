local ObjectCache = require(script.Cache)

local ObjectClusterStatic = {}
ObjectClusterStatic.__index = ObjectClusterStatic
ObjectClusterStatic.__type = "ObjectCluster"

export type ObjectCluster = {
	caches: {
		[string]: ObjectCache.ObjectCache
	}
}

local function _warn(...)
	warn("[ObjectCache]", ..., debug.traceback())
end

function ObjectClusterStatic.new(): ObjectCluster
	local cluster: ObjectCache.ObjectCache = {
		caches = {}
	}
	
	setmetatable(cluster, ObjectClusterStatic)
	
	return cluster
end

function ObjectClusterStatic:CreateCache(identifier: string, template: Instance, numberOfCopies: number?, cacheParent: Instance?): ObjectCache.ObjectCache
	if self.caches[identifier] then
		_warn(`{identifier} already has a cache assigned for this cluster`)
		return nil
	end

	if not template then
		_warn(`[{identifier}] Template is required to create a cache`, debug.traceback())
		return nil
	end

	self.caches[identifier] = ObjectCache.new(template, numberOfCopies, cacheParent)
	return self.caches[identifier]
end

function ObjectClusterStatic:GetCache(indentifier: string): ObjectCache.ObjectCache
	return self.caches[indentifier]
end

function ObjectClusterStatic:Destroy()
	for _,cache in self.caches do
		cache:Destroy()
	end
	
	self.caches = nil
end

return ObjectClusterStatic