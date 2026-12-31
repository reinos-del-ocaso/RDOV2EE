// Lanzamiento defensivo

// Concentracion suficiente para un conjuro de nivel nNivel (CD 15 + nivel: 70% o mas)
int RDO_concentracionAlcanza( int nNivel ) {
    return GetSkillRank( SKILL_CONCENTRATION ) >= 8 + nNivel;
}

// Para no activar el modo en criaturas que no lanzan conjuros
int RDO_esLanzador() {
    return GetLevelByClass( CLASS_TYPE_WIZARD ) + GetLevelByClass( CLASS_TYPE_SORCERER )
         + GetLevelByClass( CLASS_TYPE_BARD ) + GetLevelByClass( CLASS_TYPE_CLERIC )
         + GetLevelByClass( CLASS_TYPE_DRUID ) + GetLevelByClass( CLASS_TYPE_PALADIN )
         + GetLevelByClass( CLASS_TYPE_RANGER ) > 0;
}
