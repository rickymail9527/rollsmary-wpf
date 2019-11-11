using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class TimePeriodLst {
        private static List<Option> __lst = new List<Option>();

        private static List<Option> __lstAll = new List<Option>();

        static TimePeriodLst() {
            __lst.Add(new Option() { Key = "WEEK", Title = Lang.global_txtWeek });
            __lst.Add(new Option() { Key = "MONTH", Title = Lang.global_txtMonth });
            __lst.Add(new Option() { Key = "YEAR", Title = Lang.global_txtYear });


            __lstAll.Add(new Option() { Key = "WEEK", Title = Lang.global_txtWeek });
            __lstAll.Add(new Option() { Key = "MONTH", Title = Lang.global_txtMonth });
            __lstAll.Add(new Option() { Key = "YEAR", Title = Lang.global_txtYear });
            __lstAll.Add(new Option() { Key = "ALL", Title = Lang.global_txtAll });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lst; } }
    }
}
