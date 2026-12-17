pageextension 54702 "BYD GPS Service Item Card" extends "Service Item Card"
{
    layout
    {
        addafter("Location of Service Item")
        {
            field("BYD GPS Coordinates"; Rec."BYD GPS Coordinates")
            {
                ApplicationArea = All;
            }
        }
    }
}
