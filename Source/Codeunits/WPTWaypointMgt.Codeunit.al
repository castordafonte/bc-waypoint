codeunit 88000 "WPT Waypoint Mgt."
{
    var
        RecordNotFoundTxt: Label 'Record not found', Comment = 'ESP="Registro no encontrado"';
        FieldNotFoundTxt: Label 'Field not found', Comment = 'ESP="Campo no encontrado"';
        PassedTxt: Label 'OK', Comment = 'ESP="Correcto"';
        PendingTxt: Label 'Pending', Comment = 'ESP="Pendiente"';
        NoPageErr: Label 'The step %1 has no page to open.', Comment = 'ESP="El paso %1 no tiene página para abrir.", %1 = Step caption';
        RecordToDefaultNotFoundErr: Label 'The record for step %1 does not exist. Open the page and create it before applying default values.', Comment = 'ESP="El registro del paso %1 no existe. Abra la página y créelo antes de aplicar valores por defecto.", %1 = Step caption';
        InvalidDefaultFieldErr: Label 'The field %1 configured for step %2 does not exist in table %3.', Comment = 'ESP="El campo %1 configurado para el paso %2 no existe en la tabla %3.", %1 = Field number, %2 = Step caption, %3 = Table ID';
        InvalidDefaultErr: Label 'The default value %1 is not valid for the field %2.', Comment = 'ESP="El valor por defecto %1 no es válido para el campo %2.", %1 = Default value, %2 = Field caption';
        UnsupportedTypeErr: Label 'Default values are not supported for fields of type %1 (field %2).', Comment = 'ESP="No se admiten valores por defecto para campos de tipo %1 (campo %2).", %1 = Field type, %2 = Field caption';

    /// <summary>
    /// Finds the record that the step checks: the first record of the step table that matches the record view.
    /// </summary>
    procedure FindTargetRecord(Waypoint: Record "WPT Waypoint"; var RecRef: RecordRef): Boolean
    begin
        if Waypoint."Table ID" = 0 then
            exit(false);
        if RecRef.Number() <> 0 then
            RecRef.Close();
        RecRef.Open(Waypoint."Table ID");
        if Waypoint."Record View" <> '' then
            RecRef.SetView(Waypoint."Record View");
        exit(RecRef.FindFirst());
    end;

    /// <summary>
    /// Evaluates every field line of the step and fills the status buffer. Returns the number of checks that are not met.
    /// </summary>
    procedure BuildFieldStatus(Waypoint: Record "WPT Waypoint"; var FieldStatus: Record "WPT Field Status Buffer") PendingCount: Integer
    var
        WaypointField: Record "WPT Waypoint Field";
        RecRef: RecordRef;
        FldRef: FieldRef;
        RecordFound: Boolean;
    begin
        FieldStatus.Reset();
        FieldStatus.DeleteAll();
        RecordFound := FindTargetRecord(Waypoint, RecRef);

        WaypointField.SetLoadFields("Line No.", "Field No.", "Field Caption", Check, Suggestion, "Default Value");
        WaypointField.SetRange("Route Code", Waypoint."Route Code");
        WaypointField.SetRange("Step No.", Waypoint."Step No.");
        if WaypointField.FindSet() then
            repeat
                FieldStatus.Init();
                FieldStatus."Line No." := WaypointField."Line No.";
                FieldStatus."Field Caption" := WaypointField."Field Caption";
                FieldStatus.Check := WaypointField.Check;
                FieldStatus.Suggestion := WaypointField.Suggestion;
                FieldStatus."Default Value" := WaypointField."Default Value";

                if not RecordFound then begin
                    FieldStatus."Current Value" := RecordNotFoundTxt;
                    FieldStatus.Passed := WaypointField.Check = WaypointField.Check::None;
                end else
                    if (WaypointField."Field No." <> 0) and not RecRef.FieldExist(WaypointField."Field No.") then begin
                        FieldStatus."Current Value" := FieldNotFoundTxt;
                        FieldStatus.Passed := false;
                    end else begin
                        if WaypointField."Field No." <> 0 then begin
                            FldRef := RecRef.Field(WaypointField."Field No.");
                            FieldStatus."Field Caption" := CopyStr(FldRef.Caption(), 1, MaxStrLen(FieldStatus."Field Caption"));
                            FieldStatus."Current Value" := CopyStr(Format(FldRef.Value()), 1, MaxStrLen(FieldStatus."Current Value"));
                        end;
                        FieldStatus.Passed := IsCheckPassed(RecRef, WaypointField);
                    end;

                if FieldStatus.Passed then
                    FieldStatus.Status := PassedTxt
                else begin
                    FieldStatus.Status := PendingTxt;
                    PendingCount += 1;
                end;
                FieldStatus.Insert();
            until WaypointField.Next() = 0;
    end;

    procedure HasDefaults(Waypoint: Record "WPT Waypoint"): Boolean
    var
        WaypointField: Record "WPT Waypoint Field";
    begin
        WaypointField.SetRange("Route Code", Waypoint."Route Code");
        WaypointField.SetRange("Step No.", Waypoint."Step No.");
        WaypointField.SetRange("Apply Default", true);
        exit(not WaypointField.IsEmpty());
    end;

    /// <summary>
    /// Writes the configured default values into the fields of the step record that are still blank.
    /// Fields that already have a value are never overwritten. Returns the number of values written.
    /// </summary>
    procedure ApplyDefaults(Waypoint: Record "WPT Waypoint") AppliedCount: Integer
    var
        WaypointField: Record "WPT Waypoint Field";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Waypoint.TestField("Table ID");
        if not FindTargetRecord(Waypoint, RecRef) then
            Error(RecordToDefaultNotFoundErr, Waypoint.Caption);

        WaypointField.SetLoadFields("Field No.", "Default Value", "Apply Default", Check);
        WaypointField.SetRange("Route Code", Waypoint."Route Code");
        WaypointField.SetRange("Step No.", Waypoint."Step No.");
        WaypointField.SetRange("Apply Default", true);
        // With Not Equals the default value is the forbidden value.
        WaypointField.SetFilter(Check, '<>%1', WaypointField.Check::"Not Equals");
        if WaypointField.FindSet() then
            repeat
                if (WaypointField."Field No." <> 0) and RecRef.FieldExist(WaypointField."Field No.") then begin
                    FldRef := RecRef.Field(WaypointField."Field No.");
                    if IsBlank(FldRef) then begin
                        SetFieldValue(FldRef, WaypointField."Default Value");
                        AppliedCount += 1;
                    end;
                end else
                    Error(InvalidDefaultFieldErr, WaypointField."Field No.", Waypoint.Caption, Waypoint."Table ID");
            until WaypointField.Next() = 0;

        if AppliedCount > 0 then
            RecRef.Modify(true);
    end;

    /// <summary>
    /// Opens the page of the step. When the page shows the step table and a record view is set, the page opens on that record.
    /// </summary>
    procedure OpenWaypointPage(Waypoint: Record "WPT Waypoint")
    var
        RecRef: RecordRef;
        RecVariant: Variant;
    begin
        if Waypoint."Page ID" = 0 then
            Error(NoPageErr, Waypoint.Caption);

        if (Waypoint."Record View" <> '') and PageUsesTable(Waypoint."Page ID", Waypoint."Table ID") then
            if FindTargetRecord(Waypoint, RecRef) then begin
                RecVariant := RecRef;
                Page.RunModal(Waypoint."Page ID", RecVariant);
                exit;
            end;

        Page.RunModal(Waypoint."Page ID");
    end;

    local procedure PageUsesTable(PageId: Integer; TableId: Integer): Boolean
    var
        PageMetadata: Record "Page Metadata";
    begin
        if TableId = 0 then
            exit(false);
        if not PageMetadata.Get(PageId) then
            exit(false);
        exit(PageMetadata.SourceTable = TableId);
    end;

    local procedure IsCheckPassed(var RecRef: RecordRef; WaypointField: Record "WPT Waypoint Field"): Boolean
    var
        FldRef: FieldRef;
        Passed: Boolean;
        Handled: Boolean;
    begin
        OnIsCheckPassed(RecRef, WaypointField, Passed, Handled);
        if Handled then
            exit(Passed);

        case WaypointField.Check of
            WaypointField.Check::None,
            WaypointField.Check::"Record Exists":
                // The record was found before calling this procedure.
                exit(true);
        end;

        if WaypointField."Field No." = 0 then
            exit(false);
        FldRef := RecRef.Field(WaypointField."Field No.");

        case WaypointField.Check of
            WaypointField.Check::"Not Blank":
                exit(not IsBlank(FldRef));
            WaypointField.Check::Equals:
                exit(ValueMatches(FldRef, WaypointField."Default Value"));
            WaypointField.Check::"Not Equals":
                exit(not ValueMatches(FldRef, WaypointField."Default Value"));
        end;
        exit(true);
    end;

    local procedure IsBlank(FldRef: FieldRef): Boolean
    var
        HasValue: Boolean;
    begin
        // TestField knows what "blank" means for every field type: empty text, zero, false, 0D...
        HasValue := TryTestField(FldRef);
        ClearLastError();
        exit(not HasValue);
    end;

    [TryFunction]
    local procedure TryTestField(FldRef: FieldRef)
    begin
        FldRef.TestField();
    end;

    local procedure ValueMatches(FldRef: FieldRef; ExpectedValue: Text): Boolean
    begin
        // Compare both the display value (captions, local formats) and the XML format (option names, ISO dates).
        if UpperCase(Format(FldRef.Value())) = UpperCase(ExpectedValue) then
            exit(true);
        exit(UpperCase(Format(FldRef.Value(), 0, 9)) = UpperCase(ExpectedValue));
    end;

    local procedure SetFieldValue(FldRef: FieldRef; ValueText: Text)
    var
        DateFormulaValue: DateFormula;
        BoolValue: Boolean;
        IntValue: Integer;
        BigIntValue: BigInteger;
        DecValue: Decimal;
        DateValue: Date;
        TimeValue: Time;
        DateTimeValue: DateTime;
        DurationValue: Duration;
        GuidValue: Guid;
    begin
        case FldRef.Type() of
            FieldType::Code,
            FieldType::Text:
                FldRef.Validate(CopyStr(ValueText, 1, FldRef.Length()));
            FieldType::Option:
                FldRef.Validate(GetOptionOrdinal(FldRef, ValueText));
            FieldType::Boolean:
                begin
                    if not Evaluate(BoolValue, ValueText) then
                        Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(BoolValue);
                end;
            FieldType::Integer:
                begin
                    if not Evaluate(IntValue, ValueText) then
                        Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(IntValue);
                end;
            FieldType::BigInteger:
                begin
                    if not Evaluate(BigIntValue, ValueText) then
                        Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(BigIntValue);
                end;
            FieldType::Decimal:
                begin
                    if not Evaluate(DecValue, ValueText) then
                        if not Evaluate(DecValue, ValueText, 9) then
                            Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(DecValue);
                end;
            FieldType::Date:
                begin
                    if not Evaluate(DateValue, ValueText) then
                        if not Evaluate(DateValue, ValueText, 9) then
                            Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(DateValue);
                end;
            FieldType::Time:
                begin
                    if not Evaluate(TimeValue, ValueText) then
                        Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(TimeValue);
                end;
            FieldType::DateTime:
                begin
                    if not Evaluate(DateTimeValue, ValueText) then
                        if not Evaluate(DateTimeValue, ValueText, 9) then
                            Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(DateTimeValue);
                end;
            FieldType::DateFormula:
                begin
                    if not Evaluate(DateFormulaValue, ValueText) then
                        Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(DateFormulaValue);
                end;
            FieldType::Duration:
                begin
                    if not Evaluate(DurationValue, ValueText) then
                        Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(DurationValue);
                end;
            FieldType::Guid:
                begin
                    if not Evaluate(GuidValue, ValueText) then
                        Error(InvalidDefaultErr, ValueText, FldRef.Caption());
                    FldRef.Validate(GuidValue);
                end;
            else
                Error(UnsupportedTypeErr, FldRef.Type(), FldRef.Caption());
        end;
    end;

    local procedure GetOptionOrdinal(FldRef: FieldRef; ValueText: Text): Integer
    var
        Index: Integer;
        Ordinal: Integer;
    begin
        // Accept the option name, its caption or its ordinal number.
        for Index := 1 to FldRef.EnumValueCount() do
            if (UpperCase(FldRef.GetEnumValueName(Index)) = UpperCase(ValueText)) or
               (UpperCase(FldRef.GetEnumValueCaption(Index)) = UpperCase(ValueText))
            then
                exit(FldRef.GetEnumValueOrdinal(Index));

        if Evaluate(Ordinal, ValueText) then
            exit(Ordinal);
        Error(InvalidDefaultErr, ValueText, FldRef.Caption());
    end;

    /// <summary>
    /// Lets other extensions evaluate their own values of the extensible WPT Field Check enum.
    /// </summary>
    [IntegrationEvent(false, false)]
    local procedure OnIsCheckPassed(var RecRef: RecordRef; WaypointField: Record "WPT Waypoint Field"; var Passed: Boolean; var Handled: Boolean)
    begin
    end;
}
