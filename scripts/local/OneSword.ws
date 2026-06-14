function SDE_ShouldSteelDamageEverything(): bool {
	var steelAll: bool = theGame.GetInGameConfigWrapper().GetVarValue('OneSword', 'SteelDamagesAll');
	
	if(steelAll) 
		return true; 
	else 
		return false;
}

function SDE_ShouldSilverDamageEverything(): bool {
	var silverAll: bool = theGame.GetInGameConfigWrapper().GetVarValue('OneSword', 'SilverDamagesAll');
	
	if(silverAll) 
		return true; 
	else 
		return false;
}

@replaceMethod function DamageHitsEssence(damageName : name) : bool
{
	switch(damageName)
	{
		case theGame.params.DAMAGE_NAME_PHYSICAL:
		case theGame.params.DAMAGE_NAME_SLASHING:
		case theGame.params.DAMAGE_NAME_PIERCING:
		case theGame.params.DAMAGE_NAME_BLUDGEONING:
			if (SDE_ShouldSteelDamageEverything())
			{
				return true;
			}
			return false;
		case theGame.params.DAMAGE_NAME_MORALE:
			return false;
		default :
			return true;
	}
}

@replaceMethod function DamageHitsVitality(damageName : name) : bool
{
	switch(damageName)
	{
		case theGame.params.DAMAGE_NAME_SILVER:
			if (SDE_ShouldSilverDamageEverything())
			{
				return true;
			}
			return false;
		case theGame.params.DAMAGE_NAME_MORALE:
			return false;
		default :
			return true;
	}
}

@wrapMethod(CR4Player) function CanApplyOilOnItem(oilId : SItemUniqueId, usedOnItem : SItemUniqueId) : bool
{
	var isSteelOil : bool = inv.ItemHasTag(oilId, theGame.params.TAG_STEEL_OIL);
	var isSilverOil : bool = inv.ItemHasTag(oilId, theGame.params.TAG_SILVER_OIL);
	var isAnySwordOil : bool = isSteelOil || isSilverOil;

	if ( isAnySwordOil )
	{
		if ( SDE_ShouldSteelDamageEverything() && inv.IsItemSteelSwordUsableByPlayer(usedOnItem) )
		{
			return true;
		}

		if ( SDE_ShouldSilverDamageEverything() && inv.IsItemSilverSwordUsableByPlayer(usedOnItem) )
		{
			return true;
		}
	}

	return wrappedMethod(oilId, usedOnItem);
}

@wrapMethod(W3GuiBaseInventoryComponent) function SetInventoryFlashObjectForItem( item : SItemUniqueId, out flashObject : CScriptedFlashObject) : void
{
	wrappedMethod(item, flashObject);

	if ( _inv.ItemHasTag(item, 'SilverOil') || _inv.ItemHasTag(item, 'SteelOil') )
	{
		if ( SDE_ShouldSteelDamageEverything() )
		{
			flashObject.SetMemberFlashBool( "isSteelOil", true );
		}
		if ( SDE_ShouldSilverDamageEverything() )
		{
			flashObject.SetMemberFlashBool( "isSilverOil", true );
		}
	}
}



