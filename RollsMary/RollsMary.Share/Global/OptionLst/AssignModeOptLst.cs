using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AssignModeOptLst {
        private static List<Option> __lst = new List<Option>();

        static AssignModeOptLst() {
            __lst.Add(new Option() { Key = "AUTO", Title = "自動" });
            __lst.Add(new Option() { Key = "MANUAL", Title = "手動" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
