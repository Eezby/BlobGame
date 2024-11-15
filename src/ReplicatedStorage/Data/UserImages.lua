local Players = game:GetService("Players")
local UserImages = {}
UserImages.Data = {
    "rbxthumb://type=AvatarHeadShot&id=6288941&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=7718904&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=66029526&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=92726065&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=50313139&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=99414827&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=71882896&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=735642746&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=509670260&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=652102412&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=852900376&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=514811703&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=959587967&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=659212301&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=659461000&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=773313403&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4152915363&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3713048795&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=2594326032&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3864097954&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4128446109&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3349410530&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4019842528&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4065753675&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4632145158&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3722759928&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=2938041059&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4943691207&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4634743992&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3161069288&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3017955267&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4895789359&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3781272075&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=2867938637&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4340413110&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=2745780928&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4237436730&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3117595977&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=2705857219&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=2833569262&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3990651975&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4891402763&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4979823187&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3082012090&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3939967914&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3043329989&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=2226002854&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4630847869&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=2715783426&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3349021196&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=1897024567&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=3588442231&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4307099371&w=60&h=60",
    "rbxthumb://type=AvatarHeadShot&id=4998352558&w=60&h=60"
}
UserImages.InUse = {}

function UserImages.GetImage(userId: number)
    local index = userId % #UserImages.Data + 1
    if UserImages.InUse[index] ~= nil then
        if UserImages.InUse[index] == userId then
            return UserImages.Data[index], index
        end

        return UserImages.GetImage(userId + 1)
    end

    UserImages.InUse[index] = userId
    return UserImages.Data[index], index
end

function UserImages.ReleaseImage(index: number)
    UserImages.InUse[index] = nil
end

Players.PlayerRemoving:Connect(function(player)
    local _,index = UserImages.GetImage(player.UserId)
    UserImages.ReleaseImage(index)
end)

return UserImages
