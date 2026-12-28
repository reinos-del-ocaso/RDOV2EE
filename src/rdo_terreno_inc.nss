// (12/2026) Tipo de terreno de cada area, segun su nombre, su spawn y su tipo de mapa. Lo usa el rastreo (rdo_huella_inc).
// Para corregir un area: moverla de lista, o ponerle en el Toolset la variable de texto RDOterreno con uno de los nombres de RDO_terrenoCd
// (la variable manda). Un area que no este en ninguna lista usa pradera si es exterior natural, ciudad si es exterior artificial y
// caverna o interior si es bajo techo.

// Dificultad de seguir un rastro en ese terreno. 0 = no quedan huellas.
int RDO_terrenoCd( string sTerreno );
int RDO_terrenoCd( string sTerreno ) {
    if( sTerreno == "nieve" ) return 5;
    if( sTerreno == "desierto" ) return 10;
    if( sTerreno == "costa" ) return 10;
    if( sTerreno == "pradera" ) return 15;
    if( sTerreno == "bosque" ) return 15;
    if( sTerreno == "colinas" ) return 15;
    if( sTerreno == "montana" ) return 20;
    if( sTerreno == "pantano" ) return 20;
    if( sTerreno == "ciudad" ) return 20;
    if( sTerreno == "ruinas" ) return 15;
    if( sTerreno == "caverna" ) return 20;
    if( sTerreno == "mina" ) return 20;
    if( sTerreno == "interior" ) return 20;
    if( sTerreno == "alcantarilla" ) return 10; // humedo: marca, y no se puede cortar el rastro por el agua
    return 0; // "sin rastro"
}

