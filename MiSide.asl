state("MiSideFull")
{
}

startup
{
    Assembly.Load(File.ReadAllBytes("Components/uhara10")).CreateInstance("Main");
    vars.Uhara.AlertLoadless();

    // Start
    vars.Loading = false;
    vars.CurrentScene = "null";
    vars.Split = "null";

    // Full Settings
    settings.Add("Splits", true, "Splits");
    settings.CurrentDefaultParent = "Splits";
        settings.Add("Prologue", true, "Prologue"); 
        settings.Add("InsideTheGame", true, "I'm Inside The Game");
        settings.Add("TogetherAtLast", true, "Together At Last");
        settings.Add("ThingsGetWeird", true, "Things Get Weird");
        settings.Add("TheBasement", true, "The Basement");
        settings.Add("BeyondTheWorld", true, "Beyond The World");
        settings.Add("Cappie", true, "Cappie");
        settings.Add("TheLoop", true, "The Loop");
        settings.Add("ChibiMita", true, "Chibi Mita");
        settings.Add("DummiesAndForgottenPuzzles", true, "Dummies And Forgotten Puzzles");
        settings.Add("Ghostly", true, "Ghostly");
        settings.Add("SheJustWantsToSleep", true, "She Just Wants To Sleep"); 
        settings.Add("Novels", true, "Novels");
        settings.Add("ReadingBooks", true, "Reading Books, Destroying Glitches");
        settings.Add("RunAndHide!", true, "RUN AND HIDE!");
        settings.Add("OldVersion", true, "Old Version");
        settings.Add("BeingCandid", true, "Being Candid");
        settings.Add("TheRealWorld", true, "The Real World?");       
        settings.Add("Reboot", true, "Reboot");
    settings.CurrentDefaultParent = null;

    settings.Add("Endings", true, "Endings");
    settings.CurrentDefaultParent = "Endings";
        settings.Add("MainEnding", true, "Main Ending");
        settings.Add("SafeEnding", true, "Safe Ending");
        settings.Add("StayEnding", true, "Stay Ending");
    settings.CurrentDefaultParent = null;
}

init
{
    var Instance = vars.Uhara.CreateTool("Unity", "IL2CPP", "Instance");
    var JitSave = vars.Uhara.CreateTool("Unity", "IL2CPP", "JitSave");
    JitSave.SetOuter("Assembly-CSharp", "");

    //ScenePath
    var unityPlayer = modules.First(m => m.ModuleName == "UnityPlayer.dll");
    IntPtr sceneManagerAddress = unityPlayer.BaseAddress + 0x1B33FF0;
    vars.watchers = new MemoryWatcherList {
        new StringWatcher(new DeepPointer(sceneManagerAddress, 0x48, 0x10, 0x0), 256) { Name = "scenePath" }
    };

    //Strip the path
    vars.GetScene = (Func<string>)(() => {
        string path = vars.watchers["scenePath"].Current;
        if (string.IsNullOrEmpty(path)) return path;
        string name = path.Substring(path.LastIndexOf('/') + 1);
        name = name.Substring(0, name.Length - 6);
        return name;
    });

    //AutoStart - New Game + IL
    Instance.Watch<bool>("NewGame", "Menu", "newGame");
    Instance.Watch<bool>("isPlaying", "GameController", "firstPersonPlay");

    var textAIHASTO_PTR = Instance.Get("World", "cutsceneStart", "scrpd", "0x10", "0x30", "0x30", "0x8", "0x70", "0x8", "0x30", "0x30", "0x8", "0x70", "0x10", "0x30", "0x56");
    vars.Resolver.Watch<bool>("AihastoActive", textAIHASTO_PTR.Base, textAIHASTO_PTR.Offsets);

    // Pain and Suffering
    var GoScene = JitSave.AddFlag("Scene_Load", "GoScene");
	vars.Resolver.Watch<ulong>("GoScene", GoScene);

    //Split Specific Split
        //The Basement
        Instance.Watch<bool>("isPaused", "GameController", "isPaused");

        //Beyond The World
        var BedroomPtr = Instance.Get("World", "0x10", "0x30", "0x30", "0x8","0x70", "0x18", "0x30", "0x30", "0x8", "0x70", "0x8","0x30", "0x30", "0x8", "0x70", "0x0", "0x30", "0x56");
        vars.Resolver.Watch<bool>("isBedroomActive", BedroomPtr.Base, BedroomPtr.Offsets);

        //Chibi Mita
		var ScarApplied = vars.Uhara.CodeHKFlag("48 85 C0 74 12 45 33 C0 8B D3 48 8B C8 48 83 C4 20 5B", "GameAssembly.dll");
		vars.Resolver.Watch<ulong>("ScarApplied", ScarApplied);

        //Dummies And Forgotten Puzzles
        var PictureMouseEventPtr = Instance.Get("Location11_InfinityArks", "0x10", "0x30", "0x30", "0x8", "0x70", "0x10", "0x30", "0x30", "0x8", "0x70", "0x0", "0x30", "0x30", "0x38", "0x28", "0x40");
        vars.Resolver.Watch<bool>("PictureZoom", PictureMouseEventPtr.Base, PictureMouseEventPtr.Offsets);   

        //Being Candid
        var Quest3Ptr = Instance.Get("Location14_Days", "0x10", "0x30", "0x56");
        vars.Resolver.Watch<bool>("isQuest3", Quest3Ptr.Base, Quest3Ptr.Offsets); 

        //Reboot
        var RebootSwitchAnimator = Instance.Get("CoreScreens", "0x10", "0x30", "0xB8", "0x90", "0x30", "0x30", "0x8", "0x70", "0x18", "0x30", "0x30", "0x38", "0x39");
        vars.Resolver.Watch<bool>("RebootSwitchAnimation", RebootSwitchAnimator.Base, RebootSwitchAnimator.Offsets);

        //Stay Ending
        var InterfacePtr = Instance.Get("Location4_Tamagotchi", "interfaceFinish", "0x10", "0x56");
        vars.Resolver.Watch<bool>("StayEndingTrigger", InterfacePtr.Base, InterfacePtr.Offsets);

        //Main Ending
        var SafeCutscenePtr = Instance.Get("Menu", "0x10", "0x30", "0x30", "0x8", "0x70", "0x0", "0x30", "0x30", "0x8", "0x70", "0x10", "0x30", "0x56");
        vars.Resolver.Watch<bool>("MainEndingTrigger", SafeCutscenePtr.Base, SafeCutscenePtr.Offsets);



    JitSave.ProcessQueue();
}

