-- Retro Ray Gun : la cartouchière du jeu accepte les cellules d'énergie.
--
-- Le jeu y laisse entrer les objets qui portent l'étiquette base:ammo. Les cellules ne la portent plus (0.5.7) : la recette
-- du jeu qui tire de la poudre à canon des munitions les détruisait. Le jeu cherche la fonction par son nom, chez le
-- joueur comme sur le serveur (tous deux lisent lua/server).

require "Items/AcceptItemFunction"

local gameAccepts = AcceptItemFunction.AmmoStrap_Bullets

function AcceptItemFunction.AmmoStrap_Bullets(container, item)
    return item:getFullType() == "RetroRayGun.EnergyCell" or gameAccepts(container, item)
end
