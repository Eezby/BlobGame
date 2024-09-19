local Table = {}

function Table.HasEntry(dict: {any})
	for _,_ in dict do
		return true
	end

	return false
end

function Table.CountDictionary(dict: {any})
	local count = 0
	
	for _,_ in dict do
		count += 1
	end

	return count
end

function Table.DeepCopy(tbl: {any})
	local copy = {}

	for k,v in tbl do
		if type(v) == "table" then
			copy[k] = Table.DeepCopy(v)
		else
			copy[k] = v
		end
	end

	return copy
end

function Table.Reconcile(target, template)
	for k, v in pairs(template) do
		if type(k) == "string" then -- Only string keys will be reconciled
			if target[k] == nil then
				if type(v) == "table" then
					target[k] = Table.DeepCopy(v)
				else
					target[k] = v
				end
			elseif type(target[k]) == "table" and type(v) == "table" then
				Table.Reconcile(target[k], v)
			end
		end
	end
end

function Table.RemoveTableNil(tbl: {any})
	local newTable = {}

	for _,v in tbl do
		table.insert(newTable, v)
	end

	return newTable
end

function Table.CombineTables(tbl1: table, tbl2: table)
	local newTable = {}

	for _,v in tbl1 do
		table.insert(newTable, v)
	end

	for _,v in tbl2 do
		table.insert(newTable, v)
	end

	return newTable
end

function Table.GetFirstTableValue(tbl: {any})
	for _,v in tbl do
		return v
	end
end

function Table.SearchTable(tbl: any, property: string, value: any)
    if not tbl then return end

    if tbl[property] then
        return (tbl[property] == value)
    end

    for i,entry in tbl do
        if entry[property] then
            if entry[property] == value then
                return true, entry, i
            end
        elseif type(entry) == "table" then
            local wasFound, object, index = Table.SearchTable(entry, property, value)
            if wasFound then
                return true, object, index
            end
        end
    end

    return false
end

return Table