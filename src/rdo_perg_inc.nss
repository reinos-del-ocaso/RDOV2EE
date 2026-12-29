/****************** Pergaminos de los magos vencidos ************************
(12/2026) Un NPC con niveles de mago tiene una chance baja de dejar un pergamino
de un conjuro que pueda lanzar por nivel (lo tenga o no en su libro).
Las listas salen de spells.2da (columna Wiz_Sorc) y des_crft_scroll.2da; los
blueprints prc_scr_* estan en prc8_misc.hak. Si cambian los conjuros, regenerarlas.
*****************************************************************************/
#include "cib_frente"

const int RDO_PERGAMINO_CHANCE = 2; // porcentaje

// Numeros de los prc_scr_* de cada nivel, separados y rodeados por espacios.
string RDO_pergaminosDeNivel(int nNivel);
string RDO_pergaminosDeNivel(int nNivel)
{
    switch (nNivel)
    {
        case 1: return
            " 18 33 49 98 122 147 167 172 215 219 221 223 227 241 " +
            "251 262 316 346 348 387 459 460 469 478 479 1137 1016 1054 " +
            "1056 1058 1060 1062 1065 1106 1112 1118 ";
        case 2: return
            " 14 15 25 75 95 120 151 154 155 184 192 234 243 264 " +
            "281 288 291 294 305 350 367 388 456 457 458 465 486 1051 " +
            "1064 1070 1075 1087 1089 1094 1096 1163 1164 ";
        case 3: return
            " 43 46 84 108 110 410 137 144 153 164 168 169 170 171 " +
            "253 259 265 277 314 327 389 461 464 474 480 1010 1033 1035 " +
            "1049 1071 1092 1103 1120 ";
        case 4: return
            " 2 8 31 52 54 92 100 103 149 160 190 205 208 229 " +
            "230 245 260 266 280 310 324 1167 1000 1002 1004 1006 1008 1019 " +
            "1030 1031 1101 1110 1122 ";
        case 5: return
            " 48 50 81 89 104 128 143 157 158 161 189 268 311 390 " +
            "454 462 1127 1169 1077 1098 ";
        case 6: return
            " 0 28 37 60 121 123 129 182 195 206 244 269 273 275 " +
            "326 391 398 399 466 1133 1012 1024 1025 1026 1027 1028 1029 1036 ";
        case 7: return
            " 55 78 105 198 210 213 246 257 270 361 392 453 1150 1014 " +
            "1023 1053 1109 ";
        case 8: return
            " 126 150 179 180 188 224 271 308 358 393 476 1129 1168 1022 " +
            "1093 ";
        case 9: return
            " 88 99 119 130 187 197 209 247 267 274 279 282 394 468 " +
            "1151 1015 1115 ";
    }
    return "";
}

// Llamar desde el onDeath de la criatura. Devuelve TRUE si dejo un pergamino.
int RDO_soltarPergamino(object oCriatura, float fReserva, object oDestino = OBJECT_INVALID);
int RDO_soltarPergamino(object oCriatura, float fReserva, object oDestino = OBJECT_INVALID)
{
    int nMago = GetLevelByClass(CLASS_TYPE_WIZARD, oCriatura);
    if (nMago <= 0 || GetIsPC(oCriatura) || d100() > RDO_PERGAMINO_CHANCE) return FALSE;

    // Maximo nivel de conjuro: por niveles de mago y por Inteligencia.
    int nMax = (nMago + 1) / 2;
    int nPorInt = GetAbilityScore(oCriatura, ABILITY_INTELLIGENCE) - 10;
    if (nPorInt < nMax) nMax = nPorInt;
    if (nMax > 9) nMax = 9;
    if (nMax < 1) return FALSE;

    string sLista = RDO_pergaminosDeNivel(Random(nMax) + 1);
    // Cuenta los numeros (un espacio mas que numeros) y elige uno.
    int nLargo = GetStringLength(sLista);
    int i, nCantidad = -1;
    for (i = 0; i < nLargo; i++)
        if (GetSubString(sLista, i, 1) == " ") nCantidad++;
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
