using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class NeedMonthRateCountryLst {
        private static List<Option> __lst = new List<Option>();
        static NeedMonthRateCountryLst() {
            __lst.Add(new Option() { Key = "australia", Title = Lang.txtAustralia });
            __lst.Add(new Option() { Key = "korea", Title = Lang.txtKorea });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
