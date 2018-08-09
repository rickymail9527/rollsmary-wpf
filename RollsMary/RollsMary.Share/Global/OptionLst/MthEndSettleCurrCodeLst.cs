using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MthEndSettleCurrCodeLst {
        private static List<Option> __lst = new List<Option>();

        static MthEndSettleCurrCodeLst() {
            __lst.Add(new Option() { Key = "", Title = "" });
            __lst.Add(new Option() { Key = "HKD", Title = Lang.txtHKD });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}