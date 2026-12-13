#include "tiendadm_inc"

void main()
{
    string descripcion = GetLocalString( OBJECT_SELF, TiendaDM_descripcion_VN );

    object objetoIterado = GetFirstItemInInventory();
    while (GetIsObjectValid(objetoIterado)) {
        SetDescription( objetoIterado, descripcion );
        objetoIterado = GetNextItemInInventory();
    }
}
