using Mutagen.Bethesda;
using Mutagen.Bethesda.Fallout4;
using Mutagen.Bethesda.Plugins;
using Noggog;

var outputArg = ArgsIndex("--output");
if (outputArg == null)
    throw new ArgumentException("--output is required");

var outputPath = Path.GetFullPath(outputArg);
Directory.CreateDirectory(Path.GetDirectoryName(outputPath)!);

var lockpickCount = 2;
var preWarMoneyCount = 15;
var multitoolGrant = 1;
var raw = ArgsIndex("--lockpick");
if (raw != null && int.TryParse(raw, out var lp) && lp >= 0)
    lockpickCount = lp;
raw = ArgsIndex("--prewarmoney");
if (raw != null && int.TryParse(raw, out var pm) && pm >= 0)
    preWarMoneyCount = pm;
raw = ArgsIndex("--multitool");
if (raw != null && int.TryParse(raw, out var mt) && mt >= 0)
    multitoolGrant = mt > 0 ? 1 : 0;

var modKey = ModKey.FromFileName("StarterLockpicks.esp");
var mod = new Fallout4Mod(modKey, Fallout4Release.Fallout4);
mod.ModHeader.Author = "Fo4Mods";
mod.ModHeader.Description = "Configurable starter personal effects at new-game start.";

var master = ModKey.FromFileName("Fallout4.esm");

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

AddMultitoolWeapon(mod, modKey, master);

var multitoolGlobal = mod.Globals.AddNewFloat("SL_MultitoolGrant");
multitoolGlobal.Data = multitoolGrant;

mod.WriteToBinary(outputPath);
Console.WriteLine($"Wrote {outputPath} (lockpick={lockpickCount}, preWarMoney={preWarMoneyCount}, multitool={multitoolGrant})");

static void AddMultitoolWeapon(Fallout4Mod mod, ModKey modKey, ModKey master)
{
    static FormKey V(ModKey m, uint id) => new(m, id);

    const uint switchbladeId = 0x000FDC81;
    var weapon = new Weapon(new FormKey(modKey, 0x803))
    {
        EditorID = "SL_Multitool",
        Name = "Army Multitool",
        Description = "Fold-out blade and drivers from Nate's bug-out bag. Weaker than a proper fighting knife.",
        BaseDamage = 7,
        MeleeSpeed = Weapon.MeleeSpeeds.Fast,
        AnimationType = Weapon.AnimationTypes.OneHandDagger,
        Value = 28,
        Weight = 1.1f,
        Destructible = new Destructible
        {
            Components = new ExtendedList<ComponentItem>
            {
                new ComponentItem { Component = V(master, 0x000731A4), Count = 2 },
                new ComponentItem { Component = V(master, 0x00069081), Count = 2 },
                new ComponentItem { Component = V(master, 0x0006907E), Count = 1 },
                new ComponentItem { Component = V(master, 0x0006907A), Count = 1 },
            },
        },
    };
    weapon.Template.SetTo(V(master, switchbladeId));
    mod.Weapons.Add(weapon);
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