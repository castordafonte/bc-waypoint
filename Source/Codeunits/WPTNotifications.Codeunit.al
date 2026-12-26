codeunit 88004 "WPT Notifications"
{
    var
        NoWizardsIdTxt: Label 'b3d6f0a2-5c1e-4e8a-9f27-6d4a1c8e2b95', Locked = true;
        NotCompletedIdTxt: Label '4e9a7c13-2b8d-4f6e-a1c5-8d3b7e0f9a24', Locked = true;
        NoWizardsMsg: Label 'You do not have any wizard yet. Create one to guide users through the setup pages of an extension.', Comment = 'ESP="Aún no tiene ningún asistente. Cree uno para guiar a los usuarios por las páginas de configuración de una extensión."';
        NoWizardsNameTxt: Label 'Waypoint: no wizard created yet', Comment = 'ESP="Waypoint: aún no hay ningún asistente"', MaxLength = 128;
        NoWizardsDescriptionTxt: Label 'Suggests creating a wizard step by step when the Waypoint Wizards page is empty.', Comment = 'ESP="Sugiere crear un asistente paso a paso cuando la página Asistentes Waypoint está vacía."';
        OneNotCompletedMsg: Label 'The wizard %1 is enabled but nobody has finished it yet.', Comment = 'ESP="El asistente %1 está habilitado pero nadie lo ha finalizado todavía.", %1 = Wizard code';
        SomeNotCompletedMsg: Label '%1 enabled wizards have not been finished yet.', Comment = 'ESP="%1 asistentes habilitados no se han finalizado todavía.", %1 = Number of wizards';
        NotCompletedNameTxt: Label 'Waypoint: wizards not finished', Comment = 'ESP="Waypoint: asistentes sin finalizar"', MaxLength = 128;
        NotCompletedDescriptionTxt: Label 'Reminds on the Waypoint Wizards page that some enabled wizards have not been finished yet.', Comment = 'ESP="Recuerda en la página Asistentes Waypoint que algunos asistentes habilitados no se han finalizado todavía."';
        ShowPendingTxt: Label 'Show them', Comment = 'ESP="Mostrarlos"';
        DontShowAgainTxt: Label 'Don''t show again', Comment = 'ESP="No volver a mostrar"';

    /// <summary>
    /// Shows the notifications of the Waypoint Wizards page: an invitation to create the first wizard, and a reminder of the
    /// enabled wizards that nobody has finished. Each one can be turned off in My Notifications.
    /// </summary>
    procedure ShowListNotifications()
    begin
        ShowNoWizardsNotification();
        ShowNotCompletedNotification();
    end;

    local procedure ShowNoWizardsNotification()
    var
        Route: Record "WPT Route";
        MyNotifications: Record "My Notifications";
        NoWizardsNotification: Notification;
    begin
        if not Route.IsEmpty() then
            exit;
        if not MyNotifications.IsEnabled(GetNoWizardsId()) then
            exit;
        NoWizardsNotification.Id := GetNoWizardsId();
        NoWizardsNotification.Message := NoWizardsMsg;
        NoWizardsNotification.Scope := NotificationScope::LocalScope;
        NoWizardsNotification.AddAction(DontShowAgainTxt, Codeunit::"WPT Notifications", 'DisableNoWizards');
        NoWizardsNotification.Send();
    end;

    local procedure ShowNotCompletedNotification()
    var
        Route: Record "WPT Route";
        MyNotifications: Record "My Notifications";
        NotCompletedNotification: Notification;
    begin
        if not MyNotifications.IsEnabled(GetNotCompletedId()) then
            exit;
        Route.SetLoadFields(Code);
        Route.SetRange(Enabled, true);
        Route.SetRange(Completed, false);
        if Route.IsEmpty() then
            exit;

        NotCompletedNotification.Id := GetNotCompletedId();
        if Route.Count() = 1 then begin
            Route.FindFirst();
            NotCompletedNotification.Message := StrSubstNo(OneNotCompletedMsg, Route.Code);
        end else
            NotCompletedNotification.Message := StrSubstNo(SomeNotCompletedMsg, Route.Count());
        NotCompletedNotification.Scope := NotificationScope::LocalScope;
        NotCompletedNotification.AddAction(ShowPendingTxt, Codeunit::"WPT Notifications", 'ShowNotCompleted');
        NotCompletedNotification.AddAction(DontShowAgainTxt, Codeunit::"WPT Notifications", 'DisableNotCompleted');
        NotCompletedNotification.Send();
    end;

    /// <summary>
    /// Action of the notification: opens the list filtered on the enabled wizards that nobody has finished.
    /// </summary>
    procedure ShowNotCompleted(SentNotification: Notification)
    var
        Route: Record "WPT Route";
    begin
        Route.SetRange(Enabled, true);
        Route.SetRange(Completed, false);
        Page.Run(Page::"WPT Route List", Route);
    end;

    procedure DisableNoWizards(SentNotification: Notification)
    begin
        Disable(GetNoWizardsId(), NoWizardsNameTxt, NoWizardsDescriptionTxt);
    end;

    procedure DisableNotCompleted(SentNotification: Notification)
    begin
        Disable(GetNotCompletedId(), NotCompletedNameTxt, NotCompletedDescriptionTxt);
    end;

    local procedure Disable(NotificationId: Guid; Name: Text[128]; Description: Text)
    var
        MyNotifications: Record "My Notifications";
    begin
        if not MyNotifications.Disable(NotificationId) then
            MyNotifications.InsertDefault(NotificationId, Name, Description, false);
    end;

    local procedure GetNoWizardsId() NotificationId: Guid
    begin
        Evaluate(NotificationId, NoWizardsIdTxt);
    end;

    local procedure GetNotCompletedId() NotificationId: Guid
    begin
        Evaluate(NotificationId, NotCompletedIdTxt);
    end;

    [EventSubscriber(ObjectType::Page, Page::"My Notifications", 'OnInitializingNotificationWithDefaultState', '', false, false)]
    local procedure OnInitializingNotificationWithDefaultState()
    var
        MyNotifications: Record "My Notifications";
    begin
        // Listed in My Notifications, where users turn them on or off.
        MyNotifications.InsertDefault(GetNoWizardsId(), NoWizardsNameTxt, NoWizardsDescriptionTxt, true);
        MyNotifications.InsertDefault(GetNotCompletedId(), NotCompletedNameTxt, NotCompletedDescriptionTxt, true);
    end;
}
