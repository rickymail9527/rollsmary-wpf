using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class ProfileAgentPointCashOptLst {
        private static List<Option> _lst = new List<Option>();

        static ProfileAgentPointCashOptLst() {
            _lst.Add(new Option() { Key = "50", Title = "50%" });
            _lst.Add(new Option() { Key = "70", Title = "70%" });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
