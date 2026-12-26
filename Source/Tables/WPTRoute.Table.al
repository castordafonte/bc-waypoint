table 88000 "WPT Route"
{
    Caption = 'Waypoint Wizard', Comment = 'ESP="Asistente Waypoint"';
    DataClassification = CustomerContent;
    LookupPageId = "WPT Route List";
    DrillDownPageId = "WPT Route List";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code', Comment = 'ESP="Código"';
            ToolTip = 'Specifies the unique code of the wizard.', Comment = 'ESP="Especifica el código único del asistente."';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description', Comment = 'ESP="Descripción"';
            ToolTip = 'Specifies the title shown in Assisted Setup and in the wizard header.', Comment = 'ESP="Especifica el título que se muestra en Configuración asistida y en la cabecera del asistente."';
        }
        field(3; "Instructional Text"; Text[2048])
        {
            Caption = 'Instructional Text', Comment = 'ESP="Texto de instrucciones"';
            ToolTip = 'Specifies the welcome text shown on the first step of the wizard.', Comment = 'ESP="Especifica el texto de bienvenida del primer paso del asistente."';
        }
        field(10; Enabled; Boolean)
        {
            Caption = 'Enabled', Comment = 'ESP="Habilitado"';
            ToolTip = 'Specifies whether the wizard can be run from Assisted Setup.', Comment = 'ESP="Especifica si el asistente se puede ejecutar desde Configuración asistida."';
        }
        field(20; Completed; Boolean)
        {
            Caption = 'Completed', Comment = 'ESP="Completado"';
            ToolTip = 'Specifies whether the wizard has been finished at least once.', Comment = 'ESP="Especifica si el asistente se ha finalizado al menos una vez."';
            Editable = false;
        }
        field(21; "Completed At"; DateTime)
        {
            Caption = 'Completed At', Comment = 'ESP="Completado el"';
            ToolTip = 'Specifies when the wizard was last finished.', Comment = 'ESP="Especifica cuándo se finalizó el asistente por última vez."';
            Editable = false;
        }
        field(22; "Completed By"; Code[50])
        {
            Caption = 'Completed By', Comment = 'ESP="Completado por"';
            ToolTip = 'Specifies the user who last finished the wizard.', Comment = 'ESP="Especifica el usuario que finalizó el asistente por última vez."';
            Editable = false;
            DataClassification = EndUserIdentifiableInformation;
        }
        field(30; "No. of Waypoints"; Integer)
        {
            Caption = 'No. of Waypoints', Comment = 'ESP="Nº de pasos"';
            ToolTip = 'Specifies how many steps the wizard has.', Comment = 'ESP="Especifica cuántos pasos tiene el asistente."';
            FieldClass = FlowField;
            CalcFormula = count("WPT Waypoint" where("Route Code" = field(Code)));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Code", Description, Enabled)
        {
        }
        fieldgroup(Brick; "Code", Description, Completed)
        {
        }
    }

    trigger OnDelete()
    var
        Waypoint: Record "WPT Waypoint";
    begin
        Waypoint.SetRange("Route Code", Code);
        Waypoint.DeleteAll(true);
    end;

    var
        NoWaypointsErr: Label 'The wizard %1 has no steps. Add at least one step before running it.', Comment = 'ESP="El asistente %1 no tiene pasos. Añada al menos un paso antes de ejecutarlo.", %1 = Route code';

    procedure MarkCompleted()
    begin
        Completed := true;
        "Completed At" := CurrentDateTime();
        "Completed By" := CopyStr(UserId(), 1, MaxStrLen("Completed By"));
        Modify();
    end;

    /// <summary>
    /// Runs the route in the generic wizard runner.
    /// </summary>
    procedure RunWizard()
    var
        Route: Record "WPT Route";
    begin
        CalcFields("No. of Waypoints");
        if "No. of Waypoints" = 0 then
            Error(NoWaypointsErr, Code);
        Route.Get(Code);
        Route.SetRecFilter();
        Page.RunModal(Page::"WPT Wizard Runner", Route);
    end;

    /// <summary>
    /// Opens the route in the route setup wizard to change it.
    /// </summary>
    procedure EditWithWizard()
    var
        RouteSetupWizard: Page "WPT Route Setup Wizard";
    begin
        RouteSetupWizard.SetRoute(Code);
        RouteSetupWizard.RunModal();
    end;
}
