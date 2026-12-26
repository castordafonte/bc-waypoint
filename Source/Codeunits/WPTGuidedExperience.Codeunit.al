codeunit 88001 "WPT Guided Experience"
{
    var
        RunRoutesTitleTxt: Label 'Run Waypoint wizards', Comment = 'ESP="Ejecutar asistentes Waypoint"';
        RunRoutesShortTitleTxt: Label 'Waypoint wizards', Comment = 'ESP="Asistentes Waypoint"', MaxLength = 50;
        RunRoutesDescriptionTxt: Label 'Run the configurable setup wizards defined with Waypoint and see which ones are completed.', Comment = 'ESP="Ejecute los asistentes de configuración definidos con Waypoint y vea cuáles están completados."', MaxLength = 1024;
        CreateRouteTitleTxt: Label 'Create a Waypoint wizard', Comment = 'ESP="Crear un asistente Waypoint"';
        CreateRouteShortTitleTxt: Label 'Create Waypoint wizard', Comment = 'ESP="Crear asistente Waypoint"', MaxLength = 50;
        CreateRouteDescriptionTxt: Label 'Build a setup wizard without code: choose the pages to open, the fields to check and the default values to apply.', Comment = 'ESP="Cree un asistente de configuración sin código: elija las páginas que se abren, los campos que se comprueban y los valores por defecto que se aplican."', MaxLength = 1024;
        HelpUrlTxt: Label 'https://github.com/castordafonte/bc-waypoint', Locked = true, MaxLength = 250;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Guided Experience", 'OnRegisterAssistedSetup', '', false, false)]
    local procedure OnRegisterAssistedSetup()
    var
        GuidedExperience: Codeunit "Guided Experience";
    begin
        // Guided Experience allows one Assisted Setup entry per page, so all routes share the Route List entry.
        GuidedExperience.InsertAssistedSetup(
            RunRoutesTitleTxt, RunRoutesShortTitleTxt, RunRoutesDescriptionTxt, 5,
            ObjectType::Page, Page::"WPT Route List",
            Enum::"Assisted Setup Group"::"WPT Waypoint", '', Enum::"Video Category"::Uncategorized, HelpUrlTxt);
        GuidedExperience.InsertAssistedSetup(
            CreateRouteTitleTxt, CreateRouteShortTitleTxt, CreateRouteDescriptionTxt, 10,
            ObjectType::Page, Page::"WPT Route Setup Wizard",
            Enum::"Assisted Setup Group"::"WPT Waypoint", '', Enum::"Video Category"::Uncategorized, HelpUrlTxt);
    end;

    /// <summary>
    /// Marks the Run Waypoint wizards entry as completed when every enabled route has been finished.
    /// </summary>
    procedure UpdateRouteListCompletion()
    var
        Route: Record "WPT Route";
        GuidedExperience: Codeunit "Guided Experience";
    begin
        Route.SetRange(Enabled, true);
        if Route.IsEmpty() then
            exit;
        Route.SetRange(Completed, false);
        if Route.IsEmpty() then
            GuidedExperience.CompleteAssistedSetup(ObjectType::Page, Page::"WPT Route List");
    end;

    procedure CompleteRouteSetupWizard()
    var
        GuidedExperience: Codeunit "Guided Experience";
    begin
        GuidedExperience.CompleteAssistedSetup(ObjectType::Page, Page::"WPT Route Setup Wizard");
    end;
}
