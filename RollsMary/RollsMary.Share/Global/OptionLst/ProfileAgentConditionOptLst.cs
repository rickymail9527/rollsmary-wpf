using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ProfileAgentConditionOptLst {
        private static List<Option> _lst = new List<Option>();

        static ProfileAgentConditionOptLst() {
            _lst.Add(new Option() { Key = "CASH", Title = Lang.txtConditionCash });
            _lst.Add(new Option() { Key = "MARKER", Title = Lang.txtConditionMarker });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
