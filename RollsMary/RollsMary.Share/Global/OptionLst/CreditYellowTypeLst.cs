using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditYellowTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CreditYellowTypeLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.txtCommon });
            __lst.Add(new Option() { Key = "2", Title = Lang.txtSettleAlone });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}