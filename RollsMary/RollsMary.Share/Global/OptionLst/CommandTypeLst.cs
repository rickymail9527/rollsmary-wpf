using System;
using System.Collections.ObjectModel;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Global.OptionLst {

    public class CommandTypeLst {
        private ObservableCollection<CommandStatus> Lst;

        private class CommandStatus {
            public CommandLst Command { get; set; }

            public String ActionType { get; set; }
        };

        public CommandTypeLst() {
            Lst = null;
            Lst = new ObservableCollection<CommandStatus>();
            Add(CommandLst.ResetCommand, "RESET");
            Add(CommandLst.SearchCommand, "SEARCH");
            Add(CommandLst.AddCommand, "INSERT");
            Add(CommandLst.SaveCommand, "UPDATE");
            Add(CommandLst.SavePrintCommand, "UPDATEPRINT");
            Add(CommandLst.DelCommand, "DELETE");
            Add(CommandLst.PreviewCommand, "PREVIEW");
            Add(CommandLst.PrintCommand, "PRINT");
            Add(CommandLst.SMSCommand, "SMS");
            Add(CommandLst.ApproveCommand, "APPROVE");
            Add(CommandLst.ExportCommand, "EXPORT");
        }

        public void Add(CommandLst pCommand, string pActionType) {
            Lst.Add(new CommandStatus() { Command = pCommand, ActionType = pActionType });
        }

        public string GetActionType(CommandLst pCommand) {
            foreach (var generalStatus in Lst) {
                if (generalStatus.Command == pCommand)
                    return generalStatus.ActionType;
            }

            return "";
        }
    }
}