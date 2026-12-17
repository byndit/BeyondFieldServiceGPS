/// <summary>
/// Fills a service item line's coordinates from its service item when the service item is entered.
/// </summary>
codeunit 54703 "BYD GPS Line Coordinates"
{
    Access = Internal;

    [EventSubscriber(ObjectType::Table, Database::"Service Item Line", OnAfterValidateEvent, "Service Item No.", false, false)]
    local procedure TakeServiceItemCoordinates(var Rec: Record "Service Item Line"; var xRec: Record "Service Item Line")
    begin
        if Rec."Service Item No." = xRec."Service Item No." then
            exit;
        CopyFromServiceItem(Rec, xRec."Service Item No.");
    end;

    /// <summary>
    /// Takes the coordinates of the line's service item. A service item without coordinates leaves coordinates
    /// typed on the line alone, and clears only the ones that came from the previous service item.
    /// </summary>
    procedure CopyFromServiceItem(var ServiceItemLine: Record "Service Item Line"; PreviousServiceItemNo: Code[20])
    var
        NewCoordinates: Text[100];
    begin
        NewCoordinates := GetCoordinates(ServiceItemLine."Service Item No.");
        if (NewCoordinates <> '') or (ServiceItemLine."BYD GPS Coordinates" = GetCoordinates(PreviousServiceItemNo)) then
            ServiceItemLine."BYD GPS Coordinates" := NewCoordinates;
    end;

    local procedure GetCoordinates(ServiceItemNo: Code[20]): Text[100]
    var
        ServiceItem: Record "Service Item";
    begin
        if ServiceItemNo = '' then
            exit('');
        ServiceItem.SetLoadFields("BYD GPS Coordinates");
        if ServiceItem.Get(ServiceItemNo) then
            exit(ServiceItem."BYD GPS Coordinates");
    end;
}
