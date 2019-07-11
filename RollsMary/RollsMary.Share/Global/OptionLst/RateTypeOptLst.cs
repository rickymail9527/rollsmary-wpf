using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class RateTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        static RateTypeOptLst() {
            __lst.Add(new Option() { Key = "D", Title = Lang.global_txtDayRate });
            __lst.Add(new Option() { Key = "M", Title = Lang.global_txtMonthRate });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
