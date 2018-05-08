using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class InstantSettleTypeOptLst {
        private static List<Option> _lst = new List<Option>();

        static InstantSettleTypeOptLst() {
            _lst.Add(new Option() { Key = "I", Title = Lang.txtQuickSettle });
            _lst.Add(new Option() { Key = "MI", Title = Lang.txtMonSettle });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
