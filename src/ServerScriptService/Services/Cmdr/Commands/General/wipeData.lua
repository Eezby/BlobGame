return {
    Name = script.Name;
    Aliases = {};
    Description = "Wipe a player's data";
    Group = script.Parent.Name;
    Args = {
        {
            Type = "players";
            Name = "player";
            Description = "Player(s) to wipe data for";
        },
    };
}