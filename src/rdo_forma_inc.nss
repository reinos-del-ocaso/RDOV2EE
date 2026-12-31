// PnP Shifter y demas cambios de forma: al copiar un humanoide no se toman las
// caracteristicas ni los dados de golpe de la plantilla. Se le quitan al
// personaje los modificadores de su raza y se le suman los de la raza copiada.
// Las criaturas que no estan aca (monstruos y demas) quedan como siempre.

struct RDO_forma
{
    int bHumanoide;
    int nFue;
    int nDes;
    int nCon;
};

struct RDO_forma RDO_formaMods( int nFue, int nDes, int nCon )
{
    struct RDO_forma r;
    r.bHumanoide = TRUE;
    r.nFue = nFue;
    r.nDes = nDes;
    r.nCon = nCon;
    return r;
}

// Razas de PC (y subrazas): los modificadores salen de racialtypes.2da
struct RDO_forma RDO_formaRacial( int nRaza )
{
    string s = IntToString( nRaza );
    return RDO_formaMods( StringToInt( Get2DAString( "racialtypes", "StrAdjust", nRaza ) ),
                          StringToInt( Get2DAString( "racialtypes", "DexAdjust", nRaza ) ),
                          StringToInt( Get2DAString( "racialtypes", "ConAdjust", nRaza ) ) );
}

// Los humanoides monstruosos comparten tipo racial (trasgo, gnoll y osgo son
// goblinoides; kobold y hombre lagarto son reptiles): se distinguen por apariencia
struct RDO_forma RDO_formaDe( object oPlantilla )
{
    struct RDO_forma rNada;
    int nRaza = GetRacialType( oPlantilla );
    int a = GetAppearanceType( oPlantilla );

    if( nRaza == RACIAL_TYPE_HUMANOID_ORC )
        return RDO_formaMods( 4, 0, 0 );

    if( nRaza == RACIAL_TYPE_HUMANOID_GOBLINOID ) {
        if( ( a >= 82 && a <= 87 ) || a == 1141 || ( a >= 1159 && a <= 1162 ) )
            return RDO_formaMods( -2, 2, 0 );   // trasgo
        if( a == 390 || a == 391 )
            return RDO_formaMods( 0, 2, 2 );    // gran trasgo
        if( a == 388 || a == 389 )
            return RDO_formaMods( 4, 0, 2 );    // gnoll
        if( ( a >= 25 && a <= 30 ) || a == 1237 || ( a >= 1239 && a <= 1241 ) )
            return RDO_formaMods( 4, 2, 2 );    // osgo
        return rNada;
    }

    if( nRaza == RACIAL_TYPE_HUMANOID_REPTILIAN ) {
        if( ( a >= 300 && a <= 305 ) || ( a >= 1163 && a <= 1165 ) )
            return RDO_formaMods( -4, 2, -2 );  // kobold
        if( ( a >= 130 && a <= 135 ) || a == 354 || a == 355 || a == 2508 )
            return RDO_formaMods( 2, 0, 2 );    // hombre lagarto
        if( a >= 451 && a <= 453 )
            return RDO_formaMods( 0, -2, 4 );   // troglodita
        if( a == 285 || a == 287 )
            return RDO_formaMods( 0, 2, 0 );    // yuan-ti puracasta
        if( a == 286 )
            return RDO_formaMods( 4, 2, 2 );    // yuan-ti hibrido
        if( a == 1868 )
            return RDO_formaMods( 8, 2, 6 );    // yuan-ti abominacion
        return rNada;
    }

    if( Get2DAString( "racialtypes", "PlayerRace", nRaza ) == "1" )
        return RDO_formaRacial( nRaza );

    return rNada;
}
