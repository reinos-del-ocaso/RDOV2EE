/*****************************************************************************
ONPLAYERCHAT LISTENER - script by dragoncin 20/01/10

Un Listener es un objeto que esta escuchando todo el chat a traves del evento
onPlayerChat.
Si el mensaje escuchado en el evento onPlayerChat por el Listener
cumple con los filtros aplicados, dispara un evento userDefined.

Dentro del evento onUserDefined se puede obtener el ultimo mensaje con
Listener_getLastMessage()


*****************************************************************************/

#include "inc_msg"

// Prepara el objeto listener
void Listener_construct( object this );

// Util para evitar iteraciones en el onPlayerChat
void Listener_destruct( object this );

// Hace que el objeto comience a escuchar
// Esta funcion y la funcion stopListening existen para evitar tener que pasar
// por los filtros en cada mensaje innecesariamente
void Listener_startListening( object this );

// Hace que el objeto pause su escucha
// Esta funcion y la funcion startListening existen para evitar tener que pasar
// por los filtros en cada mensaje innecesariamente
void Listener_pauseListening( object this );

// Hace que el Listener escuche unicamente los mensajes dichos por el objeto FILTER
void Listener_filterByObject( object this, object filter );

// Hace que el Listener escuche unicamente los mensajes dichos a cierta
void Listener_filterByRadius( object this, float radius );

// Hace que el listener escuche unicamente los mensajes dichos en cierto volumen
void Listener_filterByVolume( object this, int volume );

// Quita un filtro. Los filtros pueden ser:
// Listener_OBJECT_FILTER
// Listener_RADIUS_FILTER
// Listener_VOLUME_FILTER
void Listener_removeFilter( object this, int filter );

// Dentro del evento onUserDefined devuelve el ultimo mensaje escuchado
struct ChatMessage Listener_getLastMessage( object this );

// Funcion utilitaria. Devuelve si el objeto esta escuchando
int Listener_getIsListening( object this );


/****************** Constantes publicas **************************************/

const int Listener_USER_DEFINED_NUMBER = 743;

/***************** Constantes privadas ***************************************/

const string Listener_listenerCount_VN          = "ListListenerCount";
const string Listener_listenerList_PREFIX       = "ListListeners_";
const string Listener_listenerID_VN             = "ListListenerID";

const string Listener_isListening_VN            = "ListIsListening";

const string Listener_listeningTo_VN            = "ListListeningTo";
const string Listener_listeningByRadius_VN      = "ListListenByRadius";
const string Listener_listeningByVolume_VN      = "ListListenByVolume";

const string Listener_lastMessage_speaker_VN    = "ListLastMessage_speaker";
const string Listener_lastMessage_volume_VN     = "ListLastMessage_volume";
const string Listener_lastMessage_content_VN    = "ListLastMessage_content";

const int Listener_OBJECT_FILTER = 1;
const int Listener_RADIUS_FILTER = 2;
const int Listener_VOLUME_FILTER = 3;


/****************** EVENTOS ***************************************************/

void Listener_dispatchEvent( object this, struct ChatMessage message );
void Listener_dispatchEvent( object this, struct ChatMessage message )
{
    int messageShouldBeDespatched = Listener_getIsListening( this );

    // filtro por objeto
    object filter = GetLocalObject( this, Listener_listeningTo_VN );
    if (messageShouldBeDespatched && GetIsObjectValid( filter )) {
        if (message.speaker != filter) {
            messageShouldBeDespatched = FALSE;
        }
    }

    // filtro por distancia
    float radius = GetLocalFloat( this, Listener_listeningByRadius_VN );
    if (messageShouldBeDespatched && radius > 0.0) {
        if (GetDistanceBetween( this, message.speaker ) > radius) {
            messageShouldBeDespatched = FALSE;
        }
    }

    // filtro por volumen
    int volume = GetLocalInt( this, Listener_listeningByVolume_VN );
    if (messageShouldBeDespatched && volume > -1) {
        if (message.volume != volume) {
            messageShouldBeDespatched = FALSE;
        }
    }

    if (messageShouldBeDespatched) {
        SetLocalObject( this, Listener_lastMessage_speaker_VN, message.speaker );
        SetLocalInt( this, Listener_lastMessage_volume_VN, message.volume );
        SetLocalString( this, Listener_lastMessage_content_VN, message.content );

        SignalEvent( this, EventUserDefined(Listener_USER_DEFINED_NUMBER) );
    }
}

