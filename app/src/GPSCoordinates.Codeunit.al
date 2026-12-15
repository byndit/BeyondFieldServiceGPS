/// <summary>
/// Reads coordinates typed or pasted as "latitude, longitude" (e.g. from Google Maps) and writes them back
/// in one format: decimal points, ", " between the two values.
/// </summary>
codeunit 54702 "BYD GPS Coordinates"
{
    Access = Internal;

    var
        InvalidCoordinatesErr: Label 'Enter the coordinates as latitude, longitude in decimal degrees, for example 51.5112, 7.4714. Latitude must be between -90 and 90, longitude between -180 and 180.';

    procedure Normalize(Value: Text): Text
    var
        Parts: List of [Text];
        Latitude: Decimal;
        Longitude: Decimal;
    begin
        Value := DelChr(Value, '=', ' ');
        if Value = '' then
            exit('');

        // "51.5112,7.4714" (decimal points) or "51,5112;7,4714" (decimal commas)
        if Value.Contains(';') then
            Parts := Value.Replace(',', '.').Split(';')
        else
            Parts := Value.Split(',');

        if Parts.Count() <> 2 then
            Error(InvalidCoordinatesErr);
        if not Evaluate(Latitude, Parts.Get(1), 9) then
            Error(InvalidCoordinatesErr);
        if not Evaluate(Longitude, Parts.Get(2), 9) then
            Error(InvalidCoordinatesErr);
        if (Abs(Latitude) > 90) or (Abs(Longitude) > 180) then
            Error(InvalidCoordinatesErr);

        exit(Format(Latitude, 0, 9) + ', ' + Format(Longitude, 0, 9));
    end;
}
