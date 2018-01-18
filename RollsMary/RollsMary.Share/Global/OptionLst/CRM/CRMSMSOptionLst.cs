using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMSMSOptionLst {
        private static List<Option> __lst = new List<Option>();

        static CRMSMSOptionLst() {
            __lst.Add(new Option() { Key="S",Title="SMS" });
            __lst.Add(new Option() { Key="P",Title="Push SMS" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}