const string RDO_TER_NIEVE_1 = "|8icewindmount001|8icewindmount002|8icewindmount003|8icewindmounts|9brizuela|9brizuela001|9brizuela002|9brizuela003|9brizuelaroad|9brizuelaroad001|9brizuelaroad002|9brizuelaroad003|";
const string RDO_TER_DESIERTO_1 = "|5briariverdesert|korrandunes|korrandunes001|korrandunes002|korrandunes003|korrandunes004|korundadunes|korundadunes001|korundadunes002|korundadunes003|korundadunes004|korundadunes005|mrordunes|mrordunes001|mrordunes002|mrordunes003|";
const string RDO_TER_COSTA_1 = "|5briariverdes001|area006|area007|area010|area016|area041|briascoast|briascoast001|briascoast002|briascoast003|briascoast004|briascoast005|briascoast006|costadeornal1|costadeornal2|costadeornal3|hillbensur003|korundacape|korundacape001|korundacape002|korundacape003|shaazarakcoas001|shaazarakcoas002|shaazarakcoas004|shaazarakcoast|trondorcoast|trondorcoast001|trondorcoast002|trondorcoast003|";
const string RDO_TER_PRADERA_1 = "|area005|area008|area009|area011|area012|area014|area015|area019|area042|area043|area044|area045|area046|area100|area101|area103|area104|area105|area106|benzorn2|benzorn3|benzorn4|benzorn5|istmoornal|korranoasis|lagunabria|lagunabria001|lagunabria002|lagunabria003|riobria|riobria001|riobria002|trondorplains|trondorplains001|trondorplains002|trondorplains003|trondorplains004|trondorplains005|trondorplains006|trondorplains007|";
const string RDO_TER_BOSQUE_1 = "|4bossombgarthok|area039|area040|area064|area066|area067|area068|area069|area070|area071|area074|area075|area076|area078|area079|area080|area081|area082|area083|area084|area085|area086|benwood1|benwood10|benwood11|benwood12|benwood13|benwood2|benwood3|benwood4|benwood5|benwood6|benwood7|benwood8|benwood9|bosquedelossu001|bosquedelossu002|bosquedelossu003|bosquedelossu004|bosquedelossu005|bosquedelossu006|bosquedelossu007|bosquedelossu008|bosquedelossu009|bosquedelossu010|bosquedelossu011|bosquedelossu012|bosquedelossu013|bosquedelossu014|bosquedelossu015|bosquedelossu016|bosquedelossu017|bosquedelossu018|bosquedelossu019|bosquedelossu020|bosquedelossu021|bosquedelossu022|bosquedelossu023|bosquedelossu024|bosquedelossu025|bosquedelossu026|bosquedelossu027|bosquedelossu028|bosquedelossusur|bosquedetrond001|bosquedetrond002|bosquedetrond003|bosquedetrond004|briaforeste|briaforeste001|";
const string RDO_TER_BOSQUE_2 = "|briaforeste002|briaforeste003|briaforeste004|briaforestn|briaforestn001|briaforestn002|briaforestn003|briaforestn004|briaforestn005|briaforestn006|briaforesto|briaforesto001|briaforesto002|briaforesto003|briaforesto004|briaforestsur|briaforestsur001|briaforestsur002|briagreyfores006|briagreyfores007|briagreyfores008|briagreyfores009|briagreyfores010|briagreyforest|bsombrioroad|bsombrioroad001|bsombrioroad002|bsombrioroad003|bsombrioroad004|bsombrioroad005|bsombrioroad006|emeralforestb001|emeralforestb002|emeralforestb003|emeralforestb004|emeralforestb005|emeralforestb006|emeralforestb007|emeralforestb008|emeralforestbria|malarfangs|malarfangs001|malarfangs002|malarfangs003|";
const string RDO_TER_COLINAS_1 = "|7rutadelrashe001|7rutadelrashe002|7rutadelrashe003|7rutadelrashe004|7rutadelrashemi|area022|area023|area034|area035|area036|area037|area038|area088|area090|area091|area092|area093|area094|area095|area096|area097|area107|area108|colinasdelsur001|colinasdelsur002|colinasdelsur003|colinasdelsur004|colinasdelsur005|colinasdelsurdeb|hillbensur002|hillbensur1|";
const string RDO_TER_MONTANA_1 = "|1beartribecav001|1beartribecav002|1beartribecaves|5goradraabys|5goradraabys001|5goradraabys002|5goradraabys003|5goradraabys004|5goradraabys005|5goradraqueb|5goradraqueb001|5goradraqueb002|5goradraqueb003|5goradraqueb004|5goradraqueb005|5goradraqueb006|5korundaqueb|5korundaqueb001|5korundaqueb002|area|area020|area026|area077|area087|area109|area110|area112|area113|area114|area116|bencanion1|bencanion2|benzorn1|benzorn6|briagempic|briagempic001|briagempic002|cdmokcf|crysmontvalley|macizoornal|macizoornal001|macizoornal002|macizoornal003|macizoornal004|macizoornal005|macizoornal006|macizoornal007|macizoornal008|macizoornal009|macizoornal010|macizoornal011|montescristal|montescristal001|montescristal002|montescristal003|montescristal004|montescristal005|montescristal006|montescristal007|montescristal008|montescristal009|montescristal010|montescristal011|montescristal012|montescristal013|";
const string RDO_TER_MONTANA_2 = "|montescristal014|montescristal015|quebradadelgn001|quebradadelgn002|quebradadelgn003|quebradadelgn004|quebradadelgn005|quebradadelgn006|quebradadelgn007|quebradadelgn008|quebradadelgn009|quebradadelgnoll|tronmount|tronmount001|tronmount002|tronmount003|tronmount004|tronmount005|tronmount006|tronmount007|tronmount008|tronmount009|tronmount010|tronmount011|";
const string RDO_TER_PANTANO_1 = "|area048|area052|area053|area054|area055|area056|area057|area058|area059|area060|area061|area062|area063|esterosc1|esterosc3|esterosc4|esterosc5|pantanosdelad001|pantanosdelad002|pantanosdelad003|pantanosdelad004|pantanosdelad005|pantanosdelad006|pantanosdelad007|pantanosdelad008|pantanosdelad009|pantanosdelad010|pantanosdelad011|pantanosdelad012|pantanosdeladeso|";
const string RDO_TER_CIUDAD_1 = "|area033|area072|area073|area089|bencityne1|bencityno1|bencityse1|benzormercad|broantiguo|bromerca|bronewdok|broolddok|bropuertaocc|brotemple|colinabria|galanodele|galanodelo|ornalpen|shaazarak|shaazarak001|tobdistfortaleza|tobdistnorthgate|tobdisttemple|trondor|";
const string RDO_TER_RUINAS_1 = "|1ancientkingd001|1ancientkingd002|1ancientkingd003|1ancientkingd004|1ancientkingd005|1ancientkingd006|1ancientkingdomr|3redfang|3redfang001|3redfang002|3redfang003|3redfang004|3redfang005|3redfang006|3redfang007|9ttruin002|9ttruin003|9ttruin004|9ttruin005|9ttruin006|9ttruin01|brosnacatcomb001|brosnacatcomb002|brosnacatcomb003|brosnacatcomb004|brosnacatcomb005|brosnacatcomb006|brosnacatcomb007|brosnacatcomb008|brosnacatcomb009|brosnacatcomb010|cavernasdelallan|cdmoe|cdmoe001|cdmoe002|cdmoe003|criptadelceme001|criptadelceme002|criptadelceme003|criptadelceme004|criptadelceme005|criptadelcemente|criptadelvall001|criptadelvall002|criptadelvall003|criptadelvallede|farobenzor|farobenzor001|farobenzor002|farobenzor003|ilmaterruin|ilmaterruin001|ilmaterruin002|ilmaterruin003|ilmaterruin004|kktombs001|kktombs002|kktombs003|lakelhalar002|lakelhalar004|lakelhalar005|lakelhalar01|ruinasdelator001|";
const string RDO_TER_RUINAS_2 = "|ruinasdelator002|ruinasdelator003|ruinasdelator004|ruinasdelator005|ruinasdelator006|rwa_crypt_01|rwa_crypt_02|rwa_crypt_03|rwa_crypt_04|rwa_crypt_05|rwa_crypt_06|rwa_crypt_07|rwa_crypt_08|troncrypt|troncrypt001|troncrypt002|troncrypt003|troncrypt004|vr_whisperstr01|vr_whisperstr02|vr_whisperstr03|vr_yuan01|vr_yuan02|vr_yuan03|vr_yuan04|";
const string RDO_TER_CAVERNA_1 = "|1cavernasdela001|1cavernasdela002|1cavernasdelasaf|1yinoghulair1|area134|area139|area140|area141|area142|area143|area144|area145|area146|area147|area148|area149|area150|area151|area152|area153|area154|bencavelair|bencavelair001|bencavelair002|bencavelair003|beneastplainc001|beneastplainc002|beneastplaincave|benfarmcaves|benfarmcaves001|benfarmcaves002|benfarmcaves003|benminecave002|benminecave003|benminecave1|benwhillcaves|benwhillcaves001|benwhillcaves002|benwhillcaves003|benwood14|benzororclair|benzororclair001|benzororclair002|benzorriverca005|benzorriverca006|benzorriverca007|benzorriverca008|benzorriverca009|benzorriverca010|benzorriverca011|benzorriverca103|benzorrivercaves|bhscave|bhscave001|bhscave002|bhscave003|bhscave004|bhscave005|briayondala|cavebensur|cavebensur001|caverbadelmanant|cbebf|cbebf001|cbebf002|cbebf003|cbebf004|cdmo001|cdmo002|cdmo003|cdmo004|cdmo005|cdmo006|";
const string RDO_TER_CAVERNA_2 = "|cdmo007|cdmo008|cdmo009|cdmo010|cdmo011|cdmo012|cdmo013|cdmo014|cdmo015|cdmo016|cdmo017|cdmo018|cdmo019|cdmo020|cdmo021|cdmo022|cdmo023|cdmo024|cdmo025|cdmo026|cdmo027|cdmo028|cdmo029|cdmo030|cdmo031|coastornalgobl|costabenzorcave|costabenzorcaver|emeralcave|emeralcave001|emeralcave002|emeralcave003|emeralcave004|kobllairbence001|kobllairbence002|kobllairbence003|kobllairbence004|kobllairbence005|kobllairbenceme|osgobenzor|osgobenzor001|osgobenzor002|purpleinside|purplewormcaves|trollwaycave|trollwaycave001|trollwaycave002|trollwaycave003|troncoscave|troncoscave001|troncoscave002|umberli|vonlabitztunnels|";
const string RDO_TER_MINA_1 = "|benzormine|benzormine001|benzormine002|benzormine003|benzormine004|benzormine005|benzormine006|benzormine007|benzormine008|benzormine009|benzormine010|benzormine011|benzormine012|benzormine013|benzormine014|benzormine015|benzormine016|benzormine017|benzormine018|benzormine019|benzormine020|benzormine021|benzormine022|benzormine023|benzormine024|benzormine025|benzormine026|benzormine027|benzormine028|benzormine029|kkminastorre002|kkminastorre1|";
const string RDO_TER_INTERIOR_1 = "|10tigerclanhuts|1beartribeinteri|1goldenforgebenz|1yinoghuchozas|33kktavern001|area117|area118|area121|area122|area125|area135|area136|area137|area138|area174|bancodebenzor|bd_teatro_01_hal|bd_teatro_02_baj|bd_teatro_02_sup|bd_teatro_04_sub|bd_teatro_05_hal|bd_teatro_06_001|benriverhalforc|bensalty|benzorfarm|benzorfarm001|benzorfarm002|benzorfarm003|benzorfarm004|benzorfarm005|benzorfarm006|benzorfarm007|benzorfarm008|benzorfarmsmall|benzorherbola001|benzorherbola002|benzorherbolario|benzorilmater1|benzorilmater2|benzorilmater3|benzorplainhunte|benzorstables|bibiotecadebrosn|bibliobrosnapb|bibliotecadeb001|briaaventurero|briaforestcamp|briaherrero|briamagic|briasastre|broarmor|brobank|brojefdock|bromage|bromercpuno|bromercpuno001|broposvip|broposvipb|brosastre|brosnastables|broweap|caminoinns|caminoinns001|caminoinns002|caminoinns003|caminoinns004|caminoinns005|caminoinns006|";
const string RDO_TER_INTERIOR_2 = "|caminoinns007|caminoinns008|carretabase|casafriar|cristalcaves|eldescansodeltem|eldescanstempla1|floor003|floor006|floor1|floor3|floor4|herrerotrommel|hogardeldruid001|karakk0|karakk001|karakk002|karakk003|karakk004|karaksastre|kkabyss001|kkabyss002|kkabyss003|kkabyss004|kkabyss005|kkabyss006|kkabyss007|kkabyss008|kkabyss009|kkabyss010|kkabyss011|kkabyss012|kkabyss013|kkabyss014|kkabyss015|kkabyss016|kkabyss017|kkabyss018|kkarcanemarket|kkarmorer|kkbank|kkherbolario|kkjail|kkorfebre|lastrestgran|maze|mrortemple001|orfebre001|orfebre002|orfebre003|ornalalcalde|ornalalmacen|ornalgranary|ponysur|ponysur001|ponysur002|posadabenin|posadacamino|posadadelpuertov|saltydogsotano|sholociacome001|silentbird0|silentbird001|silentbirddown|templodetyr002|templodetyr1|templomoradinydu|th_bzhs01|th_bzhs02|th_synd004|th_synd01|th_synd02|tobaarmor001|tobarobank|tobaromage001|tobarotemplo|tobarotemplocarc|";
const string RDO_TER_INTERIOR_3 = "|tobarotemplojuz|tobarotorm01|tobarotorm02|tobasastre001|tobaweap001|tromelciacomeste|valleyabandonhou|vgarnjas4a|vgranerobrosna02|vgranjas01|vgranjas02|vgranjas03|vgranjas04|vgranjas05|vgranjas06|vgranjasgrane01a|vonlabitz00|vonlabitz001|vonlabitzbasemen|vonlabitztowe001|vonlabitztowe002|vonlabitztowe003|vonlabitztowe004|vonlabitztower|vpducal01|vpducal02|vposadapuertovie|vr_acad001|vr_acad002|vr_acad003|vr_bruja01|vr_bruja02|vr_mansion01|vr_mansion02|vr_mansion03|vr_scrbase002|";
const string RDO_TER_ALCANTARILLA_1 = "|area127|area128|area129|area133|brosnasewer|brosnasewer001|brosnasewer002|brosnasewer003|brosnasewer004|";
const string RDO_TER_NINGUNO_1 = "|abordaje|area002|area003|area004|area018|area155|area156|arenadetrommel|arrecife01|benzorarena001|caravela01|carpa2_int001|carpa2_int002|carpa2_int003|carpa2_int004|carpa2_int005|carpa2_int006|carpa2_int007|carpa2_int008|carpa2_int009|carreta005|carreta006|carreta2_001|carreta2_002|carreta2_003|carreta2_004|dmfi_custom_enc|droparea|galeon01|ganadores|imprisonment|lastrestarena001|limbo001|mordmagman01|mordmagman02|mordmagman03|mordmagman04|mordmagman05|mordmagman06|perdedores|serv_horses|th_areassnpc01|tiendadm|tualineamientoca|vr_arvacia01|vr_arvacia02|vr_arvacia03|vr_arvacia04|";