update
{
    vars.Uhara.Update(); 
    vars.watchers.UpdateAll(game);
    
    vars.OldScene = vars.CurrentScene;
    vars.CurrentScene = vars.GetScene();

    print("CurrentScene: " + vars.CurrentScene);
    print("GoScene: " + current.GoScene);
}

start
{
    if (current.AihastoActive  && !old.AihastoActive && current.NewGame) return true;
    if (!current.NewGame && current.isPlaying && !old.isPlaying) return true;
}

split
{
    if (vars.OldScene == "SceneLoading") return false; //Prevents splitting when loading into a chapter from main menu

    if (vars.CurrentScene == "Scene 2 - InGame" && vars.CurrentScene != vars.OldScene) return settings["Prologue"];
    if (vars.CurrentScene == "Scene 3 - WeTogether" && vars.CurrentScene != vars.OldScene) return settings["InsideTheGame"];
    if (vars.CurrentScene == "Scene 5 - StartHorror" && current.GoScene != old.GoScene) return settings["TogetherAtLast"];
    if (vars.CurrentScene == "Scene 6 - BasementFirst" && current.GoScene != old.GoScene) return settings["TheBasement"];
    if (vars.CurrentScene == "Scene 7 - Backrooms" && current.isBedroomActive && !old.isBedroomActive) return settings["BeyondTheWorld"];
    if (vars.CurrentScene == "Scene 7 - Backrooms" && current.GoScene != old.GoScene) return settings["Cappie"];
    if (vars.CurrentScene == "Scene 8 - ReRooms" && current.GoScene != old.GoScene) return settings["TheLoop"];
    if (vars.CurrentScene == "Scene 10 - ManekenWorld" && current.ScarApplied != old.ScarApplied) return settings["ChibiMita"];
    if (current.PictureZoom && !old.PictureZoom) return settings["DummiesAndForgottenPuzzles"];
    if (vars.CurrentScene == "Scene 11 - Backrooms" && current.GoScene != old.GoScene) return settings["Ghostly"];
    if (vars.CurrentScene == "Scene 18 - 2D" && vars.CurrentScene != vars.OldScene) return settings["SheJustWantsToSleep"];
    if (vars.CurrentScene == "Scene 19 - Glasses" && vars.CurrentScene != vars.OldScene) return settings["Novels"];
    if (vars.CurrentScene == "Scene 19 - Glasses" && current.GoScene != old.GoScene) return settings["ReadingBooks"];
    if (vars.CurrentScene == "Scene 20 - FightMita" && current.GoScene != old.GoScene) return settings["RunAndHide!"];
    if (vars.CurrentScene == "Scene 14 - MobilePlayer" && vars.CurrentScene != vars.OldScene) return settings["OldVersion"];
    if (vars.CurrentScene == "Scene 14 - MobilePlayer" && current.isQuest3 && !old.isQuest3) return settings["BeingCandid"];
    if (vars.CurrentScene == "Scene 15 - BasementAndDeath" && vars.CurrentScene != vars.OldScene) return settings["TheRealWorld"];
    if (current.RebootSwitchAnimation != old.RebootSwitchAnimation) return settings["Reboot"];
    if (current.MainEndingTrigger && !old.MainEndingTrigger) return settings["MainEnding"];
    if (current.StayEndingTrigger != old.StayEndingTrigger) return settings["StayEnding"];
    if (vars.CurrentScene == "SceneLoading" && vars.OldScene == "Scene 6 - BasementFirst" && !current.isPaused) return settings["SafeEnding"];
}

isLoading
{
    return (vars.CurrentScene == "SceneMenu" || vars.CurrentScene == "SceneLoading");
}