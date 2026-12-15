pageextension 54701 "BYD GPS Serv. Item WS" extends "Service Item Worksheet"
{
    layout
    {
        addafter("BYD SAT BYD SAT Country/Region Code")
        {
            field("BYD GPS Coordinates"; Rec."BYD GPS Coordinates")
            {
                ApplicationArea = All;
            }
        }
    }
}