string RDO_terrenoTabla( string sRef );
string RDO_terrenoTabla( string sRef ) {
    string s = "|" + GetStringLowerCase( sRef ) + "|";
    if( FindSubString( RDO_TER_NIEVE_1, s ) >= 0 ) return "nieve";
    if( FindSubString( RDO_TER_DESIERTO_1, s ) >= 0 ) return "desierto";
    if( FindSubString( RDO_TER_COSTA_1, s ) >= 0 ) return "costa";
    if( FindSubString( RDO_TER_PRADERA_1, s ) >= 0 ) return "pradera";
    if( FindSubString( RDO_TER_BOSQUE_1, s ) >= 0 || FindSubString( RDO_TER_BOSQUE_2, s ) >= 0 ) return "bosque";
    if( FindSubString( RDO_TER_COLINAS_1, s ) >= 0 ) return "colinas";
    if( FindSubString( RDO_TER_MONTANA_1, s ) >= 0 || FindSubString( RDO_TER_MONTANA_2, s ) >= 0 ) return "montana";
    if( FindSubString( RDO_TER_PANTANO_1, s ) >= 0 ) return "pantano";
    if( FindSubString( RDO_TER_CIUDAD_1, s ) >= 0 ) return "ciudad";
    if( FindSubString( RDO_TER_RUINAS_1, s ) >= 0 || FindSubString( RDO_TER_RUINAS_2, s ) >= 0 ) return "ruinas";
    if( FindSubString( RDO_TER_CAVERNA_1, s ) >= 0 || FindSubString( RDO_TER_CAVERNA_2, s ) >= 0 ) return "caverna";
    if( FindSubString( RDO_TER_MINA_1, s ) >= 0 ) return "mina";
    if( FindSubString( RDO_TER_INTERIOR_1, s ) >= 0 || FindSubString( RDO_TER_INTERIOR_2, s ) >= 0 || FindSubString( RDO_TER_INTERIOR_3, s ) >= 0 ) return "interior";
    if( FindSubString( RDO_TER_ALCANTARILLA_1, s ) >= 0 ) return "alcantarilla";
    if( FindSubString( RDO_TER_NINGUNO_1, s ) >= 0 ) return "sin rastro";
    return "";
}

string RDO_terreno( object area );
string RDO_terreno( object area ) {
    string sTer = GetLocalString( area, "RDOterreno" );
    if( sTer != "" )
        return sTer;
    sTer = RDO_terrenoTabla( GetResRef( area ) );
    if( sTer == "" ) {
        if( GetIsAreaInterior( area ) )
            sTer = GetIsAreaNatural( area ) ? "caverna" : "interior";
        else
            sTer = GetIsAreaNatural( area ) ? "pradera" : "ciudad";
    }
    SetLocalString( area, "RDOterreno", sTer );
    return sTer;
}
