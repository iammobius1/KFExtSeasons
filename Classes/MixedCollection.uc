// Server-only spawn-table storage. No actor of this class is replicated.
class MixedCollection extends KFMonstersCollection;

static function ResetFrom(class<KFMonstersCollection> Source)
{
    default.MonsterClasses=Source.default.MonsterClasses;
    default.StandardMonsterClasses=Source.default.StandardMonsterClasses;
    default.ShortSpecialSquads=Source.default.ShortSpecialSquads;
    default.NormalSpecialSquads=Source.default.NormalSpecialSquads;
    default.LongSpecialSquads=Source.default.LongSpecialSquads;
    default.FinalSquads=Source.default.FinalSquads;
    default.FallbackMonsterClass=Source.default.FallbackMonsterClass;
    default.EndGameBossClass=Source.default.EndGameBossClass;
}

static function Flatten()
{
    local int I,J,K,N;
    local array<SpecialSquad> Copy;
    Copy=default.SpecialSquads;
    for(I=0;I<Copy.Length;I++)
    {
        default.SpecialSquads[I].ZedClass.Length=0;
        default.SpecialSquads[I].NumZeds.Length=0;
        for(J=0;J<Copy[I].ZedClass.Length;J++)
            for(K=0;K<Copy[I].NumZeds[J];K++)
            {
                N=default.SpecialSquads[I].ZedClass.Length;
                default.SpecialSquads[I].ZedClass[N]=Copy[I].ZedClass[J];
                default.SpecialSquads[I].NumZeds[N]=1;
            }
    }
    Copy=default.FinalSquads;
    for(I=0;I<Copy.Length;I++)
    {
        default.FinalSquads[I].ZedClass.Length=0;
        default.FinalSquads[I].NumZeds.Length=0;
        for(J=0;J<Copy[I].ZedClass.Length;J++)
            for(K=0;K<Copy[I].NumZeds[J];K++)
            {
                N=default.FinalSquads[I].ZedClass.Length;
                default.FinalSquads[I].ZedClass[N]=Copy[I].ZedClass[J];
                default.FinalSquads[I].NumZeds[N]=1;
            }
    }
}

static function RandomizeSpecials(Seasons Selector)
{
    local int I,J;
    for(I=0;I<default.SpecialSquads.Length;I++)
        for(J=0;J<default.SpecialSquads[I].ZedClass.Length;J++)
            default.SpecialSquads[I].ZedClass[J]=Selector.MixedName(default.SpecialSquads[I].ZedClass[J]);
    for(I=0;I<default.FinalSquads.Length;I++)
        for(J=0;J<default.FinalSquads[I].ZedClass.Length;J++)
            default.FinalSquads[I].ZedClass[J]=Selector.MixedName(default.FinalSquads[I].ZedClass[J]);
}
