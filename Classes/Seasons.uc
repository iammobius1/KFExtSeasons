// Stock-client seasonal collections, independent of the native seasonal plugin.
class Seasons extends Mutator config(KFExtSeasons);

var config string Mode, FixedSkin, WaveAnnouncement;
var config bool bNormal, bSummer, bHalloween, bChristmas, bAvoidRepeat;
var config int NormalWeight, SummerWeight, HalloweenWeight, ChristmasWeight;
var config string SummerDates, HalloweenDates, ChristmasDates, MapRules, MapFallback;
var int Weights[4], MixedFallback;
var class<KFMonster> Variants[40];
var bool Mixing, HavePack;
var int PackWave, PackCycle, PackRemaining;
var bool PackSpecial;
var int MixedRefreshes;
var KFGameType Game;
var int AppliedWave, ActiveSeason, ApplyCount;
var string AppliedConfig;
var bool Managed, WarnedUnsupported;
var bool bWaveAnnouncementPending;

static function FillPlayInfo(PlayInfo PI)
{
    Super.FillPlayInfo(PI);
    PI.AddSetting("Seasonal zeds","Mode","Skin selection",0,0,"Select","Server;Use server setting;Fixed;Fixed season;RandomWave;Random season each wave;Mixed;Mixed skins;Date;System date;Map;Map assignment");
    PI.AddSetting("Seasonal zeds","FixedSkin","Fixed / fallback season",0,1,"Select","Normal;Normal;Summer;Summer;Halloween;Halloween;Christmas;Christmas");
    PI.AddSetting("Seasonal zeds","bNormal","Include normal",0,2,"Check");
    PI.AddSetting("Seasonal zeds","bSummer","Include Summer",0,3,"Check");
    PI.AddSetting("Seasonal zeds","bHalloween","Include Halloween",0,4,"Check");
    PI.AddSetting("Seasonal zeds","bChristmas","Include Christmas",0,5,"Check");
    PI.AddSetting("Seasonal zeds","bAvoidRepeat","Avoid consecutive repeats",0,6,"Check");
    PI.AddSetting("Seasonal zeds","WaveAnnouncement","Wave skin announcement",0,16,"Select","Off;Off;Chat;Chat;HUD;HUD notice");
    PI.AddSetting("Seasonal zeds","NormalWeight","Mixed: normal weight",0,7,"Text","6;0:10000");
    PI.AddSetting("Seasonal zeds","SummerWeight","Mixed: Summer weight",0,8,"Text","6;0:10000");
    PI.AddSetting("Seasonal zeds","HalloweenWeight","Mixed: Halloween weight",0,9,"Text","6;0:10000");
    PI.AddSetting("Seasonal zeds","ChristmasWeight","Mixed: Christmas weight",0,10,"Text","6;0:10000");
    PI.AddSetting("Seasonal zeds","SummerDates","Summer date ranges",0,11,"Text","256");
    PI.AddSetting("Seasonal zeds","HalloweenDates","Halloween date ranges",0,12,"Text","256");
    PI.AddSetting("Seasonal zeds","ChristmasDates","Christmas date ranges",0,13,"Text","256");
    PI.AddSetting("Seasonal zeds","MapRules","Map assignments",0,14,"Text","2048");
    PI.AddSetting("Seasonal zeds","MapFallback","Unmatched map",0,15,"Select","Fixed;Fixed season;Date;System date;Mixed;Mixed skins;RandomWave;Random season each wave;Server;Use server setting");
}

