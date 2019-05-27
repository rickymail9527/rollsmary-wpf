using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class DateOrYearMthOptLst {
        private static List<Option> __lst = new List<Option>();
        public static List<Option> Options { get { return __lst; } }

        static DateOrYearMthOptLst() {
            __lst.Add(new Option() { Key = "Date", Title = Lang.txtDateOption });
            __lst.Add(new Option() { Key = "YearMth", Title = Lang.txtYearMth });
        }
    }
}