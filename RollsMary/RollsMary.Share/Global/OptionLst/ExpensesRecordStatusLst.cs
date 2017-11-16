using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ExpensesRecordStatusLst {
        private static List<Option> __lst = new List<Option>();

        static ExpensesRecordStatusLst() {
            __lst.Add(new Option() { Key = "INPROGRESS", Title = Lang.global_txtInProgress, wDescr = "#e6b856" });
            __lst.Add(new Option() { Key = "AVALIABLE", Title = Lang.txtCRMBarAvaliable, wDescr = "#55b85d" });
            __lst.Add(new Option() { Key = "COMPLETED", Title = Lang.txtHandled, wDescr = "#55b85d" });
            __lst.Add(new Option() { Key = "CANCELLED", Title = Lang.txtStatusCancel, wDescr = "#f2b5b5" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
