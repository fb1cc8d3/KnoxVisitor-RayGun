-- Retro Ray Gun : quel pistolet la recette d'assemblage accepte (0.5.7).
--
-- La recette prend le premier pistolet de l'inventaire et le détruit : balles, chargeur et accessoires partaient avec lui,
-- sans avertissement, même quand un pistolet vide attendait à côté. Elle ne prend plus qu'un pistolet déchargé et nu. Le
-- jeu appelle cette fonction (OnTest, RRG_Recipes.txt) pour chaque objet que la recette pourrait prendre, chez le joueur
-- comme sur le serveur.

RetroRayGun = RetroRayGun or {}

function RetroRayGun.emptyGun(item, _character)
    if item == nil or not instanceof(item, "HandWeapon") or not item:isRanged() then return true end
    return item:getCurrentAmmoCount() == 0 and not item:isRoundChambered() and not item:isContainsClip()
        and item:getAllWeaponParts():isEmpty()
end
