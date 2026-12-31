using HarmonyLib;
using Vintagestory.API.Client;
using Vintagestory.API.Common;

namespace BarrelRework;

public class BarrelRework : ModSystem
{
    public const string HarmonyID = Constants.HarmonyID;
    private Harmony? harmony;

    public override void StartClientSide(ICoreClientAPI api)
    {
        harmony = new Harmony(HarmonyID);
        harmony.UnpatchAll(HarmonyID);

        try
        {
            harmony.PatchAll(typeof(BarrelRework).Assembly);
        }
        catch
        {
            harmony.UnpatchAll(HarmonyID);
            harmony = null;
            throw;
        }
    }

    public override void Dispose()
    {
        try
        {
            harmony?.UnpatchAll(HarmonyID);
        }
        finally
        {
            harmony = null;
            base.Dispose();
        }
    }
}
