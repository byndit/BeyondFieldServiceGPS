tableextension 54700 "BYD GPS Service Item Line" extends "Service Item Line"
{
    fields
    {
        field(54700; "BYD GPS Coordinates"; Text[100])
        {
            Caption = 'Latitude, Longitude';
            ToolTip = 'Specifies the coordinates of the place of action as latitude, longitude in decimal degrees, for example 51.5112, 7.4714. When filled, the Mobile Service app navigates to these coordinates instead of the address.';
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
