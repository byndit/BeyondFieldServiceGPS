tableextension 54701 "BYD GPS Service Item" extends "Service Item"
{
    fields
    {
        field(54700; "BYD GPS Coordinates"; Text[100])
        {
            Caption = 'Latitude, Longitude';
            ToolTip = 'Specifies where the service item stands as latitude, longitude in decimal degrees, for example 51.5112, 7.4714. When the service item is entered on a service item line, the line takes over these coordinates.';
            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                Coordinates: Codeunit "BYD GPS Coordinates";
            begin
                "BYD GPS Coordinates" := CopyStr(Coordinates.Normalize("BYD GPS Coordinates"), 1, MaxStrLen("BYD GPS Coordinates"));
            end;
        }
    }
}
