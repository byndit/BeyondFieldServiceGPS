pageextension 54703 "BYD GPS Service Item List" extends "Service Item List"
{
    layout
    {
        addafter("Ship-to Code")
        {
            field("BYD GPS Coordinates"; Rec."BYD GPS Coordinates")
            {
                ApplicationArea = All;
                Visible = false;
            }
        }
    }
}
