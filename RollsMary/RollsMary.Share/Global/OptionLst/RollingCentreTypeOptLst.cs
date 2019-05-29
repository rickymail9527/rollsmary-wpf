
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class RollingCentreTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static RollingCentreTypeOptLst() {

            __lst.Add(new Option() { Key = "CASH", Title = Lang.txtCash });
            __lst.Add(new Option() { Key = "ECHIP_B", Title = Lang.type_CR });
            __lst.Add(new Option() { Key = "ECHIP_I", Title = Lang.type_ICR });
            __lst.Add(new Option() { Key = "EIOU", Title = Lang.txtMarker });
            __lst.Add(new Option() { Key = "ESPIOU", Title = Lang.global_txtSpecialIOULoan });
            __lst.Add(new Option() { Key = "ROLLING", Title = Lang.ROLL });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}

