using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditForeignTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CreditForeignTypeLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.txtCommon });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}