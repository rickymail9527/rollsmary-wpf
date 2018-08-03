using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollTypeCodeLst {
        private static List<Option> __lst = new List<Option>();

        static RollTypeCodeLst() {
            //Add("C", Lang.RollTypeCodeCash);
            //Add("I", Lang.RollTypeCodeIOU);
            //Add("CI", Lang.RollTypeCodeCIOU);
            //Add("S", Lang.RollTypeCodeCaptital);
            __lst.Add(new Option() { Key = "C", Title = Lang.global_txtRollTypeCodeCash });
            __lst.Add(new Option() { Key = "I", Title = Lang.global_txtRollTypeCodeIOU });
            __lst.Add(new Option() { Key = "CI", Title = Lang.global_txtRollTypeCodeCIOU });
            __lst.Add(new Option() { Key = "S", Title = Lang.global_txtRollTypeCodeCaptital });
            __lst.Add(new Option() { Key = "MI", Title = Lang.global_txtRollTypeCodeMIO });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}