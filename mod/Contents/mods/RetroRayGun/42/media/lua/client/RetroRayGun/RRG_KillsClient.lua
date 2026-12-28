-- Retro Ray Gun 0.5.4 : chez le joueur, son nombre de zombies tués envoyé par le serveur après un tir mortel du rayon
-- (RRG.sendKills, shared/RetroRayGun/RRG_Effect.lua). Le jeu du joueur ne compte que les zombies qu'il tue lui-même ;
-- ceux-là, c'est le serveur qui les tue. Sans cet envoi, l'écran du personnage (« Zombies tués ») ne les voyait qu'à
-- la reconnexion. Le compte ne baisse jamais.

RetroRayGun = RetroRayGun or {}   -- shared/ est chargé avant client/ : RRG_Effect.lua a déjà rempli la table

local function onServerCommand(module, command, args)
    if module ~= "RetroRayGun" or command ~= RetroRayGun.CMD_KILLS or type(args) ~= "table" then return end
    RetroRayGun.receiveKills(RetroRayGun.localPlayer(args.onlineID), args)
end
Events.OnServerCommand.Add(onServerCommand)
