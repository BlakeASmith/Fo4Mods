using Mutagen.Bethesda;
using Mutagen.Bethesda.Fallout4;
using Mutagen.Bethesda.Plugins;

var modId = ArgsIndex("--mod") ?? "EyebotHauler";
var outputArg = ArgsIndex("--output");
var outputPath = outputArg != null
    ? Path.GetFullPath(outputArg)
    : Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "mods", modId, "dist", $"{modId}.esp"));

Directory.CreateDirectory(Path.GetDirectoryName(outputPath)!);

switch (modId)
{
    case "CarePackage":
        WriteCarePackage(outputPath, ParseLockpickCount());
        break;
    case "EyebotHauler":
        WriteEyebotHauler(outputPath);
        break;
    default:
        throw new ArgumentException($"Unknown --mod {modId}");
}

Console.WriteLine($"Wrote {outputPath}");

static int ParseLockpickCount()
{
    var raw = ArgsIndex("--lockpick");
    if (raw != null && int.TryParse(raw, out var n) && n >= 0)
        return n;
    return 2;
}

static void WriteCarePackage(string outputPath, int lockpickCount)
{
    var mod = new Fallout4Mod(ModKey.FromFileName("CarePackage.esp"), Fallout4Release.Fallout4);
    mod.ModHeader.Author = "Fo4Mods";
    mod.ModHeader.Description = "Configurable starter inventory care package.";

    var lockpickGlobal = mod.Globals.AddNewFloat("CP_LockpickCount");
    lockpickGlobal.Data = lockpickCount;

    var quest = mod.Quests.AddNew("CP_MainQuest");
    quest.Name = "Starter Care Package";
    quest.Flags |= Quest.Flag.StartGameEnabled;
    quest.VirtualMachineAdapter = new QuestAdapter
    {
        Scripts = { new ScriptEntry { Name = "CP_MainQuest" } }
    };

    mod.WriteToBinary(outputPath);
}

static void WriteEyebotHauler(string outputPath)
{
    var mod = new Fallout4Mod(ModKey.FromFileName("EyebotHauler.esp"), Fallout4Release.Fallout4);
    mod.ModHeader.Author = "Fo4Mods";
    mod.ModHeader.Description = "Standalone Eyebot pack-mule companion.";

    var master = ModKey.FromFileName("Fallout4.esm");
    FormKey Vanilla(uint id) => new(master, id);

    var holotape = mod.MiscItems.AddNew("EH_RecallHolotape");
    holotape.Name = "Eyebot Hauler Control";
    holotape.Value = 0;
    holotape.Weight = 0.1f;
    holotape.VirtualMachineAdapter = new VirtualMachineAdapter
    {
        Scripts = { new ScriptEntry { Name = "EH_Holotape" } }
    };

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
    quest.VirtualMachineAdapter = new QuestAdapter
    {
        Scripts = { new ScriptEntry { Name = "EH_MainQuest" } }
    };

    mod.Messages.AddNew("EH_MsgHolotapeRoot").Description = "Eyebot Hauler holotape.";
    mod.Messages.AddNew("EH_MsgDropStarted").Description = "Drop started.";
    mod.Messages.AddNew("EH_MsgRecallStarted").Description = "Recall started.";
    mod.Messages.AddNew("EH_MsgNoHauler").Description = "No hauler.";

    mod.Packages.AddNew("EH_PackFollow");
    mod.Packages.AddNew("EH_PackTravelWorkshop");
    mod.Packages.AddNew("EH_PackWait");

    mod.WriteToBinary(outputPath);
}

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