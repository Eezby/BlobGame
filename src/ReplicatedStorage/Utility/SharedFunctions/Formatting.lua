local SUFFIX_LIST = { "", "K", "M", "B", "T", "Q", "Qi", "S", "Sp"}

local Formatting = {}

function Formatting.Abbreviate(value: number, decimals: number?, hideSmallDecimals: boolean?)
	local idp = decimals and decimals or 2 -- how many decimal places to show
	local exp = math.floor(math.log(math.max(1, math.abs(value)), 1000))
	if exp <= 1 and hideSmallDecimals then
		idp = 0
	end
	local suffix = SUFFIX_LIST[1 + exp] or ("e+" .. exp)
	local norm = math.floor(value * ((10 ^ idp) / (1000 ^ exp))) / (10 ^ idp)
	local split = string.split(norm, ".")

	if split[2] == nil then
		idp = 0
	end

	return ("%." .. idp .. "f%s"):format(norm, suffix)
end
return Formatting