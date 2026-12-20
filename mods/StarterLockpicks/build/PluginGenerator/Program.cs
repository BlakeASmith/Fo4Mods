using Mutagen.Bethesda;
using Mutagen.Bethesda.Fallout4;
using Mutagen.Bethesda.Plugins;

var outputArg = ArgsIndex("--output");
if (outputArg == null)
    throw new ArgumentException("--output is required");

var outputPath = Path.GetFullPath(outputArg);
Directory.CreateDirectory(Path.GetDirectoryName(outputPath)!);

var lockpickCount = 2;
var preWarMoneyCount = 15;
var raw = ArgsIndex("--lockpick");
if (raw != null && int.TryParse(raw, out var lp) && lp >= 0)
    lockpickCount = lp;
raw = ArgsIndex("--prewarmoney");
if (raw != null && int.TryParse(raw, out var pm) && pm >= 0)
    preWarMoneyCount = pm;

var mod = new Fallout4Mod(ModKey.FromFileName("StarterLockpicks.esp"), Fallout4Release.Fallout4);
mod.ModHeader.Author = "Fo4Mods";
mod.ModHeader.Description = "Configurable starter personal effects at new-game start.";

var lockpickGlobal = mod.Globals.AddNewFloat("SL_LockpickCount");
lockpickGlobal.Data = lockpickCount;

var preWarMoneyGlobal = mod.Globals.AddNewFloat("SL_PreWarMoneyCount");
preWarMoneyGlobal.Data = preWarMoneyCount;

var quest = mod.Quests.AddNew("SL_MainQuest");
quest.Name = "Starter Lockpicks";
quest.Data = new QuestData { Flags = Quest.Flag.StartGameEnabled };
quest.VirtualMachineAdapter = new QuestAdapter
{
    Scripts = { new ScriptEntry { Name = "SL_MainQuest" } }
};

mod.WriteToBinary(outputPath);
Console.WriteLine($"Wrote {outputPath} (lockpick={lockpickCount}, preWarMoney={preWarMoneyCount})");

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