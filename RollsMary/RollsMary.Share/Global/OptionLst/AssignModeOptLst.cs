using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AssignModeOptLst {
        private static List<Option> __lst = new List<Option>();

        static AssignModeOptLst() {
            __lst.Add(new Option() { Key = "AUTO", Title = Lang.AssignMode_AUTO });
            __lst.Add(new Option() { Key = "MANUAL", Title = Lang.AssignMode_MANUAL });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
