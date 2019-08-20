using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ChipTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static ChipTypeOptLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.txtChipTypeA });
            __lst.Add(new Option() { Key = "B", Title = Lang.txtChipTypeB });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtOperating });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}