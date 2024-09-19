local Math = {}

-- POST: true = good, false = bad
function Math.NaNCheck(cframe: CFrame)
    return cframe.LookVector == cframe.LookVector
end

function Math.RoundToNearest(n: number, r: number)
    return math.round(n / r) * r
end

function Math.CalculateAverage(tbl: {number})
    local total = 0

    for _,v in tbl do
        total += v
    end

    return total / #tbl
end

function Math.CommaValue(n: number)
    local left,num,right = string.match(n,'^([^%d]*%d)(%d*)(.-)$')
    return left..(num:reverse():gsub('(%d%d%d)','%1,'):reverse())..right
end

return Math