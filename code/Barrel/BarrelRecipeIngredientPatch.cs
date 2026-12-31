using HarmonyLib;
using System;
using System.Collections.Generic;
using System.Text;
using Vintagestory.GameContent;

namespace BarrelRework;


[HarmonyPatch(typeof(BarrelRecipeIngredient), "BarrelRecipeIngredient")]
public class BarrelRecipeIngredientPatch
{
}
