using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class WinLossPeriodLst {
        private static List<Option> __lst = new List<Option>();

        static WinLossPeriodLst() {
            __lst.Add(new Option() { Key = "WEEK", Title = Lang.global_txtWeek });
            __lst.Add(new Option() { Key = "MONTH", Title = Lang.global_txtMonth });
            __lst.Add(new Option() { Key = "YEAR", Title = Lang.global_txtYear });
            __lst.Add(new Option() { Key = "ALL", Title = Lang.global_txtAll });
            __lst.Add(new Option() { Key = "48HRS", Title = Lang.txt48hrs });
            __lst.Add(new Option() { Key = "DEFINED", Title = Lang.txtDefinedPeriod });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}