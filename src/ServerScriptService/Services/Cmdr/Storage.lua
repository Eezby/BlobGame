local Storage = {}
Storage.Data = {}

function Storage.Set(key: any, value: any)
    Storage.Data[key] = value

    return Storage.Data[key]
end

function Storage.Get(key: any)
    return Storage.Data[key]
end

return Storage