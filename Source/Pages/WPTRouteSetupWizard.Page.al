page 88012 "WPT Route Setup Wizard"
{
    Caption = 'Create a Waypoint Wizard', Comment = 'ESP="Crear un asistente Waypoint"';
    PageType = NavigatePage;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "WPT Route";
    SourceTableTemporary = true;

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
                    InstructionalText = 'Choose Finish to save the wizard. Users can run it from Assisted Setup or from the Waypoint Wizards page.', Comment = 'ESP="Pulse Finalizar para guardar el asistente. Los usuarios pueden ejecutarlo desde Configuración asistida o desde la página Asistentes Waypoint."';
                    field(RunNowField; RunNow)
                    {
                        Caption = 'Run the wizard now', Comment = 'ESP="Ejecutar el asistente ahora"';
                        ToolTip = 'Specifies whether the new wizard starts when you choose Finish.', Comment = 'ESP="Especifica si el nuevo asistente se inicia al pulsar Finalizar."';
                    }
                }
            }
            group(WelcomeStep)
            {
                ShowCaption = false;
                Visible = WelcomeStepVisible;
                group(WelcomeHeader)
                {
                    Caption = 'Welcome to Waypoint', Comment = 'ESP="Bienvenido a Waypoint"';
                    InstructionalText = 'A Waypoint wizard is built from data. Each step can open any page, check fields in any table, suggest what to fill in and apply default values. No code is needed.', Comment = 'ESP="Un asistente Waypoint se construye a partir de datos. Cada paso puede abrir cualquier página, comprobar campos de cualquier tabla, sugerir qué rellenar y aplicar valores por defecto. No hace falta código."';
                }
                group(WelcomeLetsGo)
                {
                    Caption = 'Let''s go!', Comment = 'ESP="¡Vamos!"';
                    InstructionalText = 'Choose Next to describe the wizard.', Comment = 'ESP="Pulse Siguiente para describir el asistente."';
                }
            }
            group(RouteStep)
            {
                ShowCaption = false;
                Visible = RouteStepVisible;
                group(RouteHeader)
                {
                    Caption = 'Describe the Wizard', Comment = 'ESP="Describa el asistente"';
                    InstructionalText = 'Give the wizard a code and the texts users see when they run it.', Comment = 'ESP="Asigne al asistente un código y los textos que verán los usuarios al ejecutarlo."';

                    field("Code"; NewCode)
                    {
                        Caption = 'Code', Comment = 'ESP="Código"';
                        ToolTip = 'Specifies the unique code of the wizard.', Comment = 'ESP="Especifica el código único del asistente."';
                        Editable = CodeEditable;

                        trigger OnValidate()
                        begin
                            // Renaming the temporary record would ask the user to confirm, so it is replaced.
                            Rec.Delete();
                            Rec.Code := NewCode;
                            Rec.Insert();
                            CurrPage.Update(false);
                        end;
                    }
                    field(Description; Rec.Description)
                    {
                    }
                    field("Instructional Text"; Rec."Instructional Text")
                    {
                        MultiLine = true;
                    }
                    field(Enabled; Rec.Enabled)
                    {
                    }
                }
            }
            group(WaypointsStep)
            {
                ShowCaption = false;
                Visible = WaypointsStepVisible;
                group(WaypointsHeader)
                {
                    Caption = 'Add the Waypoints', Comment = 'ESP="Añada los pasos"';
                    InstructionalText = 'Add one line per step. Choose the page to open and the table to check, then define the checks, help texts and default values of its fields below.', Comment = 'ESP="Añada una línea por paso. Elija la página que se abre y la tabla que se comprueba, y después defina abajo las comprobaciones, textos de ayuda y valores por defecto de sus campos."';
                }
                part(Waypoints; "WPT Waypoint Subpage")
                {
                    SubPageLink = "Route Code" = field(Code);
                    Visible = WaypointsStepVisible;
                }
                part(WaypointFields; "WPT Waypoint Field Subpage")
                {
                    Provider = Waypoints;
                    SubPageLink = "Route Code" = field("Route Code"), "Step No." = field("Step No.");
                    Visible = WaypointsStepVisible;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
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
                ToolTip = 'Save the wizard and close.', Comment = 'ESP="Guarda el asistente y cierra."';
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
        MediaRepositoryDone: Record "Media Repository";
        MediaRepositoryStandard: Record "Media Repository";
        MediaResourcesDone: Record "Media Resources";
        MediaResourcesStandard: Record "Media Resources";
        Step: Option Welcome,Route,Waypoints,Finish;
        EditRouteCode: Code[20];
        NewCode: Code[20];
        TopBannerVisible: Boolean;
        WelcomeStepVisible: Boolean;
        RouteStepVisible: Boolean;
        WaypointsStepVisible: Boolean;
        FinishStepVisible: Boolean;
        BackEnabled: Boolean;
        NextEnabled: Boolean;
        FinishEnabled: Boolean;
        CodeEditable: Boolean;
        RouteCreated: Boolean;
        Finished: Boolean;
        RunNow: Boolean;
        EditRouteCaptionTxt: Label 'Edit a Waypoint Wizard', Comment = 'ESP="Editar un asistente Waypoint"';
        RouteExistsErr: Label 'The wizard %1 already exists. Choose another code or edit the existing wizard.', Comment = 'ESP="El asistente %1 ya existe. Elija otro código o edite el asistente existente.", %1 = Route code';
        NoWaypointsErr: Label 'Add at least one step to the wizard.', Comment = 'ESP="Añada al menos un paso al asistente."';
        DeleteDraftQst: Label 'The wizard %1 is not finished. Do you want to delete it?', Comment = 'ESP="El asistente %1 no está terminado. ¿Desea eliminarlo?", %1 = Route code';

    trigger OnInit()
    begin
        LoadTopBanners();
    end;

    trigger OnOpenPage()
    var
        Route: Record "WPT Route";
    begin
        Rec.Init();
        if EditRouteCode <> '' then begin
            Route.Get(EditRouteCode);
            Rec.TransferFields(Route);
        end else
            Rec.Enabled := true;
        Rec.Insert();
        NewCode := Rec.Code;

        CodeEditable := EditRouteCode = '';
        if not CodeEditable then
            CurrPage.Caption(EditRouteCaptionTxt);
        Step := Step::Welcome;
        ShowStep();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Route: Record "WPT Route";
    begin
        if Finished or not RouteCreated then
            exit(true);
        if Confirm(DeleteDraftQst, false, Rec.Code) then
            if Route.Get(Rec.Code) then
                Route.Delete(true);
        exit(true);
    end;

    /// <summary>
    /// Opens the wizard on an existing route instead of creating a new one.
    /// </summary>
    procedure SetRoute(RouteCode: Code[20])
    begin
        EditRouteCode := RouteCode;
    end;

    local procedure NextStep(Backwards: Boolean)
    begin
        if Backwards then
            Step -= 1
        else begin
            ValidateStep();
            Step += 1;
        end;
        ShowStep();
    end;

    local procedure ShowStep()
    begin
        WelcomeStepVisible := Step = Step::Welcome;
        RouteStepVisible := Step = Step::Route;
        WaypointsStepVisible := Step = Step::Waypoints;
        FinishStepVisible := Step = Step::Finish;
        BackEnabled := Step <> Step::Welcome;
        NextEnabled := Step <> Step::Finish;
        FinishEnabled := Step = Step::Finish;
    end;

    local procedure ValidateStep()
    begin
        case Step of
            Step::Route:
                SaveRoute();
            Step::Waypoints:
                CheckWaypoints();
        end;
    end;

    local procedure SaveRoute()
    var
        Route: Record "WPT Route";
    begin
        Rec.TestField(Code);
        Rec.TestField(Description);
        if Route.Get(Rec.Code) then begin
            if CodeEditable then
                Error(RouteExistsErr, Rec.Code);
            Route.TransferFields(Rec, false);
            Route.Modify(true);
        end else begin
            Route.Init();
            Route.TransferFields(Rec);
            Route.Insert(true);
            RouteCreated := true;
        end;
        // The code is the link to the waypoints, so it cannot change once the route is saved.
        CodeEditable := false;
        // The waypoint subpage opens the field list modally, which needs the route to be committed.
        Commit();
        CurrPage.Update(false);
    end;

    local procedure CheckWaypoints()
    var
        Waypoint: Record "WPT Waypoint";
    begin
        Waypoint.SetRange("Route Code", Rec.Code);
        if Waypoint.IsEmpty() then
            Error(NoWaypointsErr);
    end;

    local procedure FinishWizard()
    var
        Route: Record "WPT Route";
        WPTGuidedExperience: Codeunit "WPT Guided Experience";
    begin
        SaveRoute();
        WPTGuidedExperience.CompleteRouteSetupWizard();
        Finished := true;
        // The runner opens modally, which is not allowed inside a write transaction.
        Commit();

        if RunNow then begin
            Route.Get(Rec.Code);
            Route.RunWizard();
        end;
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
