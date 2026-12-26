page 88002 "WPT Waypoint Subpage"
{
    Caption = 'Waypoints', Comment = 'ESP="Pasos"';
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "WPT Waypoint";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Waypoints)
            {
                field("Step No."; Rec."Step No.")
                {
                }
                field(Caption; Rec.Caption)
                {
                }
                field("Page ID"; Rec."Page ID")
                {
                }
                field("Page Caption"; Rec."Page Caption")
                {
                }
                field("Table ID"; Rec."Table ID")
                {
                }
                field("Table Caption"; Rec."Table Caption")
                {
                }
                field("Record View"; Rec."Record View")
                {
                }
                field("No. of Fields"; Rec."No. of Fields")
                {
                    DrillDown = true;

                    trigger OnDrillDown()
                    begin
                        OpenFields();
                    end;
                }
                field("Instructional Text"; Rec."Instructional Text")
                {
                    trigger OnAssistEdit()
                    var
                        TextEditor: Page "WPT Text Editor";
                    begin
                        TextEditor.SetText(Rec.FieldCaption("Instructional Text"), Rec."Instructional Text", MaxStrLen(Rec."Instructional Text"));
                        if TextEditor.RunModal() = Action::OK then begin
                            Rec."Instructional Text" := CopyStr(TextEditor.GetText(), 1, MaxStrLen(Rec."Instructional Text"));
                            CurrPage.Update(true);
                        end;
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fields)
            {
                Caption = 'Fields', Comment = 'ESP="Campos"';
                ToolTip = 'Configure the fields that are checked and defaulted on this step.', Comment = 'ESP="Configure los campos que se comprueban y rellenan por defecto en este paso."';
                Image = CheckList;

                trigger OnAction()
                begin
                    OpenFields();
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Step No." := Rec.GetNextStepNo();
    end;

    local procedure OpenFields()
    var
        WaypointField: Record "WPT Waypoint Field";
    begin
        Rec.TestField("Table ID");
        WaypointField.FilterGroup(2);
        WaypointField.SetRange("Route Code", Rec."Route Code");
        WaypointField.SetRange("Step No.", Rec."Step No.");
        WaypointField.FilterGroup(0);
        Page.RunModal(Page::"WPT Waypoint Field List", WaypointField);
        CurrPage.Update(false);
    end;
}
