codeunit 89000 "WPT Route Exchange Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        RecordViewFilterTxt: Label 'WHERE(Code=CONST(%1))', Locked = true;

    [Test]
    procedure ImportedRouteIsAlwaysDisabled()
    var
        Route: Record "WPT Route";
        RouteExchange: Codeunit "WPT Route Exchange";
        RouteJson: JsonObject;
        RouteCode: Code[20];
    begin
        // Given
        RouteJson := BuildRouteJson('WPT-IMPORT-OFF', 'TARGET', 'Imported value', true);
        RouteJson.Replace('enabled', true);

        // When
        RouteCode := RouteExchange.JsonToRoute(RouteJson);

        // Then
        Assert.AreEqual('WPT-IMPORT-OFF', RouteCode, 'The imported route code changed.');
        Route.Get(RouteCode);
        Assert.IsFalse(Route.Enabled, 'An imported route must always be disabled.');
    end;

    [Test]
    procedure InvalidImportKeepsExistingRouteIntact()
    var
        ExistingRoute: Record "WPT Route";
        RouteExchange: Codeunit "WPT Route Exchange";
        RouteJson: JsonObject;
    begin
        // Given
        ExistingRoute.Init();
        ExistingRoute.Code := 'WPT-ATOMIC';
        ExistingRoute.Description := 'Original description';
        ExistingRoute.Insert();
        Commit();
        RouteJson := BuildRouteJson(ExistingRoute.Code, 'TARGET', 'Replacement', true);
        AddDuplicateField(RouteJson);

        // When
        asserterror RouteExchange.JsonToRoute(RouteJson);

        // Then
        ExistingRoute.Get('WPT-ATOMIC');
        Assert.AreEqual('Original description', ExistingRoute.Description, 'An invalid import partially replaced an existing route.');
        ExistingRoute.Delete(true);
        Commit();
    end;

    [Test]
    procedure UnsupportedSchemaIsRejectedWithoutCreatingRoute()
    var
        Route: Record "WPT Route";
        RouteExchange: Codeunit "WPT Route Exchange";
        RouteJson: JsonObject;
    begin
        // Given
        RouteJson := BuildRouteJson('WPT-SCHEMA', '', '', false);
        RouteJson.Replace('schemaVersion', 999);

        // When
        asserterror RouteExchange.JsonToRoute(RouteJson);

        // Then
        Assert.IsFalse(Route.Get('WPT-SCHEMA'), 'An unsupported schema created a route.');
    end;

    [Test]
    procedure WrongSchemaTypeIsRejected()
    var
        Route: Record "WPT Route";
        RouteExchange: Codeunit "WPT Route Exchange";
        RouteJson: JsonObject;
    begin
        // Given
        RouteJson := BuildRouteJson('WPT-SCHEMA-TYPE', '', '', false);
        RouteJson.Replace('schemaVersion', '1');

        // When
        asserterror RouteExchange.JsonToRoute(RouteJson);

        // Then
        Assert.IsFalse(Route.Get('WPT-SCHEMA-TYPE'), 'A schema version with the wrong JSON type created a route.');
    end;

    [Test]
    procedure InvalidRecordViewIsRejected()
    var
        Route: Record "WPT Route";
        RouteExchange: Codeunit "WPT Route Exchange";
        RouteJson: JsonObject;
        WaypointJson: JsonObject;
        WaypointToken: JsonToken;
        Waypoints: JsonArray;
    begin
        // Given
        RouteJson := BuildRouteJson('WPT-VIEW', '', '', false);
        RouteJson.Get('waypoints', WaypointToken);
        Waypoints := WaypointToken.AsArray();
        Waypoints.Get(0, WaypointToken);
        WaypointJson := WaypointToken.AsObject();
        WaypointJson.Replace('recordView', 'WHERE(UnknownField=CONST(VALUE))');
        Waypoints.RemoveAt(0);
        Waypoints.Add(WaypointJson);
        RouteJson.Replace('waypoints', Waypoints);

        // When
        asserterror RouteExchange.JsonToRoute(RouteJson);

        // Then
        Assert.IsFalse(Route.Get('WPT-VIEW'), 'An invalid record view created a route.');
    end;

    [Test]
    procedure UnknownObjectIsRejected()
    var
        Route: Record "WPT Route";
        RouteExchange: Codeunit "WPT Route Exchange";
        Waypoints: JsonArray;
        Waypoint: JsonObject;
        RouteJson: JsonObject;
        RouteToken: JsonToken;
    begin
        // Given
        RouteJson := BuildRouteJson('WPT-IDS', '', '', false);
        RouteJson.Get('waypoints', RouteToken);
        Waypoints := RouteToken.AsArray();
        Waypoint := BuildWaypointJson(2, '', '', false);
        Waypoint.Replace('tableId', 2147483647);
        Waypoints.Add(Waypoint);
        RouteJson.Replace('waypoints', Waypoints);

        // When
        asserterror RouteExchange.JsonToRoute(RouteJson);

        // Then
        Assert.IsFalse(Route.Get('WPT-IDS'), 'An import with an unknown object created a route.');
    end;

    [Test]
    procedure DuplicateStepIsRejected()
    var
        Route: Record "WPT Route";
        RouteExchange: Codeunit "WPT Route Exchange";
        Waypoints: JsonArray;
        RouteJson: JsonObject;
        RouteToken: JsonToken;
    begin
        // Given
        RouteJson := BuildRouteJson('WPT-DUP-STEP', '', '', false);
        RouteJson.Get('waypoints', RouteToken);
        Waypoints := RouteToken.AsArray();
        Waypoints.Add(BuildWaypointJson(1, '', '', false));
        RouteJson.Replace('waypoints', Waypoints);

        // When
        asserterror RouteExchange.JsonToRoute(RouteJson);

        // Then
        Assert.IsFalse(Route.Get('WPT-DUP-STEP'), 'An import with a duplicate step created a route.');
    end;

    [Test]
    procedure ApplyingDefaultsDoesNotOverwriteExistingValue()
    var
        ConfigRoute: Record "WPT Route";
        TargetRoute: Record "WPT Route";
        Waypoint: Record "WPT Waypoint";
        WaypointMgt: Codeunit "WPT Waypoint Mgt.";
        AppliedCount: Integer;
    begin
        // Given
        CreateTargetRoute('WPT-TARGET-1', 'Existing value', TargetRoute);
        CreateDefaultWaypoint('WPT-DEFAULT-1', TargetRoute.Code, 'New value', ConfigRoute, Waypoint);

        // When
        AppliedCount := WaypointMgt.ApplyDefaults(Waypoint);

        // Then
        TargetRoute.Get('WPT-TARGET-1');
        Assert.AreEqual(0, AppliedCount, 'A non-blank field was counted as changed.');
        Assert.AreEqual('Existing value', TargetRoute.Description, 'Apply Defaults overwrote an existing value.');
    end;

    [Test]
    procedure ApplyingDefaultsUsesSelectedExistingRecordOnly()
    var
        ConfigRoute: Record "WPT Route";
        FirstTarget: Record "WPT Route";
        SelectedTarget: Record "WPT Route";
        Waypoint: Record "WPT Waypoint";
        WaypointMgt: Codeunit "WPT Waypoint Mgt.";
    begin
        // Given
        CreateTargetRoute('WPT-TARGET-A', '', FirstTarget);
        CreateTargetRoute('WPT-TARGET-B', '', SelectedTarget);
        CreateDefaultWaypoint('WPT-DEFAULT-2', SelectedTarget.Code, 'Selected value', ConfigRoute, Waypoint);

        // When
        WaypointMgt.ApplyDefaults(Waypoint);

        // Then
        FirstTarget.Get('WPT-TARGET-A');
        SelectedTarget.Get('WPT-TARGET-B');
        Assert.AreEqual('', FirstTarget.Description, 'Apply Defaults changed a record outside recordView.');
        Assert.AreEqual('Selected value', SelectedTarget.Description, 'Apply Defaults did not update the selected record.');
    end;

    [Test]
    procedure ApplyingDefaultsDoesNotCreateMissingRecord()
    var
        ConfigRoute: Record "WPT Route";
        MissingTarget: Record "WPT Route";
        Waypoint: Record "WPT Waypoint";
        WaypointMgt: Codeunit "WPT Waypoint Mgt.";
    begin
        // Given
        CreateDefaultWaypoint('WPT-DEFAULT-3', 'WPT-MISSING', 'Must not be inserted', ConfigRoute, Waypoint);

        // When
        asserterror WaypointMgt.ApplyDefaults(Waypoint);

        // Then
        Assert.IsFalse(MissingTarget.Get('WPT-MISSING'), 'Apply Defaults created a missing setup record.');
    end;

    local procedure BuildRouteJson(RouteCode: Code[20]; RecordView: Text; DefaultValue: Text; ApplyDefault: Boolean) RouteJson: JsonObject
    var
        Waypoints: JsonArray;
    begin
        RouteJson.Add('schemaVersion', 1);
        RouteJson.Add('code', RouteCode);
        RouteJson.Add('description', 'Imported route');
        RouteJson.Add('instructionalText', '');
        RouteJson.Add('enabled', true);
        Waypoints.Add(BuildWaypointJson(1, RecordView, DefaultValue, ApplyDefault));
        RouteJson.Add('waypoints', Waypoints);
    end;

    local procedure BuildWaypointJson(StepNo: Integer; RecordView: Text; DefaultValue: Text; ApplyDefault: Boolean) WaypointJson: JsonObject
    var
        Route: Record "WPT Route";
        Fields: JsonArray;
        FieldJson: JsonObject;
    begin
        FieldJson.Add('lineNo', 10000);
        FieldJson.Add('fieldNo', Route.FieldNo(Description));
        FieldJson.Add('check', Enum::"WPT Field Check"::Equals.AsInteger());
        FieldJson.Add('suggestion', '');
        FieldJson.Add('defaultValue', DefaultValue);
        FieldJson.Add('applyDefault', ApplyDefault);
        Fields.Add(FieldJson);

        WaypointJson.Add('stepNo', StepNo);
        WaypointJson.Add('caption', 'Waypoint');
        WaypointJson.Add('instructionalText', '');
        WaypointJson.Add('pageId', Page::"WPT Route List");
        WaypointJson.Add('tableId', Database::"WPT Route");
        WaypointJson.Add('recordView', GetRecordView(RecordView));
        WaypointJson.Add('fields', Fields);
    end;

    local procedure AddDuplicateField(var RouteJson: JsonObject)
    var
        WaypointToken: JsonToken;
        FieldToken: JsonToken;
        Waypoints: JsonArray;
        Fields: JsonArray;
        WaypointJson: JsonObject;
    begin
        RouteJson.Get('waypoints', WaypointToken);
        Waypoints := WaypointToken.AsArray();
        Waypoints.Get(0, WaypointToken);
        WaypointJson := WaypointToken.AsObject();
        WaypointJson.Get('fields', FieldToken);
        Fields := FieldToken.AsArray();
        Fields.Get(0, FieldToken);
        Fields.Add(FieldToken.AsObject());
        WaypointJson.Replace('fields', Fields);
        Waypoints.RemoveAt(0);
        Waypoints.Add(WaypointJson);
        RouteJson.Replace('waypoints', Waypoints);
    end;

    local procedure GetRecordView(RouteCode: Text): Text
    begin
        if RouteCode = '' then
            exit('');
        exit(StrSubstNo(RecordViewFilterTxt, RouteCode));
    end;

    local procedure CreateTargetRoute(RouteCode: Code[20]; Description: Text; var Route: Record "WPT Route")
    begin
        Route.Init();
        Route.Code := RouteCode;
        Route.Description := CopyStr(Description, 1, MaxStrLen(Route.Description));
        Route.Insert();
    end;

    local procedure CreateDefaultWaypoint(ConfigCode: Code[20]; TargetCode: Code[20]; DefaultValue: Text; var ConfigRoute: Record "WPT Route"; var Waypoint: Record "WPT Waypoint")
    var
        TargetRoute: Record "WPT Route";
        WaypointField: Record "WPT Waypoint Field";
    begin
        ConfigRoute.Init();
        ConfigRoute.Code := ConfigCode;
        ConfigRoute.Description := 'Defaults configuration';
        ConfigRoute.Insert();

        Waypoint.Init();
        Waypoint."Route Code" := ConfigRoute.Code;
        Waypoint."Step No." := 1;
        Waypoint.Caption := 'Default target';
        Waypoint.Validate("Table ID", Database::"WPT Route");
        Waypoint."Record View" := CopyStr(GetRecordView(TargetCode), 1, MaxStrLen(Waypoint."Record View"));
        Waypoint.Insert();

        WaypointField.Init();
        WaypointField."Route Code" := Waypoint."Route Code";
        WaypointField."Step No." := Waypoint."Step No.";
        WaypointField."Line No." := 10000;
        WaypointField."Table ID" := Waypoint."Table ID";
        WaypointField.Validate("Field No.", TargetRoute.FieldNo(Description));
        WaypointField.Check := WaypointField.Check::Equals;
        WaypointField."Default Value" := CopyStr(DefaultValue, 1, MaxStrLen(WaypointField."Default Value"));
        WaypointField."Apply Default" := true;
        WaypointField.Insert();
    end;
}
