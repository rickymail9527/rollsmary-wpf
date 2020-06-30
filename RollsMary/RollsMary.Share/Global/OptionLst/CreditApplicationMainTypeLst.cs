using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class CreditApplicationMainTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CreditApplicationMainTypeLst() {
            __lst.Add(new Option() { Key = "FIRST", Title = Lang.txtCA_NEW });
            __lst.Add(new Option() { Key = "INCREASE", Title = Lang.txtCA_INCREASE });
            __lst.Add(new Option() { Key = "REDUCE", Title = Lang.txtCA_REDUCE });
            __lst.Add(new Option() { Key = "NEW", Title = Lang.txtCA_NEW });
            __lst.Add(new Option() { Key = "EXTEND", Title = Lang.txtCA_EXTEND });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
