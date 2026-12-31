using HarmonyLib;
using System;
using System.Collections.Generic;
using System.Text;
using Vintagestory.API.Common;
using Vintagestory.GameContent;

namespace BarrelRework;

[HarmonyPatch(typeof(BlockEntityBarrel), "BlockEntityBarrel")]
public class BlockEntityBarrelPatch
{
}
