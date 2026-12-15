/// <summary>
/// Points a worksheet's address at its service item line when the BeyondFieldServiceGPS address repository is selected
/// and the line has coordinates or its own address. Otherwise the worksheet keeps the ship-to address chosen by Mobile Service.
/// Hooks into the worksheet API page, so it works with every worksheet repository (Default, BeyondScheduler).
/// </summary>
codeunit 54701 "BYD GPS Worksheet Address"
{
    Access = Internal;

    [EventSubscriber(ObjectType::Page, Page::"BYD MS Worksheet", OnAfterGetRecordEvent, '', false, false)]
    local procedure UseServiceItemLineAddress(var Rec: Record "BYD MS Worksheet")
    begin
        ApplyLineAddress(Rec);
    end;

    procedure ApplyLineAddress(var Worksheet: Record "BYD MS Worksheet")
    var
        ServiceItemLine: Record "Service Item Line";
        Setup: Codeunit "BYD MS Setup";
        GPSAddress: Codeunit "BYD GPS Address";
    begin
        if Setup.GetAddressRepository() <> "BYD MS Address Repository"::BeyondFieldServiceGPS then
            exit;

        GPSAddress.SetAddressLoadFields(ServiceItemLine);
        if not FindServiceItemLine(GetWorksheetId(Worksheet), ServiceItemLine) then
            exit;

        if GPSAddress.HasLineAddress(ServiceItemLine) then
            Worksheet."Address SystemId" := ServiceItemLine.SystemId;
    end;

    /// <summary>
    /// The worksheet table has its own field 1 "SystemId" (the ID the app uses), which collides with the platform SystemId
    /// outside BeyondMobileService, so it is read by field number.
    /// </summary>
    local procedure GetWorksheetId(var Worksheet: Record "BYD MS Worksheet"): Guid
    var
        WorksheetRef: RecordRef;
    begin
        WorksheetRef.GetTable(Worksheet);
        exit(WorksheetRef.Field(1).Value());
    end;

    /// <summary>
    /// A worksheet ID is the SystemId of a service order allocation or, for unallocated work, of the service item line.
    /// </summary>
    local procedure FindServiceItemLine(WorksheetId: Guid; var ServiceItemLine: Record "Service Item Line"): Boolean
    var
        ServiceOrderAllocation: Record "Service Order Allocation";
    begin
        if IsNullGuid(WorksheetId) then
            exit(false);

        ServiceOrderAllocation.SetLoadFields("Document Type", "Document No.", "Service Item Line No.");
        if ServiceOrderAllocation.GetBySystemId(WorksheetId) then
            exit(ServiceItemLine.Get(ServiceOrderAllocation."Document Type", ServiceOrderAllocation."Document No.", ServiceOrderAllocation."Service Item Line No."));

        exit(ServiceItemLine.GetBySystemId(WorksheetId));
    end;
}
