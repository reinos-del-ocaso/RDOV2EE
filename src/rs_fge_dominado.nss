// (12/2026) onCreatureGenerated: marca a los siervos dominados por los contempladores (Karak Kadrim)
void main() {
    SetName( OBJECT_SELF, GetName( OBJECT_SELF ) +
        ( GetGender( OBJECT_SELF ) == GENDER_FEMALE ? " (dominada)" : " (dominado)" ) );
}
