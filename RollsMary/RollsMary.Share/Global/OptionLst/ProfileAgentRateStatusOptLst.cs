using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ProfileAgentRateStatusOptLst {
        private static List<Option> _lst = new List<Option>();

        static ProfileAgentRateStatusOptLst() {
            _lst.Add(new Option() { Key = "DEFAULT", Title = Lang.txtRateStatusDefault });
            _lst.Add(new Option() { Key = "-", Title = "-" });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
