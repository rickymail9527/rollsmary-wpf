using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IswMITypeOptionLst {
        private static List<Option> __lst = new List<Option>();

        static IswMITypeOptionLst() {
            __lst.Add(new Option() { Key = "PHP_XIGANG", Title = Lang.txtwMIType });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}