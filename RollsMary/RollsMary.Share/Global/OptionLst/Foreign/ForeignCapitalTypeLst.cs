using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Foreign {

    public class ForeignCapitalTypeLst {
        private static List<Option> __lst = new List<Option>();

        static ForeignCapitalTypeLst() {
            __lst.Add(new Option() { Key = "C", Title = Lang.RollTypeCodeCash });
            __lst.Add(new Option() { Key = "I", Title = Lang.RollTypeCodeIOU });
            __lst.Add(new Option() { Key = "CI", Title = Lang.RollTypeCodeCIOU });
            __lst.Add(new Option() { Key = "S", Title = Lang.RollTypeCodeCaptital });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}