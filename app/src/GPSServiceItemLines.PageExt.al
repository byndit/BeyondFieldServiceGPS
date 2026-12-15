pageextension 54700 "BYD GPS Service Item Lines" extends "Service Item Lines"
{
    layout
    {
        addafter("BYD SAT Country/Region Code")
        {
            field("BYD GPS Coordinates"; Rec."BYD GPS Coordinates")
            {
                ApplicationArea = All;
            }
        }
    }
}