static event string GetDescriptionText(string PropName)
{
    switch(PropName)
    {
        case "Mode": return "After saving, changes apply at the next safe lobby/trader boundary. Fixed and RandomWave select one season per wave. Mixed weights individual stock spawn slots. Date uses server calendar ranges. Map uses ordered map assignments. Existing enemies are unchanged. Standard survival only.";
        case "FixedSkin": return "Used in Fixed mode and as the fallback if the random pool is empty. Applies at the next safe lobby/trader boundary after saving; no server restart or map change required.";
        case "bNormal":
        case "bSummer":
        case "bHalloween":
        case "bChristmas": return "Include this stock appearance in the random-per-wave pool. Choices have equal probability. Pool changes apply at the next safe lobby/trader boundary after saving. An empty pool uses the fixed/fallback season.";
        case "bAvoidRepeat": return "Exclude the current season from the next random choice when another allowed season exists. A one-season pool necessarily repeats. Applies at the next safe lobby/trader boundary after saving.";
        case "WaveAnnouncement": return "After saving, the next random-season wave announces its skin when combat starts. Chat uses the text feed. HUD notice uses a fading gameplay message. Includes map rules that choose a random season. Off by default.";
        case "NormalWeight":
        case "SummerWeight":
        case "HalloweenWeight":
        case "ChristmasWeight": return "Mixed skins only. Relative weight, 0 disables this season. 1:1:2:0 means 25%,25%,50%,0% probabilities, not exact quotas. All zero uses the fixed season. RandomWave checkboxes do not affect these weights. After saving, applies at the next safe lobby/trader boundary.";
        case "SummerDates":
        case "HalloweenDates":
        case "ChristmasDates": return "Inclusive MMDD-MMDD ranges separated by commas, e.g. 1201-0106 crosses New Year. Empty disables; invalid ranges are ignored. Server-local calendar, not player time. Overlaps prefer Christmas, Halloween, then Summer; no match uses fixed season. After saving, applies at the next safe lobby/trader boundary.";
        case "MapRules": return "Ordered pattern=choice entries separated by semicolons. Case-insensitive map filename without .rom; * matches any text. First valid match wins. Choices: Normal, Summer, Halloween, Christmas, Mixed, Date, RandomWave, Server. Example: KF-Ice*=Christmas;KF-AbusementPark=Summer. After saving, applies at the next safe lobby/trader boundary.";
        case "MapFallback": return "Used in Map mode when no valid rule matches. Date allows map-specific overrides with a calendar fallback. Fixed uses the fixed season. After saving, applies at the next safe lobby/trader boundary.";
    }
    return Super.GetDescriptionText(PropName);
}

event PostBeginPlay()
{
    Super.PostBeginPlay();
    Game=KFGameType(Level.Game);
    AppliedWave=-999; ActiveSeason=-1;
    CacheVariants();
    SetTimer(0.1,true);
}

function int FixedIndex()
{
    if(default.FixedSkin~="Summer") return 1;
    if(default.FixedSkin~="Halloween") return 2;
    if(default.FixedSkin~="Christmas") return 3;
    return 0;
}

function string ConfigKey()
{
    return default.Mode $ ":" $ default.FixedSkin $ ":" $ default.bNormal $ default.bSummer $
        default.bHalloween $ default.bChristmas $ default.bAvoidRepeat $ ":" $
        default.NormalWeight $ ":" $ default.SummerWeight $ ":" $ default.HalloweenWeight $ ":" $ default.ChristmasWeight $
        ":" $ default.SummerDates $ ":" $ default.HalloweenDates $ ":" $ default.ChristmasDates $
        ":" $ default.MapRules $ ":" $ default.MapFallback $ ":" $ Level.Month $ ":" $ Level.Day;
}

function int PickRandom()
{
    local int Pool[4], Count, I, Choice;
    if(default.bNormal) { Pool[Count]=0; Count++; }
    if(default.bSummer) { Pool[Count]=1; Count++; }
    if(default.bHalloween) { Pool[Count]=2; Count++; }
    if(default.bChristmas) { Pool[Count]=3; Count++; }
    if(Count==0) return FixedIndex();
    if(default.bAvoidRepeat && Count>1)
        for(I=0;I<Count;I++)
            if(Pool[I]==ActiveSeason) { Count--; Pool[I]=Pool[Count]; break; }
    Choice=Rand(Count);
    return Pool[Choice];
}

static function string Trim(string S)
{
    while(Left(S,1)==" ") S=Mid(S,1);
    while(Right(S,1)==" ") S=Left(S,Len(S)-1);
    return S;
}

static function bool PatternMatches(string Pattern,string Value)
{
    local int P,V,Star,Retry;
    Pattern=Caps(Trim(Pattern)); Value=Caps(Value); Star=-1;
    while(V<Len(Value))
    {
        if(P<Len(Pattern) && Mid(Pattern,P,1)==Mid(Value,V,1)) { P++; V++; }
        else if(Mid(Pattern,P,1)=="*") { Star=P; P++; Retry=V; }
        else if(Star>=0) { P=Star+1; Retry++; V=Retry; }
        else return false;
    }
    while(Mid(Pattern,P,1)=="*") P++;
    return P==Len(Pattern);
}

