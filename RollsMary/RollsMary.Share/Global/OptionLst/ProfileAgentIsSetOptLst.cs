using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ProfileAgentIsSetOptLst {
        private static List<Option> _lst = new List<Option>();

        static ProfileAgentIsSetOptLst() {
            _lst.Add(new Option() { Key = "Y", Title = Lang.txtProfileAgentIsSet });
            _lst.Add(new Option() { Key = "N", Title = Lang.txtProfileAgentNotSet });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
