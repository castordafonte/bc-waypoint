page 88010 "WPT Wizard Runner"
{
    Caption = 'Waypoint Wizard', Comment = 'ESP="Asistente Waypoint"';
    PageType = NavigatePage;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "WPT Route";
    Editable = false;

    layout
    {
        area(Content)
        {
            group(StandardBanner)
            {
                ShowCaption = false;
                Editable = false;
                Visible = TopBannerVisible and not FinishStepVisible;
                field(MediaResourcesStandard; MediaResourcesStandard."Media Reference")
                {
                    ShowCaption = false;
                    ToolTip = 'Specifies the wizard banner.', Comment = 'ESP="Especifica el banner del asistente."';
                }
            }
            group(FinishedBanner)
            {
                ShowCaption = false;
                Editable = false;
                Visible = TopBannerVisible and FinishStepVisible;
                field(MediaResourcesDone; MediaResourcesDone."Media Reference")
                {
                    ShowCaption = false;
                    ToolTip = 'Specifies the wizard banner.', Comment = 'ESP="Especifica el banner del asistente."';
                }
            }
            group(FinishStep)
            {
                ShowCaption = false;
                Visible = FinishStepVisible;
                group(ThatsIt)
                {
                    Caption = 'That''s it!', Comment = 'ESP="¡Eso es todo!"';
                    InstructionalText = 'Choose Finish to mark this wizard as completed.', Comment = 'ESP="Pulse Finalizar para marcar este asistente como completado."';
                    field(FinishSummaryField; FinishSummaryTxt)
                    {
                        ShowCaption = false;
                        MultiLine = true;
                        StyleExpr = FinishSummaryStyle;
                        ToolTip = 'Specifies whether all checks of the wizard are met.', Comment = 'ESP="Especifica si se cumplen todas las comprobaciones del asistente."';
                    }
                }
            }
            group(WelcomeStep)
            {
                ShowCaption = false;
                Visible = WelcomeStepVisible;
                group(WelcomeHeader)
                {
                    Caption = 'Welcome', Comment = 'ESP="Bienvenido"';
                    field(RouteDescription; Rec.Description)
                    {
                        ShowCaption = false;
                        Style = Strong;
                    }
                    field(RouteInstructions; Rec."Instructional Text")
                    {
                        ShowCaption = false;
                        MultiLine = true;
                        Visible = HasRouteInstructions;
                    }
                }
                group(LetsGo)
                {
                    Caption = 'Let''s go!', Comment = 'ESP="¡Vamos!"';
                    InstructionalText = 'Choose Next to start. On each step you can open the setup page, apply default values and see which fields still need your attention.', Comment = 'ESP="Pulse Siguiente para empezar. En cada paso puede abrir la página de configuración, aplicar valores por defecto y ver qué campos necesitan todavía su atención."';
                    field(StepCountField; StepCountTxt)
                    {
                        ShowCaption = false;
                        ToolTip = 'Specifies how many steps the wizard has.', Comment = 'ESP="Especifica cuántos pasos tiene el asistente."';
                    }
                }
            }
            group(WaypointStep)
            {
                ShowCaption = false;
                Visible = WaypointStepVisible;
                group(WaypointHeader)
                {
                    ShowCaption = false;
                    field(StepProgressField; StepProgressTxt)
                    {
                        ShowCaption = false;
                        Style = Subordinate;
                        ToolTip = 'Specifies the current step.', Comment = 'ESP="Especifica el paso actual."';
                    }
                    field(StepCaptionField; StepCaption)
                    {
                        ShowCaption = false;
                        Style = Strong;
                        ToolTip = 'Specifies the title of the step.', Comment = 'ESP="Especifica el título del paso."';
                    }
                    field(StepInstructionsField; StepInstructions)
                    {
                        ShowCaption = false;
                        MultiLine = true;
                        Visible = HasStepInstructions;
                        ToolTip = 'Specifies what to do on this step.', Comment = 'ESP="Especifica qué hacer en este paso."';
                    }
                }
                group(WaypointPage)
                {
                    Caption = 'Setup Page', Comment = 'ESP="Página de configuración"';
                    InstructionalText = 'Choose Open Page to review or change the setup. The checks are refreshed when you close it.', Comment = 'ESP="Pulse Abrir página para revisar o cambiar la configuración. Las comprobaciones se actualizan al cerrarla."';
                    Visible = StepHasPage;
                    field(StepPageField; StepPageCaption)
                    {
                        Caption = 'Page', Comment = 'ESP="Página"';
                        ToolTip = 'Specifies the page that this step opens. Choose it to open the page.', Comment = 'ESP="Especifica la página que abre este paso. Púlsela para abrirla."';

                        trigger OnDrillDown()
                        begin
                            OpenCurrentPage();
                        end;
                    }
                }
                group(WaypointChecks)
                {
                    Caption = 'Checks', Comment = 'ESP="Comprobaciones"';
                    Visible = StepHasFields;
                    field(StepSummaryField; StepSummaryTxt)
                    {
                        ShowCaption = false;
                        StyleExpr = StepSummaryStyle;
                        ToolTip = 'Specifies how many checks of this step are still pending.', Comment = 'ESP="Especifica cuántas comprobaciones de este paso siguen pendientes."';
                    }
                }
                part(FieldStatus; "WPT Field Status Part")
                {
                    Visible = StepHasFields;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionOpenPage)
            {
                Caption = 'Open Page', Comment = 'ESP="Abrir página"';
                ToolTip = 'Open the setup page of this step.', Comment = 'ESP="Abre la página de configuración de este paso."';
                Image = Setup;
                InFooterBar = true;
                Visible = WaypointStepVisible and StepHasPage;

                trigger OnAction()
                begin
                    OpenCurrentPage();
                end;
            }
            action(ActionApplyDefaults)
            {
                Caption = 'Apply Defaults', Comment = 'ESP="Aplicar valores por defecto"';
                ToolTip = 'Fill the blank fields of this step with their default values. Fields that already have a value are not changed.', Comment = 'ESP="Rellena los campos vacíos de este paso con sus valores por defecto. Los campos que ya tienen valor no se modifican."';
                Image = ApplyTemplate;
                InFooterBar = true;
                Visible = WaypointStepVisible and StepHasDefaults;

                trigger OnAction()
                begin
                    ApplyCurrentDefaults();
                end;
            }
            action(ActionBack)
            {
                Caption = 'Back', Comment = 'ESP="Atrás"';
                ToolTip = 'Go to the previous step.', Comment = 'ESP="Va al paso anterior."';
                Image = PreviousRecord;
                InFooterBar = true;
                Enabled = BackEnabled;

                trigger OnAction()
                begin
                    NextStep(true);
                end;
            }
            action(ActionNext)
            {
                Caption = 'Next', Comment = 'ESP="Siguiente"';
                ToolTip = 'Go to the next step.', Comment = 'ESP="Va al paso siguiente."';
                Image = NextRecord;
                InFooterBar = true;
                Enabled = NextEnabled;

                trigger OnAction()
                begin
                    NextStep(false);
                end;
            }
            action(ActionFinish)
            {
                Caption = 'Finish', Comment = 'ESP="Finalizar"';
                ToolTip = 'Mark the wizard as completed and close it.', Comment = 'ESP="Marca el asistente como completado y lo cierra."';
                Image = Approve;
                InFooterBar = true;
                Enabled = FinishEnabled;

                trigger OnAction()
                begin
                    FinishWizard();
                end;
            }
        }
    }

    var
        TempWaypoint: Record "WPT Waypoint" temporary;
        TempCurrentWaypoint: Record "WPT Waypoint" temporary;
        TempFieldStatus: Record "WPT Field Status Buffer";
        MediaRepositoryDone: Record "Media Repository";
        MediaRepositoryStandard: Record "Media Repository";
        MediaResourcesDone: Record "Media Resources";
        MediaResourcesStandard: Record "Media Resources";
        WaypointMgt: Codeunit "WPT Waypoint Mgt.";
        Step: Integer;
        WaypointCount: Integer;
        TopBannerVisible: Boolean;
        WelcomeStepVisible: Boolean;
        WaypointStepVisible: Boolean;
        FinishStepVisible: Boolean;
        BackEnabled: Boolean;
        NextEnabled: Boolean;
        FinishEnabled: Boolean;
        StepHasPage: Boolean;
        StepHasFields: Boolean;
        StepHasDefaults: Boolean;
        HasRouteInstructions: Boolean;
        HasStepInstructions: Boolean;
        StepCountTxt: Text;
        StepProgressTxt: Text;
        StepCaption: Text;
        StepInstructions: Text;
        StepPageCaption: Text;
        StepSummaryTxt: Text;
        StepSummaryStyle: Text;
        FinishSummaryTxt: Text;
        FinishSummaryStyle: Text;
        NoRouteErr: Label 'Open the wizard from the Waypoint Wizards page.', Comment = 'ESP="Abra el asistente desde la página Asistentes Waypoint."';
        NoWaypointsErr: Label 'The wizard %1 has no steps. Add at least one step before running it.', Comment = 'ESP="El asistente %1 no tiene pasos. Añada al menos un paso antes de ejecutarlo.", %1 = Route code';
        StepCountLbl: Label 'This wizard has %1 steps.', Comment = 'ESP="Este asistente tiene %1 pasos.", %1 = Number of steps';
        StepProgressLbl: Label 'Step %1 of %2', Comment = 'ESP="Paso %1 de %2", %1 = Current step, %2 = Number of steps';
        AllChecksPassedTxt: Label 'All checks passed.', Comment = 'ESP="Todas las comprobaciones son correctas."';
        ChecksPendingLbl: Label '%1 of %2 checks pending.', Comment = 'ESP="%1 de %2 comprobaciones pendientes.", %1 = Pending checks, %2 = Total checks';
        DefaultsAppliedMsg: Label 'Default values applied: %1.', Comment = 'ESP="Valores por defecto aplicados: %1.", %1 = Number of values';
        NoDefaultsAppliedMsg: Label 'No default values were applied. Fields that already have a value are not changed.', Comment = 'ESP="No se ha aplicado ningún valor por defecto. Los campos que ya tienen valor no se modifican."';
        FinishAllPassedTxt: Label 'All checks passed. Your setup is complete.', Comment = 'ESP="Todas las comprobaciones son correctas. La configuración está completa."';
        FinishPendingLbl: Label '%1 checks are still pending. You can finish now and come back later to complete them.', Comment = 'ESP="%1 comprobaciones siguen pendientes. Puede finalizar ahora y volver más tarde para completarlas.", %1 = Pending checks';
        FinishWithPendingQst: Label '%1 checks are still pending. Do you want to finish the wizard anyway?', Comment = 'ESP="%1 comprobaciones siguen pendientes. ¿Desea finalizar el asistente de todos modos?", %1 = Pending checks';

    trigger OnInit()
    begin
        LoadTopBanners();
    end;

    trigger OnOpenPage()
    begin
        if not Rec.Find('=><') then
            Error(NoRouteErr);
        LoadWaypoints();
        if WaypointCount = 0 then
            Error(NoWaypointsErr, Rec.Code);
        StepCountTxt := StrSubstNo(StepCountLbl, WaypointCount);
        HasRouteInstructions := Rec."Instructional Text" <> '';
        Step := 0;
        ShowStep();
    end;

    local procedure LoadWaypoints()
    var
        Waypoint: Record "WPT Waypoint";
    begin
        TempWaypoint.Reset();
        TempWaypoint.DeleteAll();
        Waypoint.SetLoadFields("Step No.", Caption, "Instructional Text", "Page ID", "Page Caption", "Table ID", "Table Caption", "Record View");
        Waypoint.SetRange("Route Code", Rec.Code);
        if Waypoint.FindSet() then
            repeat
                TempWaypoint := Waypoint;
                TempWaypoint.Insert();
            until Waypoint.Next() = 0;
        WaypointCount := TempWaypoint.Count();
    end;

    local procedure NextStep(Backwards: Boolean)
    begin
        if Backwards then
            Step -= 1
        else
            Step += 1;
        ShowStep();
    end;

    local procedure ShowStep()
    begin
        WelcomeStepVisible := Step = 0;
        FinishStepVisible := Step > WaypointCount;
        WaypointStepVisible := not (WelcomeStepVisible or FinishStepVisible);
        BackEnabled := Step > 0;
        NextEnabled := not FinishStepVisible;
        FinishEnabled := FinishStepVisible;

        if WaypointStepVisible then
            LoadCurrentWaypoint();
        if FinishStepVisible then
            BuildFinishSummary();
    end;

    local procedure LoadCurrentWaypoint()
    begin
        TempWaypoint.FindSet();
        if Step > 1 then
            TempWaypoint.Next(Step - 1);
        TempCurrentWaypoint := TempWaypoint;

        StepProgressTxt := StrSubstNo(StepProgressLbl, Step, WaypointCount);
        StepCaption := TempCurrentWaypoint.Caption;
        StepInstructions := TempCurrentWaypoint."Instructional Text";
        HasStepInstructions := StepInstructions <> '';
        StepHasPage := TempCurrentWaypoint."Page ID" <> 0;
        StepPageCaption := TempCurrentWaypoint."Page Caption";
        if StepPageCaption = '' then
            StepPageCaption := Format(TempCurrentWaypoint."Page ID");
        RefreshChecks();
    end;

    local procedure RefreshChecks()
    var
        PendingCount: Integer;
    begin
        PendingCount := WaypointMgt.BuildFieldStatus(TempCurrentWaypoint, TempFieldStatus);
        StepHasFields := not TempFieldStatus.IsEmpty();
        StepHasDefaults := WaypointMgt.HasDefaults(TempCurrentWaypoint);
        if PendingCount = 0 then begin
            StepSummaryTxt := AllChecksPassedTxt;
            StepSummaryStyle := 'Favorable';
        end else begin
            StepSummaryTxt := StrSubstNo(ChecksPendingLbl, PendingCount, TempFieldStatus.Count());
            StepSummaryStyle := 'Unfavorable';
        end;
        CurrPage.FieldStatus.Page.SetLines(TempFieldStatus);
    end;

    local procedure OpenCurrentPage()
    begin
        WaypointMgt.OpenWaypointPage(TempCurrentWaypoint);
        RefreshChecks();
    end;

    local procedure ApplyCurrentDefaults()
    var
        AppliedCount: Integer;
    begin
        AppliedCount := WaypointMgt.ApplyDefaults(TempCurrentWaypoint);
        if AppliedCount = 0 then
            Message(NoDefaultsAppliedMsg)
        else
            Message(DefaultsAppliedMsg, AppliedCount);
        RefreshChecks();
    end;

    local procedure CountPendingChecks() PendingCount: Integer
    var
        TempStatus: Record "WPT Field Status Buffer";
    begin
        if TempWaypoint.FindSet() then
            repeat
                PendingCount += WaypointMgt.BuildFieldStatus(TempWaypoint, TempStatus);
            until TempWaypoint.Next() = 0;
    end;

    local procedure BuildFinishSummary()
    var
        PendingCount: Integer;
    begin
        PendingCount := CountPendingChecks();
        if PendingCount = 0 then begin
            FinishSummaryTxt := FinishAllPassedTxt;
            FinishSummaryStyle := 'Favorable';
        end else begin
            FinishSummaryTxt := StrSubstNo(FinishPendingLbl, PendingCount);
            FinishSummaryStyle := 'Attention';
        end;
    end;

    local procedure FinishWizard()
    var
        WizardCompletion: Codeunit "WPT Wizard Completion";
        WPTGuidedExperience: Codeunit "WPT Guided Experience";
        PendingCount: Integer;
    begin
        PendingCount := CountPendingChecks();
        if PendingCount > 0 then
            if not Confirm(FinishWithPendingQst, false, PendingCount) then
                exit;
        WizardCompletion.Complete(Rec.Code);
        WPTGuidedExperience.UpdateRouteListCompletion();
        CurrPage.Close();
    end;

    local procedure LoadTopBanners()
    begin
        if MediaRepositoryStandard.Get('AssistedSetup-NoText-400px.png', Format(CurrentClientType())) and
           MediaRepositoryDone.Get('AssistedSetupDone-NoText-400px.png', Format(CurrentClientType()))
        then
            if MediaResourcesStandard.Get(MediaRepositoryStandard."Media Resources Ref") and
               MediaResourcesDone.Get(MediaRepositoryDone."Media Resources Ref")
            then
                TopBannerVisible := MediaResourcesDone."Media Reference".HasValue();
    end;
}
