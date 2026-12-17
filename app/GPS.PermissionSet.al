permissionset 54700 "BYD GPS"
{
    Assignable = true;
    Caption = 'Field Service GPS', MaxLength = 30;
    Permissions =
        codeunit "BYD GPS Address" = X,
        codeunit "BYD GPS Worksheet Address" = X,
        codeunit "BYD GPS Coordinates" = X,
        codeunit "BYD GPS Line Coordinates" = X;
}