static function int DateNumber(string S)
{
    local int I,M,D,Limit;
    S=Trim(S);
    if(Len(S)!=4) return 0;
    for(I=0;I<4;I++) if(InStr("0123456789",Mid(S,I,1))<0) return 0;
    M=int(Left(S,2)); D=int(Right(S,2)); Limit=31;
    if(M==4 || M==6 || M==9 || M==11) Limit=30;
    if(M==2) Limit=29;
    if(M<1 || M>12 || D<1 || D>Limit) return 0;
    return M*100+D;
}

static function bool InDates(string Ranges,int Today)
{
    local string Entry,Rest,A,B;
    local int First,Last;
    while(Ranges!="")
    {
        if(Divide(Ranges,",",Entry,Rest)) Ranges=Rest;
        else { Entry=Ranges; Ranges=""; }
        if(!Divide(Entry,"-",A,B)) continue;
        First=DateNumber(A); Last=DateNumber(B);
        if(First==0 || Last==0) continue;
        if(First<=Last && Today>=First && Today<=Last) return true;
        if(First>Last && (Today>=First || Today<=Last)) return true;
    }
    return false;
}

function int DateChoice(int Month,int Day)
{
    local int Today;
    if(Month<1 || Month>12 || Day<1 || Day>31) return FixedIndex();
    Today=Month*100+Day;
    if(InDates(default.ChristmasDates,Today)) return 3;
    if(InDates(default.HalloweenDates,Today)) return 2;
    if(InDates(default.SummerDates,Today)) return 1;
    return FixedIndex();
}

static function bool ValidChoice(string S)
{
    return S~="Normal" || S~="Summer" || S~="Halloween" || S~="Christmas" ||
        S~="Fixed" || S~="Date" || S~="Mixed" || S~="RandomWave" || S~="Server";
}

function string MapChoice(string MapName)
{
    local string Rules,Entry,Rest,Pattern,Choice;
    Rules=default.MapRules;
    while(Rules!="")
    {
        if(Divide(Rules,";",Entry,Rest)) Rules=Rest;
        else { Entry=Rules; Rules=""; }
        if(!Divide(Entry,"=",Pattern,Choice)) continue;
        Choice=Trim(Choice);
        if(ValidChoice(Choice) && PatternMatches(Pattern,MapName)) return Choice;
    }
    return default.MapFallback;
}

function CacheVariants()
{
    local int S,I;
    local class<KFMonstersCollection> C;
    if(Game==None) return;
    for(S=0;S<4 && S<Game.SpecialEventMonsterCollections.Length;S++)
    {
        C=Game.SpecialEventMonsterCollections[S];
        if(C==None) continue;
        for(I=0;I<9 && I<C.default.MonsterClasses.Length;I++)
            Variants[S*10+I]=class<KFMonster>(DynamicLoadObject(C.default.MonsterClasses[I].MClassName,class'Class',true));
        Variants[S*10+9]=class<KFMonster>(DynamicLoadObject(C.default.EndGameBossClass,class'Class',true));
    }
}

function int PickWeighted()
{
    local int I,Total,Roll;
    for(I=0;I<4;I++) Total+=Weights[I];
    if(Total==0) return MixedFallback;
    Roll=Rand(Total);
    for(I=0;I<4;I++) { if(Roll<Weights[I]) return I; Roll-=Weights[I]; }
    return FixedIndex();
}

function class<KFMonster> MixedClass(class<KFMonster> Source)
{
    local int I,S;
    if(Source==None) return Source;
    for(I=0;I<40;I++)
        if(Variants[I]==Source)
        {
            S=PickWeighted();
            if(Variants[S*10+(I%10)]!=None) return Variants[S*10+(I%10)];
            return Source;
        }
    // Unknown/custom subclasses retain their gameplay and appearance.
    return Source;
}