void Listener_onPlayerChat( struct ChatMessage message );
void Listener_onPlayerChat( struct ChatMessage message )
{
    object module = GetModule();

    int i = 1;
    int count = GetLocalInt( module, Listener_listenerCount_VN );
    for (i = 1; i <= count; i++) {
        Listener_dispatchEvent( GetLocalObject(module, Listener_listenerList_PREFIX + IntToString(i)), message );
    }
}

/********************************** Implementaciones **************************/

struct ChatMessage Listener_getLastMessage( object this )
{
    struct ChatMessage lastMessage;
    lastMessage.speaker = GetLocalObject( this, Listener_lastMessage_speaker_VN );
    lastMessage.volume = GetLocalInt( this, Listener_lastMessage_volume_VN );
    lastMessage.content = GetLocalString( this, Listener_lastMessage_content_VN );

    return lastMessage;
}


void Listener_startListening( object this )
{
    SetLocalInt( this, Listener_isListening_VN, TRUE );
}


void Listener_pauseListening( object this )
{
    DeleteLocalInt( this, Listener_isListening_VN );
}


void Listener_filterByObject( object this, object filter )
{
    SetLocalObject( this, Listener_listeningTo_VN, filter );
}


void Listener_filterByRadius( object this, float radius )
{
    SetLocalFloat( this, Listener_listeningByRadius_VN, radius );
}


void Listener_filterByVolume( object this, int volume )
{
    SetLocalInt( this, Listener_listeningByVolume_VN, volume );
}


void Listener_removeFilter( object this, int filter )
{
    switch (filter) {
        case Listener_OBJECT_FILTER: DeleteLocalObject( this, Listener_listeningTo_VN ); break;
        case Listener_RADIUS_FILTER: DeleteLocalFloat( this, Listener_listeningByRadius_VN ); break;
        case Listener_VOLUME_FILTER: SetLocalInt( this, Listener_listeningByVolume_VN, -1 ); break;
    }
}

int Listener_getIsListening( object this )
{
    return GetLocalInt( this, Listener_isListening_VN );
}


void Listener_construct( object this )
{
    // chequeo si ya fue inicializado
    if (GetLocalInt( this, Listener_listenerID_VN ) == 0) {
        // Debo poner el volumen inicialmente en -1 para que funcione el filtro
        SetLocalInt( this, Listener_listeningByVolume_VN, -1 );

        object module = GetModule();
        int count = GetLocalInt( module, Listener_listenerCount_VN );
        count++;

        SetLocalObject( module, Listener_listenerList_PREFIX + IntToString(count), this );
        SetLocalInt( module, Listener_listenerCount_VN, count );
        SetLocalInt( this, Listener_listenerID_VN, count );
    }
}

void Listener_destruct( object this )
{
    object module = GetModule();
    int id = GetLocalInt( this, Listener_listenerID_VN );
    int count = GetLocalInt( module, Listener_listenerCount_VN );

    int i;
    for (i = id; i <= count; i++) {
        SetLocalObject( module, Listener_listenerList_PREFIX + IntToString(i-1), GetLocalObject( module, Listener_listenerList_PREFIX + IntToString(i) ) );
    }
    DeleteLocalObject( module, Listener_listenerList_PREFIX + IntToString(count) );
    SetLocalInt( module, Listener_listenerCount_VN, count-1 );
}
