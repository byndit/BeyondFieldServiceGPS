/// <summary>
/// Addresses for the technician app that include the service item line coordinates and BeyondServiceItemTracking addresses.
/// A worksheet points at its service item line (see "BYD GPS Worksheet Address"); every other ID is resolved by the default repository.
/// A line with coordinates sends only the coordinates (as the street, the app navigates to "street, city");
/// otherwise it sends the BYD SAT address with post code, city and country.
/// </summary>
codeunit 54700 "BYD GPS Address" implements "BYD MS Address Repository"
{
    Access = Internal;

    var
        DefaultImplementation: Enum "BYD MS Address Repository";

    procedure GetAll(var Address: Record "BYD MS Address" temporary)
    var
        ServiceItemLine: Record "Service Item Line";
        DefaultRepository: Interface "BYD MS Address Repository";
    begin
        DefaultRepository := DefaultImplementation::Default;
        DefaultRepository.GetAll(Address);

        SetAddressLoadFields(ServiceItemLine);
        ServiceItemLine.SetRange("Document Type", ServiceItemLine."Document Type"::Order);
        if ServiceItemLine.FindSet(false) then
            repeat
                if HasLineAddress(ServiceItemLine) and not Address.Get(ServiceItemLine.SystemId) then
                    InsertLineAddress(Address, ServiceItemLine);
            until ServiceItemLine.Next() = 0;
    end;

    procedure GetOne(SystemId: Guid; var Address: Record "BYD MS Address" temporary)
    var
        ServiceItemLine: Record "Service Item Line";
        DefaultRepository: Interface "BYD MS Address Repository";
    begin
        if IsNullGuid(SystemId) then
            exit;

        SetAddressLoadFields(ServiceItemLine);
        if ServiceItemLine.GetBySystemId(SystemId) then begin
            if HasLineAddress(ServiceItemLine) then
                InsertLineAddress(Address, ServiceItemLine);
            exit;
        end;

        DefaultRepository := DefaultImplementation::Default;
        DefaultRepository.GetOne(SystemId, Address);
    end;

    /// <summary>
    /// True when the line has its own coordinates or its own address in the BeyondServiceItemTracking fields.
    /// </summary>
    procedure HasLineAddress(ServiceItemLine: Record "Service Item Line"): Boolean
    begin
        exit(
            (ServiceItemLine."BYD GPS Coordinates" <> '') or
            (ServiceItemLine."BYD SAT Address" <> '') or
            (ServiceItemLine."BYD SAT Post Code" <> '') or
            (ServiceItemLine."BYD SAT City" <> ''));
    end;

    procedure SetAddressLoadFields(var ServiceItemLine: Record "Service Item Line")
    begin
        ServiceItemLine.SetLoadFields(
            "Document Type", "Document No.", "Customer No.", "Ship-to Code",
            "BYD SAT Address", "BYD SAT Address 2", "BYD SAT Post Code",
            "BYD SAT City", "BYD SAT Country/Region Code", "BYD GPS Coordinates", SystemId);
    end;

    local procedure InsertLineAddress(var Address: Record "BYD MS Address" temporary; ServiceItemLine: Record "Service Item Line")
    begin
        Address.Init();
        Address.SetId(ServiceItemLine.SystemId);
        Address.Validate(Name, CopyStr(GetLineAddressName(ServiceItemLine), 1, MaxStrLen(Address.Name)));
        if ServiceItemLine."BYD GPS Coordinates" <> '' then begin
            Address.Validate(Street, ServiceItemLine."BYD GPS Coordinates");
            Address.Insert(false);
            exit;
        end;

        Address.Validate(Street, CopyStr(GetStreet(ServiceItemLine), 1, MaxStrLen(Address.Street)));
        Address.Validate(PostalCode, CopyStr(ServiceItemLine."BYD SAT Post Code", 1, MaxStrLen(Address.PostalCode)));
        Address.Validate(City, CopyStr(ServiceItemLine."BYD SAT City", 1, MaxStrLen(Address.City)));
        Address.Validate(Country, CopyStr(ServiceItemLine."BYD SAT Country/Region Code", 1, MaxStrLen(Address.Country)));
        Address.Insert(false);
    end;

    local procedure GetStreet(ServiceItemLine: Record "Service Item Line"): Text
    begin
        if ServiceItemLine."BYD SAT Address 2" = '' then
            exit(ServiceItemLine."BYD SAT Address");
        if ServiceItemLine."BYD SAT Address" = '' then
            exit(ServiceItemLine."BYD SAT Address 2");
        exit(ServiceItemLine."BYD SAT Address" + ', ' + ServiceItemLine."BYD SAT Address 2");
    end;

    local procedure GetLineAddressName(ServiceItemLine: Record "Service Item Line"): Text
    var
        ServiceHeader: Record "Service Header";
        ShipToAddress: Record "Ship-to Address";
    begin
        if ServiceItemLine."Ship-to Code" <> '' then begin
            ShipToAddress.SetLoadFields(Name);
            if ShipToAddress.Get(ServiceItemLine."Customer No.", ServiceItemLine."Ship-to Code") then
                exit(ShipToAddress.Name);
        end;

        ServiceHeader.SetLoadFields("Ship-to Name");
        if ServiceHeader.Get(ServiceItemLine."Document Type", ServiceItemLine."Document No.") then
            exit(ServiceHeader."Ship-to Name");
    end;
}
