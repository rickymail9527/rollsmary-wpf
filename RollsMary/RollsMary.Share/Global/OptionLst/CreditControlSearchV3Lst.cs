using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditControlSearchV3Lst {
        private static List<Option> __lst = new List<Option>();

        static CreditControlSearchV3Lst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.global_txtStanda });
            __lst.Add(new Option() { Key = "D", Title = Lang.global_txtDirectLoan });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}