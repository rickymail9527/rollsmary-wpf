using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class SCMV3ChipCodeTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static SCMV3ChipCodeTypeOptLst() {
            //__lst.Add(new Option() { Key = "TB", Title = Lang.type_CounterChipCode_TB });
            //__lst.Add(new Option() { Key = "EC", Title = Lang.type_CounterChipCode_EC });
            //__lst.Add(new Option() { Key = "NEB", Title = Lang.type_CounterChipCode_NEB });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
