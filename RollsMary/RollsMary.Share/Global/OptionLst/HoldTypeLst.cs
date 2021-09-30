using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class HoldTypeLst {
        private static List<Option> _lst = new List<Option>();

        static HoldTypeLst() {
            _lst.Add(new Option() { Key = "NORETURNM", Title = Lang.type_NoReturnMHold });
            _lst.Add(new Option() { Key = "CREDIT", Title = Lang.type_CreditHold });

        }
        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