function string MixedName(string Source)
{
    local int I;
    for(I=0;I<40;I++)
        if(Variants[I]!=None && string(Variants[I])~=Source) return string(MixedClass(Variants[I]));
    return Source;
}

function RefreshMixedTables()
{
    local int I,J;
    for(I=0;I<Game.InitSquads.Length;I++)
        for(J=0;J<Game.InitSquads[I].MSquad.Length;J++)
            Game.InitSquads[I].MSquad[J]=MixedClass(Game.InitSquads[I].MSquad[J]);
    class'MixedCollection'.static.RandomizeSpecials(Self);
    Game.FallbackMonster=MixedClass(class<KFMonster>(Game.FallbackMonster));
    MixedRefreshes++;
}

function bool CheckReplacement(Actor Other,out byte bSuperRelevant)
{
    local int I;
    local bool InSquad;
    if(!Mixing || Game==None || KFMonster(Other)==None) return true;
    for(I=0;I<Game.NextSpawnSquad.Length;I++) if(Game.NextSpawnSquad[I]==Other.Class) InSquad=true;
    if(!InSquad) return true;
    if(!HavePack || PackWave!=Game.WaveNum || PackCycle!=Game.SpecialListCounter ||
        PackRemaining!=Game.SquadsToUse.Length || PackSpecial!=Game.bUsedSpecialSquad)
    {
        HavePack=true; PackWave=Game.WaveNum; PackCycle=Game.SpecialListCounter;
        PackRemaining=Game.SquadsToUse.Length; PackSpecial=Game.bUsedSpecialSquad;
        // SpawnInHere already holds the current squad. Refresh only future
        // templates, never its pending queue, actors, counts or difficulty.
        RefreshMixedTables();
    }
    return true;
}

function bool ApplySeason(int Choice)
{
    local class<KFMonstersCollection> Collection;
    local class<Monster> Fallback;
    if(Choice<0 || Choice>=Game.SpecialEventMonsterCollections.Length) return false;
    Collection=Game.SpecialEventMonsterCollections[Choice];
    if(Collection==None) return false;
    Fallback=class<Monster>(DynamicLoadObject(Collection.default.FallbackMonsterClass,class'Class',true));
    if(Fallback==None) return false;
    // Preserve the user's stock SpecialEventType config/default. Only the active
    // collection is managed; returning to Server mode reads that stock default.
    Game.MonsterCollection=Collection;
    Game.FallbackMonster=Fallback;
    Game.NextSpawnSquad.Length=0;
    Game.InitSquads.Length=0;
    Game.SquadsToUse.Length=0;
    Game.LastZVol=None;
    Game.PrepareSpecialSquads();
    Game.LoadUpMonsterList();
    ActiveSeason=Choice; ApplyCount++;
    Log("KFEXT_SEASONS wave=" $ (Game.WaveNum+1) $ " season=" $ Choice $ " collection=" $ Collection);
    return true;
}

function bool ApplyMixed()
{
    if(!ApplySeason(0)) return false;
    Weights[0]=Clamp(default.NormalWeight,0,10000);
    Weights[1]=Clamp(default.SummerWeight,0,10000);
    Weights[2]=Clamp(default.HalloweenWeight,0,10000);
    Weights[3]=Clamp(default.ChristmasWeight,0,10000);
    MixedFallback=FixedIndex();
    class'MixedCollection'.static.ResetFrom(Game.MonsterCollection);
    Game.MonsterCollection=class'MixedCollection';
    Game.PrepareSpecialSquads();
    class'MixedCollection'.static.Flatten();
    class'MixedCollection'.default.EndGameBossClass=string(MixedClass(Variants[9]));
    RefreshMixedTables();
    Mixing=true; HavePack=false; ActiveSeason=-2;
    return true;
}

