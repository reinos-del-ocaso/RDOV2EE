/****************** Pergaminos de los lanzadores vencidos *******************
(12/2026) Un NPC con niveles de lanzador (mago, hechicero, bardo, clerigo, druida,
paladin o explorador) tiene una chance baja de dejar un pergamino de un conjuro de
la lista de esa clase, de un nivel que pueda lanzar (lo tenga o no).
Las listas salen de spells.2da (columna de cada clase) y des_crft_scroll.2da de los
haks; los blueprints prc_scr_* estan en prc8_misc.hak. Si cambian los conjuros, regenerarlas.
*****************************************************************************/
#include "cib_frente"

const int RDO_PERGAMINO_CHANCE = 5; // porcentaje

// Numeros de los prc_scr_* de cada lista y nivel, separados y rodeados por espacios.
// Clave: lista * 10 + nivel (lista 0 mago/hechicero, 1 bardo, 2 clerigo, 3 druida, 4 paladin, 5 explorador).
string RDO_pergaminosDeNivel(int nClave);
string RDO_pergaminosDeNivel(int nClave)
{
    switch (nClave)
    {
        case 1: return // Wiz_Sorc 1
            " 18 33 49 98 122 147 167 172 215 219 221 223 227 241 " +
            "251 262 316 346 348 387 459 460 469 478 479 1016 1054 1056 " +
            "1058 1060 1062 1065 1106 1112 1118 1137 ";
        case 2: return // Wiz_Sorc 2
            " 14 15 25 75 95 120 151 154 155 184 192 234 243 264 " +
            "281 288 291 294 305 350 367 388 456 457 458 465 486 1051 " +
            "1064 1070 1075 1087 1089 1094 1096 1163 1164 ";
        case 3: return // Wiz_Sorc 3
            " 43 46 84 108 110 137 144 153 164 168 169 170 171 253 " +
            "259 265 277 314 327 389 410 461 464 474 480 1010 1033 1035 " +
            "1049 1071 1092 1103 1120 ";
        case 4: return // Wiz_Sorc 4
            " 2 8 31 52 54 92 100 103 149 160 190 205 208 229 " +
            "230 245 260 266 280 310 324 1000 1002 1004 1006 1008 1019 1030 " +
            "1031 1101 1110 1122 1167 ";
        case 5: return // Wiz_Sorc 5
            " 48 50 81 89 104 128 143 157 158 161 189 268 311 390 " +
            "454 462 1077 1098 1127 1169 ";
        case 6: return // Wiz_Sorc 6
            " 0 28 37 60 121 123 129 182 195 206 244 269 273 275 " +
            "326 391 398 399 466 1012 1024 1025 1026 1027 1028 1029 1036 1133 ";
        case 7: return // Wiz_Sorc 7
            " 55 78 105 198 210 213 224 246 257 270 361 392 453 1014 " +
            "1023 1053 1109 1150 ";
        case 8: return // Wiz_Sorc 8
            " 126 150 179 180 188 271 308 358 393 476 1022 1093 1129 1168 ";
        case 9: return // Wiz_Sorc 9
            " 88 99 119 130 187 197 209 247 267 274 279 282 394 468 " +
            "1015 1115 1151 ";
        case 11: return // Bard 1
            " 33 66 122 147 155 167 215 219 221 223 241 251 262 367 " +
            "373 387 479 ";
        case 12: return // Bard 2
            " 14 15 25 46 69 75 144 151 192 243 249 254 264 288 " +
            "291 294 305 388 486 1035 1051 1070 1161 1163 1164 ";
        case 13: return // Bard 3
            " 8 31 43 52 72 84 103 137 153 168 169 170 171 230 " +
            "231 253 265 327 372 389 410 474 480 1071 ";
        case 14: return // Bard 4
            " 63 81 89 143 149 204 266 322 326 1030 ";
        case 15: return // Bard 5
            " 123 140 189 195 268 1036 1037 1129 ";
        case 16: return // Bard 6
            " 182 269 310 311 376 1024 1025 1026 1028 1029 1040 1136 ";
        case 21: return // Cleric 1
            " 11 66 90 98 215 219 221 223 232 240 241 262 345 349 " +
            "363 380 381 479 1066 1157 1158 1159 1160 ";
        case 22: return // Cleric 2
            " 1 15 69 75 95 144 155 159 233 234 249 254 264 288 " +
            "291 294 305 316 327 364 465 1074 1080 1138 1161 ";
        case 23: return // Cleric 3
            " 2 8 14 46 54 72 84 152 168 169 170 171 201 211 " +
            "229 230 231 242 265 350 365 481 484 1067 1072 1085 1162 ";
        case 24: return // Cleric 4
            " 63 77 81 86 118 133 204 207 238 266 366 480 1030 1031 " +
            "1047 1081 1084 1167 ";
        case 25: return // Cleric 5
            " 40 115 140 226 250 255 268 275 455 463 1037 1046 1073 1114 " +
            "1133 ";
        case 26: return // Cleric 6
            " 9 60 123 136 139 269 361 382 466 1023 1024 1026 1027 1028 " +
            "1029 1040 1136 ";
        case 27: return // Cleric 7
            " 127 239 270 307 323 1042 1153 1154 1155 1156 ";
        case 28: return // Cleric 8
            " 57 106 183 271 272 287 357 1044 1129 1147 1168 ";
        case 29: return // Cleric 9
            " 99 119 148 261 267 375 ";
        case 31: return // Druid 1
            " 66 98 101 122 251 262 305 352 383 ";
        case 32: return // Druid 2
            " 5 15 35 113 142 155 159 234 264 351 353 ";
        case 33: return // Druid 3
            " 20 54 69 87 204 207 231 265 356 384 385 451 452 1030 " +
            "1120 1125 ";
        case 34: return // Druid 4
            " 72 84 115 118 143 260 266 386 ";
        case 35: return // Druid 5
            " 63 77 250 255 268 280 303 310 369 377 463 467 1081 1133 ";
        case 36: return // Druid 6
            " 123 140 269 311 323 368 450 482 1023 1024 1037 ";
        case 37: return // Druid 7
            " 106 136 139 270 275 304 321 1040 1123 1147 ";
        case 38: return // Druid 8
            " 105 200 271 272 354 358 1042 1129 ";
        case 39: return // Druid 9
            " 94 183 247 261 267 357 1044 1117 1130 1131 ";
        case 41: return // Paladin 1
            " 11 66 98 215 219 221 223 236 278 345 471 472 479 1079 ";
        case 42: return // Paladin 2
            " 1 15 233 234 288 360 1074 1116 1161 ";
        case 43: return // Paladin 3
            " 69 84 168 169 170 171 211 229 480 1132 ";
        case 44: return // Paladin 4
            " 72 77 118 204 473 ";
        case 51: return // Ranger 1
            " 66 101 122 234 262 305 352 383 ";
        case 52: return // Ranger 2
            " 25 142 251 264 351 1070 1157 1158 1159 1160 ";
        case 53: return // Ranger 3
            " 1 69 152 204 231 265 384 470 1030 1071 ";
        case 54: return // Ranger 4
            " 72 118 208 266 386 ";
    }
    return "";
}

