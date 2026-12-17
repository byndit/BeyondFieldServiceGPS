codeunit 54710 "BYD GPS Address Tests"
{
    Access = Internal;
    Subtype = Test;
    TestPermissions = Disabled;

    var
        LibrarySales: Codeunit "Library - Sales";
        LibraryService: Codeunit "Library - Service";
        LibraryResource: Codeunit "Library - Resource";
        GPSWorksheetAddress: Codeunit "BYD GPS Worksheet Address";
        Assert: Codeunit "Library Assert";
        WorksheetRepository: Codeunit "BYD MS Worksheet Default";

    [Test]
    procedure OpeningWorksheetUsesServiceItemLineAddress()
    var
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
        Allocation: Record "Service Order Allocation";
        TempWorksheet: Record "BYD MS Worksheet" temporary;
        TempAddress: Record "BYD MS Address" temporary;
    begin
        // [GIVEN] The BeyondFieldServiceGPS address repository and a line with its own address.
        UseAddressRepository("BYD MS Address Repository"::BeyondFieldServiceGPS);
        CreateWorksheetWithLineAddress(ServiceHeader, ServiceItemLine, Allocation);

        // [WHEN] The technician opens the worksheet and its address.
        OpenWorksheet(Allocation.SystemId, TempWorksheet);
        Assert.IsTrue(TempWorksheet.FindFirst(), 'The allocated worksheet must be returned.');
        GetAddress(TempWorksheet."Address SystemId", TempAddress);

        // [THEN] The address is the one on the service item line.
        Assert.AreEqual(ServiceItemLine.SystemId, TempWorksheet."Address SystemId", 'The worksheet must point at the service item line.');
        AssertLineAddress(TempAddress, ServiceItemLine.SystemId);
    end;

    [Test]
    procedure ListingWorksheetsUsesServiceItemLineAddress()
    var
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
        Allocation: Record "Service Order Allocation";
        TempWorksheet: Record "BYD MS Worksheet" temporary;
        TempAddress: Record "BYD MS Address" temporary;
        AddressRepository: Interface "BYD MS Address Repository";
    begin
        // [GIVEN] The BeyondFieldServiceGPS address repository and a line with its own address.
        UseAddressRepository("BYD MS Address Repository"::BeyondFieldServiceGPS);
        CreateWorksheetWithLineAddress(ServiceHeader, ServiceItemLine, Allocation);

        // [WHEN] The app lists worksheets and all addresses.
        WorksheetRepository.GetAll(TempWorksheet);
        Assert.IsTrue(TempWorksheet.Get(Allocation.SystemId), 'The allocated worksheet must be listed.');
        GPSWorksheetAddress.ApplyLineAddress(TempWorksheet);
        TempWorksheet.Modify(false);
        AddressRepository := "BYD MS Address Repository"::BeyondFieldServiceGPS;
        AddressRepository.GetAll(TempAddress);

        // [THEN] The listed worksheet points at the line address, and the list contains it.
        Assert.AreEqual(ServiceItemLine.SystemId, TempWorksheet."Address SystemId", 'The list must use the line address.');
        AssertLineAddress(TempAddress, ServiceItemLine.SystemId);
        Assert.IsTrue(TempAddress.Get(ServiceHeader.SystemId), 'The default addresses must still be listed.');
    end;

    [Test]
    procedure LineWithoutAddressKeepsOrderShipToAddress()
    var
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
        Allocation: Record "Service Order Allocation";
        TempWorksheet: Record "BYD MS Worksheet" temporary;
        TempAddress: Record "BYD MS Address" temporary;
    begin
        // [GIVEN] The BeyondFieldServiceGPS address repository and a line whose address fields are empty.
        UseAddressRepository("BYD MS Address Repository"::BeyondFieldServiceGPS);
        CreateWorksheetWithLineAddress(ServiceHeader, ServiceItemLine, Allocation);
        ClearLineAddress(ServiceItemLine);

        // [WHEN] The technician opens the worksheet.
        OpenWorksheet(Allocation.SystemId, TempWorksheet);
        Assert.IsTrue(TempWorksheet.FindFirst(), 'The worksheet must be returned.');
        GetAddress(TempWorksheet."Address SystemId", TempAddress);

        // [THEN] The service order's ship-to address is used, resolved through the default repository.
        Assert.AreEqual(ServiceHeader.SystemId, TempWorksheet."Address SystemId", 'The worksheet must fall back to the order address.');
        Assert.IsTrue(TempAddress.Get(ServiceHeader.SystemId), 'The order address must be available.');
        Assert.AreEqual('Header Street 1', TempAddress.Street, 'The order street must be used.');
    end;

    [Test]
    procedure DefaultRepositoryIgnoresServiceItemLineAddress()
    var
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
        Allocation: Record "Service Order Allocation";
        TempWorksheet: Record "BYD MS Worksheet" temporary;
    begin
        // [GIVEN] The default address repository and a line with its own address.
        UseAddressRepository("BYD MS Address Repository"::Default);
        CreateWorksheetWithLineAddress(ServiceHeader, ServiceItemLine, Allocation);

        // [WHEN] The technician opens the worksheet.
        OpenWorksheet(Allocation.SystemId, TempWorksheet);
        Assert.IsTrue(TempWorksheet.FindFirst(), 'The worksheet must be returned.');

        // [THEN] Nothing changes until the BeyondFieldServiceGPS repository is selected.
        Assert.AreEqual(ServiceHeader.SystemId, TempWorksheet."Address SystemId", 'The default repository must keep the order address.');
    end;

    [Test]
    procedure LineAddressWinsOverLineShipToCodeAndKeepsItsName()
    var
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
        Allocation: Record "Service Order Allocation";
        ShipToAddress: Record "Ship-to Address";
        TempWorksheet: Record "BYD MS Worksheet" temporary;
        TempAddress: Record "BYD MS Address" temporary;
    begin
        // [GIVEN] A line with both a ship-to code and its own address.
        UseAddressRepository("BYD MS Address Repository"::BeyondFieldServiceGPS);
        CreateWorksheetWithLineAddress(ServiceHeader, ServiceItemLine, Allocation);
        LibrarySales.CreateShipToAddress(ShipToAddress, ServiceHeader."Customer No.");
        ShipToAddress.Validate(Name, 'Ship-to site');
        ShipToAddress.Validate(Address, 'Ship-to Street 9');
        ShipToAddress.Modify(false);
        ServiceItemLine.Get(ServiceItemLine."Document Type", ServiceItemLine."Document No.", ServiceItemLine."Line No.");
        ServiceItemLine."Ship-to Code" := ShipToAddress.Code;
        ServiceItemLine.Modify(false);

        // [WHEN] The technician opens the worksheet.
        OpenWorksheet(Allocation.SystemId, TempWorksheet);
        Assert.IsTrue(TempWorksheet.FindFirst(), 'The worksheet must be returned.');
        GetAddress(TempWorksheet."Address SystemId", TempAddress);

        // [THEN] The street comes from the line address, the name from the ship-to address.
        Assert.IsTrue(TempAddress.Get(ServiceItemLine.SystemId), 'The line address must be used.');
        Assert.AreEqual('Line Street 42, Hall 3', TempAddress.Street, 'The street must come from the line address.');
        Assert.AreEqual('Ship-to site', TempAddress.Name, 'The name must come from the line ship-to address.');
    end;

    [Test]
    procedure CoordinatesAreSentInsteadOfTheAddress()
    var
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
        Allocation: Record "Service Order Allocation";
        TempWorksheet: Record "BYD MS Worksheet" temporary;
        TempAddress: Record "BYD MS Address" temporary;
    begin
        // [GIVEN] A line with an address and coordinates.
        UseAddressRepository("BYD MS Address Repository"::BeyondFieldServiceGPS);
        CreateWorksheetWithLineAddress(ServiceHeader, ServiceItemLine, Allocation);
        SetCoordinates(ServiceItemLine, '51.51118298386411, 7.471372164980309');

        // [WHEN] The technician opens the worksheet and its address.
        OpenWorksheet(Allocation.SystemId, TempWorksheet);
        Assert.IsTrue(TempWorksheet.FindFirst(), 'The worksheet must be returned.');
        GetAddress(TempWorksheet."Address SystemId", TempAddress);

        // [THEN] Only the coordinates are sent; post code, city and country stay empty so navigation uses the coordinates.
        Assert.IsTrue(TempAddress.Get(ServiceItemLine.SystemId), 'The line address must be used.');
        Assert.AreEqual('51.51118298386411, 7.471372164980309', TempAddress.Street, 'The coordinates must be sent as the street.');
        Assert.AreEqual('', TempAddress.City, 'The city must not be sent with coordinates.');
        Assert.AreEqual('', TempAddress.PostalCode, 'The post code must not be sent with coordinates.');
        Assert.AreEqual('', TempAddress.Country, 'The country must not be sent with coordinates.');
    end;

    [Test]
    procedure CoordinatesWithoutAddressAreSent()
    var
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
        Allocation: Record "Service Order Allocation";
        TempWorksheet: Record "BYD MS Worksheet" temporary;
        TempAddress: Record "BYD MS Address" temporary;
    begin
        // [GIVEN] A line with coordinates but empty address fields.
        UseAddressRepository("BYD MS Address Repository"::BeyondFieldServiceGPS);
        CreateWorksheetWithLineAddress(ServiceHeader, ServiceItemLine, Allocation);
        ClearLineAddress(ServiceItemLine);
        SetCoordinates(ServiceItemLine, '48.1374, 11.5755');

        // [WHEN] The technician opens the worksheet.
        OpenWorksheet(Allocation.SystemId, TempWorksheet);
        Assert.IsTrue(TempWorksheet.FindFirst(), 'The worksheet must be returned.');
        GetAddress(TempWorksheet."Address SystemId", TempAddress);

        // [THEN] The coordinates are used instead of the order address.
        Assert.AreEqual(ServiceItemLine.SystemId, TempWorksheet."Address SystemId", 'Coordinates alone must point the worksheet at the line.');
        Assert.IsTrue(TempAddress.Get(ServiceItemLine.SystemId), 'The line address must be available.');
        Assert.AreEqual('48.1374, 11.5755', TempAddress.Street, 'The coordinates must be sent.');
    end;

    [Test]
    procedure CoordinatesAreNormalized()
    var
        ServiceItemLine: Record "Service Item Line";
    begin
        // [WHEN/THEN] Pasted values with or without spaces, with decimal points or decimal commas, end up in one format.
        ServiceItemLine.Validate("BYD GPS Coordinates", '51.5112,7.4714');
        Assert.AreEqual('51.5112, 7.4714', ServiceItemLine."BYD GPS Coordinates", 'Decimal points without a space.');
        ServiceItemLine.Validate("BYD GPS Coordinates", ' 51,5112; 7,4714 ');
        Assert.AreEqual('51.5112, 7.4714', ServiceItemLine."BYD GPS Coordinates", 'Decimal commas separated by a semicolon.');
        ServiceItemLine.Validate("BYD GPS Coordinates", '-33.8688, 151.2093');
        Assert.AreEqual('-33.8688, 151.2093', ServiceItemLine."BYD GPS Coordinates", 'Negative latitude.');
        ServiceItemLine.Validate("BYD GPS Coordinates", '');
        Assert.AreEqual('', ServiceItemLine."BYD GPS Coordinates", 'Clearing the field must be allowed.');
    end;

    [Test]
    procedure InvalidCoordinatesAreRejected()
    var
        ServiceItemLine: Record "Service Item Line";
    begin
        // [WHEN/THEN] Text, a single value and out-of-range values are rejected.
        asserterror ServiceItemLine.Validate("BYD GPS Coordinates", 'Hall 3');
        Assert.ExpectedError('latitude, longitude');
        asserterror ServiceItemLine.Validate("BYD GPS Coordinates", '51.5112');
        Assert.ExpectedError('latitude, longitude');
        asserterror ServiceItemLine.Validate("BYD GPS Coordinates", '91, 7.4714');
        Assert.ExpectedError('latitude, longitude');
        asserterror ServiceItemLine.Validate("BYD GPS Coordinates", '51.5112, 181');
        Assert.ExpectedError('latitude, longitude');
    end;

    [Test]
    procedure ServiceItemCoordinatesAreNormalized()
    var
        ServiceItem: Record "Service Item";
    begin
        // [WHEN/THEN] The service item field accepts the same formats as the line field.
        ServiceItem.Validate("BYD GPS Coordinates", ' 51,5112; 7,4714 ');
        Assert.AreEqual('51.5112, 7.4714', ServiceItem."BYD GPS Coordinates", 'Decimal commas separated by a semicolon.');
        asserterror ServiceItem.Validate("BYD GPS Coordinates", 'Hall 3');
        Assert.ExpectedError('latitude, longitude');
    end;

    [Test]
    procedure EnteringServiceItemFillsLineCoordinates()
    var
        Customer: Record Customer;
        ServiceItem: Record "Service Item";
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
    begin
        // [GIVEN] A service item with coordinates.
        LibrarySales.CreateCustomer(Customer);
        CreateServiceItemWithCoordinates(ServiceItem, Customer."No.", '51.5112, 7.4714');
        LibraryService.CreateServiceHeader(ServiceHeader, ServiceHeader."Document Type"::Order, Customer."No.");

        // [WHEN] The service item is entered on a service item line.
        LibraryService.CreateServiceItemLine(ServiceItemLine, ServiceHeader, ServiceItem."No.");

        // [THEN] The line has the service item's coordinates.
        ServiceItemLine.Get(ServiceItemLine."Document Type", ServiceItemLine."Document No.", ServiceItemLine."Line No.");
        Assert.AreEqual('51.5112, 7.4714', ServiceItemLine."BYD GPS Coordinates", 'The line must take the service item coordinates.');
    end;

    [Test]
    procedure ChangingServiceItemReplacesItsCoordinates()
    var
        Customer: Record Customer;
        ServiceItem: Record "Service Item";
        OtherServiceItem: Record "Service Item";
        ItemWithoutCoordinates: Record "Service Item";
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
    begin
        // [GIVEN] A line with a service item that has coordinates.
        LibrarySales.CreateCustomer(Customer);
        CreateServiceItemWithCoordinates(ServiceItem, Customer."No.", '51.5112, 7.4714');
        CreateServiceItemWithCoordinates(OtherServiceItem, Customer."No.", '48.1374, 11.5755');
        LibraryService.CreateServiceItem(ItemWithoutCoordinates, Customer."No.");
        LibraryService.CreateServiceHeader(ServiceHeader, ServiceHeader."Document Type"::Order, Customer."No.");
        LibraryService.CreateServiceItemLine(ServiceItemLine, ServiceHeader, ServiceItem."No.");
        ServiceItemLine.Get(ServiceItemLine."Document Type", ServiceItemLine."Document No.", ServiceItemLine."Line No.");

        // [WHEN/THEN] Another service item with coordinates replaces them.
        ServiceItemLine.Validate("Service Item No.", OtherServiceItem."No.");
        Assert.AreEqual('48.1374, 11.5755', ServiceItemLine."BYD GPS Coordinates", 'The new service item coordinates must be taken.');

        // [WHEN/THEN] A service item without coordinates clears the ones of the previous service item.
        ServiceItemLine.Validate("Service Item No.", ItemWithoutCoordinates."No.");
        Assert.AreEqual('', ServiceItemLine."BYD GPS Coordinates", 'Coordinates of the previous service item must not stay.');
    end;

    [Test]
    procedure CoordinatesTypedOnTheLineStayWithoutServiceItemCoordinates()
    var
        Customer: Record Customer;
        ServiceItem: Record "Service Item";
        OtherServiceItem: Record "Service Item";
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
    begin
        // [GIVEN] A line whose coordinates were typed on the line, and service items without coordinates.
        LibrarySales.CreateCustomer(Customer);
        LibraryService.CreateServiceItem(ServiceItem, Customer."No.");
        LibraryService.CreateServiceItem(OtherServiceItem, Customer."No.");
        LibraryService.CreateServiceHeader(ServiceHeader, ServiceHeader."Document Type"::Order, Customer."No.");
        LibraryService.CreateServiceItemLine(ServiceItemLine, ServiceHeader, ServiceItem."No.");
        SetCoordinates(ServiceItemLine, '52.52, 13.405');

        // [WHEN] Another service item without coordinates is entered.
        ServiceItemLine.Validate("Service Item No.", OtherServiceItem."No.");

        // [THEN] The typed coordinates stay.
        Assert.AreEqual('52.52, 13.405', ServiceItemLine."BYD GPS Coordinates", 'Coordinates typed on the line must stay.');
    end;

    local procedure CreateServiceItemWithCoordinates(var ServiceItem: Record "Service Item"; CustomerNo: Code[20]; Coordinates: Text)
    begin
        LibraryService.CreateServiceItem(ServiceItem, CustomerNo);
        ServiceItem.Validate("BYD GPS Coordinates", Coordinates);
        ServiceItem.Modify(false);
    end;

    local procedure SetCoordinates(var ServiceItemLine: Record "Service Item Line"; Coordinates: Text)
    begin
        ServiceItemLine.Get(ServiceItemLine."Document Type", ServiceItemLine."Document No.", ServiceItemLine."Line No.");
        ServiceItemLine.Validate("BYD GPS Coordinates", Coordinates);
        ServiceItemLine.Modify(false);
    end;

    local procedure CreateWorksheetWithLineAddress(var ServiceHeader: Record "Service Header"; var ServiceItemLine: Record "Service Item Line"; var Allocation: Record "Service Order Allocation")
    var
        Customer: Record Customer;
        ServiceItem: Record "Service Item";
        Resource: Record Resource;
    begin
        LibrarySales.CreateCustomer(Customer);
        LibraryService.CreateServiceItem(ServiceItem, Customer."No.");
        LibraryService.CreateServiceHeader(ServiceHeader, ServiceHeader."Document Type"::Order, Customer."No.");
        LibraryService.CreateServiceItemLine(ServiceItemLine, ServiceHeader, ServiceItem."No.");
        LibraryResource.CreateResourceNew(Resource);
        Allocation.Init();
        Allocation.Validate("Document Type", ServiceHeader."Document Type");
        Allocation.Validate("Document No.", ServiceHeader."No.");
        Allocation.Validate("Service Item Line No.", ServiceItemLine."Line No.");
        Allocation.Validate("Resource No.", Resource."No.");
        Allocation.Validate("Allocation Date", WorkDate());
        Allocation.Validate("Starting Time", 080000T);
        Allocation.Validate("Finishing Time", 170000T);
        Allocation.Insert(true);

        ServiceHeader."Ship-to Name" := 'Header destination';
        ServiceHeader."Ship-to Address" := 'Header Street 1';
        ServiceHeader.Modify(false);

        ServiceItemLine.Get(ServiceItemLine."Document Type", ServiceItemLine."Document No.", ServiceItemLine."Line No.");
        ServiceItemLine."BYD SAT Address" := 'Line Street 42';
        ServiceItemLine."BYD SAT Address 2" := 'Hall 3';
        ServiceItemLine."BYD SAT Post Code" := '12345';
        ServiceItemLine."BYD SAT City" := 'Line City';
        ServiceItemLine."BYD SAT Country/Region Code" := 'DE';
        ServiceItemLine.Modify(false);
    end;

    local procedure ClearLineAddress(var ServiceItemLine: Record "Service Item Line")
    begin
        ServiceItemLine.Get(ServiceItemLine."Document Type", ServiceItemLine."Document No.", ServiceItemLine."Line No.");
        ServiceItemLine."BYD SAT Address" := '';
        ServiceItemLine."BYD SAT Address 2" := '';
        ServiceItemLine."BYD SAT Post Code" := '';
        ServiceItemLine."BYD SAT City" := '';
        ServiceItemLine."BYD SAT Country/Region Code" := '';
        ServiceItemLine.Modify(false);
    end;

    local procedure OpenWorksheet(WorksheetId: Guid; var TempWorksheet: Record "BYD MS Worksheet" temporary)
    begin
        WorksheetRepository.GetOne(WorksheetId, TempWorksheet);
        // The API page changes the record it is about to send; keep that change so the test can read it back.
        if TempWorksheet.FindFirst() then begin
            GPSWorksheetAddress.ApplyLineAddress(TempWorksheet);
            TempWorksheet.Modify(false);
        end;
    end;

    local procedure UseAddressRepository(Repository: Enum "BYD MS Address Repository")
    var
        Setup: Record "BYD MS Setup";
    begin
        if not Setup.Get() then begin
            Setup.Init();
            Setup.Insert(false);
        end;
        Setup."Address Repository" := Repository;
        Setup.Modify(false);
    end;

    local procedure GetAddress(AddressId: Guid; var TempAddress: Record "BYD MS Address" temporary)
    var
        Setup: Codeunit "BYD MS Setup";
        AddressRepository: Interface "BYD MS Address Repository";
    begin
        AddressRepository := Setup.GetAddressRepository();
        AddressRepository.GetOne(AddressId, TempAddress);
    end;

    local procedure AssertLineAddress(var TempAddress: Record "BYD MS Address" temporary; AddressId: Guid)
    begin
        Assert.IsTrue(TempAddress.Get(AddressId), 'The line address must be available.');
        Assert.AreEqual('Header destination', TempAddress.Name, 'Without a ship-to code the name comes from the order.');
        Assert.AreEqual('Line Street 42, Hall 3', TempAddress.Street, 'The street must come from the line address.');
        Assert.AreEqual('Line City', TempAddress.City, 'The city must come from the line address.');
        Assert.AreEqual('12345', TempAddress.PostalCode, 'The postal code must come from the line address.');
        Assert.AreEqual('DE', TempAddress.Country, 'The country must come from the line address.');
    end;
}
