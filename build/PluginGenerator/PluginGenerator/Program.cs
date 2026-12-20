using Mutagen.Bethesda;
using Mutagen.Bethesda.Fallout4;
using Mutagen.Bethesda.Plugins;

var outputArg = ArgsIndex("--output");
var outputPath = outputArg != null
    ? Path.GetFullPath(outputArg)
    : Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "mods", "EyebotHauler", "dist", "EyebotHauler.esp"));

Directory.CreateDirectory(Path.GetDirectoryName(outputPath)!);

var mod = new Fallout4Mod(ModKey.FromFileName("EyebotHauler.esp"), Fallout4Release.Fallout4);
mod.ModHeader.Author = "Fo4Mods";
mod.ModHeader.Description = "Standalone Eyebot pack-mule companion.";

var master = ModKey.FromFileName("Fallout4.esm");
FormKey Vanilla(uint id) => new(master, id);

var controlMgef = mod.MagicEffects.AddNew("EH_ControlUseME");
controlMgef.Name = "Eyebot Hauler Remote Use";
controlMgef.Flags = MagicEffect.Flag.NoDeathDispel | MagicEffect.Flag.NoDuration;
controlMgef.CastType = CastType.ConstantEffect;
controlMgef.TargetType = TargetType.Self;
if (controlMgef.Archetype is MagicEffectArchetype controlArch)
    controlArch.Type = MagicEffectArchetype.Type.Script;
controlMgef.VirtualMachineAdapter = new VirtualMachineAdapter
{
    Scripts = { new ScriptEntry { Name = "EH_ControlUseEffect" } }
};

var controlAid = mod.Ingestibles.AddNew("EH_ControlRemote");
controlAid.Name = "Eyebot Hauler Remote";
var controlUse = new Effect { Data = new EffectData() };
controlUse.BaseEffect.SetTo(controlMgef);
controlAid.Effects.Add(controlUse);

var eyebot = mod.Npcs.AddNew("EH_HaulerEyebot");
eyebot.Name = "Pack Hauler";
eyebot.Race.SetTo(Vanilla(0x000A563A));
eyebot.Class.SetTo(Vanilla(0x00023746));
eyebot.Flags |= Npc.Flag.Essential | Npc.Flag.Unique;
eyebot.VirtualMachineAdapter = new VirtualMachineAdapter
{
    Scripts = { new ScriptEntry { Name = "EH_HaulerActor" } }
};

var quest = mod.Quests.AddNew("EH_MainQuest");
quest.Name = "Eyebot Hauler";
quest.Data = new QuestData { Flags = Quest.Flag.StartGameEnabled };
quest.VirtualMachineAdapter = new QuestAdapter
{
    Scripts = { new ScriptEntry { Name = "EH_MainQuest" } }
};

mod.Activators.AddNew("EH_WaitMarker").Name = "Hauler wait marker";

mod.Messages.AddNew("EH_MsgHolotapeRoot").Description = "Legacy holotape root.";
mod.Messages.AddNew("EH_MsgDropStarted").Description = "The hauler is en route to unload at this workshop.";
mod.Messages.AddNew("EH_MsgRecallStarted").Description = "Legacy.";
mod.Messages.AddNew("EH_MsgNoHauler").Description = "No hauler is available.";
mod.Messages.AddNew("EH_MsgRoot").Description = "Hauler command root.";
mod.Messages.AddNew("EH_MsgSendTo").Description = "Send hauler to:";
mod.Messages.AddNew("EH_MsgTravelBusy").Description = "The hauler is already traveling.";
mod.Messages.AddNew("EH_MsgAddedLocation").Description = "Marked this spot as a hauler wait point.";

mod.Packages.AddNew("EH_PackFollow");
mod.Packages.AddNew("EH_PackTravelWorkshop");
mod.Packages.AddNew("EH_PackWait");

mod.WriteToBinary(outputPath);
Console.WriteLine($"Wrote {outputPath}");

static string? ArgsIndex(string flag)
{
    var args = Environment.GetCommandLineArgs();
    for (var i = 0; i < args.Length - 1; i++)
    {
        if (args[i].Equals(flag, StringComparison.OrdinalIgnoreCase))
            return args[i + 1];
    }
    return null;
}