// Lista de la clase, o -1 si no es lanzadora.
int RDO_pergaminoLista(int nClase);
int RDO_pergaminoLista(int nClase)
{
    switch (nClase)
    {
        case CLASS_TYPE_WIZARD:
        case CLASS_TYPE_SORCERER: return 0;
        case CLASS_TYPE_BARD:     return 1;
        case CLASS_TYPE_CLERIC:   return 2;
        case CLASS_TYPE_DRUID:    return 3;
        case CLASS_TYPE_PALADIN:  return 4;
        case CLASS_TYPE_RANGER:   return 5;
    }
    return -1;
}

// Maximo nivel de conjuro de esa clase: por niveles de clase y por su caracteristica.
int RDO_pergaminoNivelMaximo(object oCriatura, int nClase);
int RDO_pergaminoNivelMaximo(object oCriatura, int nClase)
{
    int nNiveles = GetLevelByClass(nClase, oCriatura);
    if (nNiveles <= 0) return 0;

    int nMax = (nNiveles + 1) / 2; // mago, clerigo y druida
    int nCar = ABILITY_WISDOM;
    if (nClase == CLASS_TYPE_WIZARD)
        nCar = ABILITY_INTELLIGENCE;
    else if (nClase == CLASS_TYPE_SORCERER) {
        nMax = nNiveles < 4 ? 1 : nNiveles / 2;
        nCar = ABILITY_CHARISMA;
    } else if (nClase == CLASS_TYPE_BARD) {
        nMax = nNiveles < 2 ? 0 : nNiveles >= 16 ? 6 : (nNiveles + 2) / 3;
        nCar = ABILITY_CHARISMA;
    } else if (nClase == CLASS_TYPE_PALADIN || nClase == CLASS_TYPE_RANGER)
        nMax = nNiveles >= 14 ? 4 : nNiveles >= 11 ? 3 : nNiveles >= 8 ? 2 : nNiveles >= 4 ? 1 : 0;

    int nPorCar = GetAbilityScore(oCriatura, nCar) - 10;
    if (nPorCar < nMax) nMax = nPorCar;
    return nMax > 9 ? 9 : nMax;
}

// Llamar desde el onDeath de la criatura. Devuelve TRUE si dejo un pergamino.
int RDO_soltarPergamino(object oCriatura, float fReserva, object oDestino = OBJECT_INVALID);
int RDO_soltarPergamino(object oCriatura, float fReserva, object oDestino = OBJECT_INVALID)
{
    if (GetIsPC(oCriatura)) return FALSE;

    // la clase con la que lanza los conjuros mas altos
    int i, nLista = -1, nMax = 0;
    for (i = 1; i <= 8; i++) {
        int nClase = GetClassByPosition(i, oCriatura);
        if (RDO_pergaminoLista(nClase) < 0) continue;
        int nDeClase = RDO_pergaminoNivelMaximo(oCriatura, nClase);
        if (nDeClase > nMax) {
            nMax = nDeClase;
            nLista = RDO_pergaminoLista(nClase);
        }
    }
    if (nLista < 0 || d100() > RDO_PERGAMINO_CHANCE) return FALSE;

    string sLista = RDO_pergaminosDeNivel(nLista * 10 + Random(nMax) + 1);
    // Cuenta los numeros (un espacio mas que numeros) y elige uno.
    int nLargo = GetStringLength(sLista);
    int nCantidad = -1;
    for (i = 0; i < nLargo; i++)
        if (GetSubString(sLista, i, 1) == " ") nCantidad++;
    if (nCantidad <= 0) return FALSE;
    int nElegido = Random(nCantidad);
    int nInicio = 1;
    while (nElegido-- > 0)
        nInicio = FindSubString(sLista, " ", nInicio) + 1;
    string sNumero = GetSubString(sLista, nInicio, FindSubString(sLista, " ", nInicio) - nInicio);

    object oPergamino = CreateItemOnObject("prc_scr_" + sNumero,
        GetIsObjectValid(oDestino) ? oDestino : oCriatura);
    if (!GetIsObjectValid(oPergamino)) return FALSE;
    SetDroppableFlag(oPergamino, TRUE);
    CIB_distribuir(oPergamino, fReserva);
    return TRUE;
}
