// rdo_ia_zona - (12/2026) Lo llama rdo_spellhook: anota en el area donde queda un conjuro persistente peligroso. Nadie
// escanea: las criaturas leen la lista solo cuando van a moverse (rdo_ia_inc). El lugar se libera cuando el efecto ya no
// existe (vencio o lo disiparon).

float IA_radio( int nSpell ) {
    switch( nSpell ) {
        case SPELL_GREASE: return 6.0;
        case SPELL_WEB: return 7.0;
        case SPELL_ENTANGLE: return 5.0;
        case SPELL_WALL_OF_FIRE: return 6.0;
        case SPELL_CLOUDKILL: return 7.0;
        case SPELL_INCENDIARY_CLOUD: return 7.0;
        case SPELL_STINKING_CLOUD: return 7.0;
        case SPELL_ACID_FOG: return 5.0;
        case SPELL_MIND_FOG: return 5.0;
        case SPELL_EVARDS_BLACK_TENTACLES: return 5.0;
        case SPELL_BLADE_BARRIER: return 6.0;
        case SPELL_STORM_OF_VENGEANCE: return 10.0;
        case SPELL_STONEHOLD: return 7.0;
        case SPELL_CLOUD_OF_BEWILDERMENT: return 5.0;
        case SPELL_SPIKE_GROWTH: return 5.0;
    }
    return 0.0;
}

// que clase de peligro es: 1 fuego, 2 acido, 3 veneno, 4 mente, 5 estorba el paso, 0 otro
int IA_tipo( int nSpell ) {
    switch( nSpell ) {
        case SPELL_WALL_OF_FIRE: case SPELL_INCENDIARY_CLOUD: return 1;
        case SPELL_ACID_FOG: return 2;
        case SPELL_CLOUDKILL: case SPELL_STINKING_CLOUD: return 3;
        case SPELL_MIND_FOG: return 4;
        case SPELL_GREASE: case SPELL_WEB: case SPELL_ENTANGLE: case SPELL_EVARDS_BLACK_TENTACLES:
        case SPELL_STONEHOLD: case SPELL_SPIKE_GROWTH: return 5;
    }
    return 0;
}

// ya esta creado el efecto: se lo guarda para saber cuando deja de existir
void IA_objeto( object oArea, int i, location l ) {
    // solo la zona que puso este lanzador; las auras (VFX_MOB_*) se mueven con su duenio y no cuentan para posicionarse
    object o = GetFirstObjectInShape( SHAPE_SPHERE, 3.0, l, FALSE, OBJECT_TYPE_AREA_OF_EFFECT );
    while( GetIsObjectValid( o ) && ( GetAreaOfEffectCreator( o ) != OBJECT_SELF || GetStringLeft( GetTag( o ), 7 ) == "VFX_MOB" ) )
        o = GetNextObjectInShape( SHAPE_SPHERE, 3.0, l, FALSE, OBJECT_TYPE_AREA_OF_EFFECT );
    if( GetIsObjectValid( o ) )
        SetLocalObject( oArea, "RDOzO" + IntToString( i ), o );
    else
        SetLocalFloat( oArea, "RDOzR" + IntToString( i ), 0.0 ); // fallo o no dejo nada
}

void main() {
    float r = IA_radio( GetSpellId() );
    if( r == 0.0 )
        return;
    // el radio real del conjuro: con uno de mas, a quien estaba apenas afuera se lo daba por adentro y no se rodeaba
    float fTam = StringToFloat( Get2DAString( "spells", "TargetSizeX", GetSpellId() ) );
    if( Get2DAString( "spells", "TargetShape", GetSpellId() ) == "sphere" && fTam > 0.0 )
        r = fTam + 0.5;
    location l = GetSpellTargetLocation();
    object oArea = GetArea( OBJECT_SELF );
    int i;
    for( i = 0; i < 8; i++ ) {
        string k = IntToString( i );
        if( GetLocalFloat( oArea, "RDOzR" + k ) == 0.0 || !GetIsObjectValid( GetLocalObject( oArea, "RDOzO" + k ) ) )
            break;
    }
    if( i == 8 )
        i = 0;
    SetLocalLocation( oArea, "RDOzL" + IntToString( i ), l );
    SetLocalFloat( oArea, "RDOzR" + IntToString( i ), r );
    DeleteLocalObject( oArea, "RDOzO" + IntToString( i ) );
    SetLocalInt( oArea, "RDOzT" + IntToString( i ), IA_tipo( GetSpellId() ) );
    SetLocalInt( oArea, "RDOzS" + IntToString( i ), GetSpellId() );
    // las paredes son rectangulos (spells.2da), atravesados a la linea lanzador-punto
    float fAncho = 0.0, fFondo = 0.0;
    if( Get2DAString( "spells", "TargetShape", GetSpellId() ) == "rectangle" ) {
        fFondo = StringToFloat( Get2DAString( "spells", "TargetSizeX", GetSpellId() ) ) / 2.0;
        fAncho = StringToFloat( Get2DAString( "spells", "TargetSizeY", GetSpellId() ) ) / 2.0;
        vector v = GetPositionFromLocation( l ) - GetPosition( OBJECT_SELF );
        v.z = 0.0;
        if( VectorMagnitude( v ) < 0.1 )
            v = AngleToVector( GetFacing( OBJECT_SELF ) );
        v = VectorNormalize( v );
        SetLocalFloat( oArea, "RDOzX" + IntToString( i ), v.x );
        SetLocalFloat( oArea, "RDOzY" + IntToString( i ), v.y );
    }
    SetLocalFloat( oArea, "RDOzW" + IntToString( i ), fAncho );
    SetLocalFloat( oArea, "RDOzF" + IntToString( i ), fFondo );
    if( i >= GetLocalInt( oArea, "RDOzN" ) )
        SetLocalInt( oArea, "RDOzN", i + 1 );
    DelayCommand( 1.0, IA_objeto( oArea, i, l ) );
}