function AnnounceWaveSkin()
{
    local name MessageType;
    local string Skin, Message;
    local Controller C;
    local PlayerController Recipient;

    if(default.WaveAnnouncement~="Chat") MessageType='Event';
    else if(default.WaveAnnouncement~="HUD") MessageType='CriticalEvent';
    else return;

    switch(ActiveSeason)
    {
        case 0: Skin="Normal"; break;
        case 1: Skin="Summer"; break;
        case 2: Skin="Halloween"; break;
        case 3: Skin="Christmas"; break;
        default: return;
    }
    if(Game.bWaveBossInProgress)
        Message="Boss wave - " $ Skin $ " Patriarch";
    else
        Message="Wave " $ (Game.WaveNum+1) $ " - " $ Skin $ " zeds";

    // A server event has no speaking player. Include spectators and let each
    // recipient's normal broadcast filters and stock HUD handle the message.
    for(C=Level.ControllerList; C!=None; C=C.NextController)
    {
        Recipient=PlayerController(C);
        if(Recipient!=None)
            Game.BroadcastHandler.BroadcastText(None,Recipient,Message,MessageType);
    }
}

event Timer()
{
    local string Key,Selection,MapName,Unused;
    local int Choice, I;
    if(Game==None || Game.bGameEnded) return;
    if(Game.IsA('KFStoryGameInfo') || Game.KFGameLength==3 || Game.SpecialSquads.Length>0)
    {
        if(!WarnedUnsupported) Log("KFEXT_SEASONS inactive: objective/custom game length or explicit special squads");
        WarnedUnsupported=true;
        return;
    }
    // Never change the spawn tables mid-wave, including a boss fight.
    if(Game.bWaveInProgress || Game.bWaveBossInProgress)
    {
        if(bWaveAnnouncementPending)
        {
            bWaveAnnouncementPending=false;
            if(AppliedWave==Game.WaveNum) AnnounceWaveSkin();
        }
        return;
    }
    if(Game.NumMonsters>0) return;
    Key=ConfigKey();
    if(AppliedWave==Game.WaveNum && AppliedConfig==Key) return;
    bWaveAnnouncementPending=false;
    if(ActiveSeason<0)
        for(I=0;I<Game.SpecialEventMonsterCollections.Length;I++)
            if(Game.MonsterCollection==Game.SpecialEventMonsterCollections[I]) ActiveSeason=I;
    Selection=default.Mode;
    if(Selection~="Map")
    {
        Divide(string(Level),".",MapName,Unused);
        Selection=MapChoice(MapName);
    }
    if(Selection~="Mixed")
    {
        if(ApplyMixed()) { Managed=true; AppliedWave=Game.WaveNum; AppliedConfig=Key; }
        return;
    }
    if(Selection~="Date") Choice=DateChoice(Level.Month,Level.Day);
    else if(Selection~="RandomWave") Choice=PickRandom();
    else if(Selection~="Fixed") Choice=FixedIndex();
    else if(Selection~="Normal") Choice=0;
    else if(Selection~="Summer") Choice=1;
    else if(Selection~="Halloween") Choice=2;
    else if(Selection~="Christmas") Choice=3;
    else
    {
        // Default/unknown modes leave the stock game alone. When relinquishing
        // our own override, restore the stock configured season once.
        if(!Managed) { AppliedWave=Game.WaveNum; AppliedConfig=Key; return; }
        Choice=int(Game.GetSpecialEventType());
    }
    if(ApplySeason(Choice))
    {
        AppliedWave=Game.WaveNum; AppliedConfig=Key;
        Mixing=false; HavePack=false;
        Managed=ValidChoice(Selection) && !(Selection~="Server");
        bWaveAnnouncementPending=(Selection~="RandomWave");
    }
}

defaultproperties
{
    RemoteRole=ROLE_None
    bAlwaysRelevant=False
    FriendlyName="Seasonal zeds"
    Description="Fixed or random stock zed appearances per wave. Server-only; configure through PlayInfo."
    Mode="Server"
    FixedSkin="Normal"
    bNormal=True
    bSummer=True
    bHalloween=True
    bChristmas=True
    bAvoidRepeat=True
    WaveAnnouncement="Off"
    NormalWeight=1
    SummerWeight=1
    HalloweenWeight=1
    ChristmasWeight=1
    SummerDates="0601-0831"
    HalloweenDates="1001-1031"
    ChristmasDates="1201-1231"
    MapRules="KF-EvilSantasLair=Christmas;KF-Icebreaker=Christmas;KF-IceCave=Christmas;KF-AbusementPark=Summer;KF-Steamland=Summer;KF-HillbillyHorror=Halloween;KF-FrightYard=Halloween"
    MapFallback="Fixed"
}
