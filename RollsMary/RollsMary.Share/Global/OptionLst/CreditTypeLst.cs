using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditTypeLst {
        private static List<Option> __lst = new List<Option>();

        static CreditTypeLst() {
            __lst.Add(new Option() { Key = "LONGTERM", Title = Lang.type_LongTerm });
            __lst.Add(new Option() { Key = "TEMP", Title = Lang.type_TEMP });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}