#include "tiendadm_inc"

void main()
{
    string nombre = GetLocalString( OBJECT_SELF, TiendaDM_nombre_VN );

    object objetoIterado = GetFirstItemInInventory();
    while (GetIsObjectValid(objetoIterado)) {
        SetName( objetoIterado, nombre );
        objetoIterado = GetNextItemInInventory();
    }
}
