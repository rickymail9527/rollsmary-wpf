using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
namespace RollsMary.Share.Global.OptionLst {
    public class ScheduleStatusLst {
        private static List<Option> __lst = new List<Option>();

        static ScheduleStatusLst() {

            __lst.Add(new Option() { Key = "PENDING", Title = Lang.txtPENDING_Status, wDescr = "#a0b6cc" });
            __lst.Add(new Option() { Key = "ACCEPT", Title = Lang.txtACCEPT_Status, wDescr = "#55b85d" });
            __lst.Add(new Option() { Key = "REJECT", Title = Lang.txtREJECT_Status, wDescr = "#f2b5b5" });
            __lst.Add(new Option() { Key = "COMPLETED", Title = string.Empty, wDescr = "#ffffff" });
            //__lst.Add(new Option() { Key = "A", Title = Lang.txtACCEPT_Status, wDescr = "#55b85d" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
