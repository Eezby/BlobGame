local Time = {}

function Time.GetUTCTime()
    return os.time(os.date("!*t"))
end

function Time.MinutesSeconds(t)
    return string.format("%02i:%02i", t / 60 % 60, t % 60)
end

function Time.HourMinutes(t)
    return string.format("%02i:%02i", t / 60 ^ 2, t / 60 % 60)
end

function Time.Hour(t)
	return string.format("%02i:%02i:%02i", t / 60 ^ 2, t / 60 % 60, t % 60)
end

function Time.HourClean(t)
	return string.format("%02ih %02im %02is", t / 60 ^ 2, t / 60 % 60, t % 60)
end

function Time.DayShort(t)
	return string.format("%02id %02ih %02im", t / 60 ^ 2 / 24, t / 60 ^ 2 % 24, t / 60 % 60)
end

function Time.SmartFormatSeconds(seconds: number)
    local formattedTime = Time.FormatSeconds(seconds)
    if formattedTime.days > 0 then
        return `{formattedTime.days} Days`
    end

    return string.format("%02dh %02dm %02ds", formattedTime.hours, formattedTime.minutes, formattedTime.seconds)
end

function Time.FormatSeconds(seconds: number)
    local days = math.floor(seconds / 86400)
    local hours = math.floor(seconds / 3600) % 24
    local minutes = math.floor(seconds / 60) % 60
    local secs = seconds % 60

    return {
        days = days,
        hours = hours,
        minutes = minutes,
        seconds = secs
    }
end

return Time