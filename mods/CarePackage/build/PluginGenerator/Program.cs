using Mutagen.Bethesda;
using Mutagen.Bethesda.Fallout4;
using Mutagen.Bethesda.Plugins;

var outputArg = ArgsIndex("--output");
if (outputArg == null)
    throw new ArgumentException("--output is required");

var outputPath = Path.GetFullPath(outputArg);
Directory.CreateDirectory(Path.GetDirectoryName(outputPath)!);

var lockpickCount = 2;
var raw = ArgsIndex("--lockpick");
if (raw != null && int.TryParse(raw, out var n) && n >= 0)
    lockpickCount = n;

var mod = new Fallout4Mod(ModKey.FromFileName("CarePackage.esp"), Fallout4Release.Fallout4);
mod.ModHeader.Author = "Fo4Mods";
mod.ModHeader.Description = "Configurable starter inventory care package.";

var lockpickGlobal = mod.Globals.AddNewFloat("CP_LockpickCount");
lockpickGlobal.Data = lockpickCount;

var quest = mod.Quests.AddNew("CP_MainQuest");
quest.Name = "Starter Care Package";
quest.StartGameEnabled = true;
quest.VirtualMachineAdapter = new QuestAdapter
{
    Scripts = { new ScriptEntry { Name = "CP_MainQuest" } }
};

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