using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ProfileAgentRegionGrpOptLst {
        private static List<Option> _lst = new List<Option>();

        static ProfileAgentRegionGrpOptLst() {
            _lst.Add(new Option() { Key = "MACAU", Title = Lang.txtMacau });
            _lst.Add(new Option() { Key = "PHILIP", Title = Lang.txtPhilippines });
            _lst.Add(new Option() { Key = "FOREIGN", Title = Lang.global_txtForeign });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
