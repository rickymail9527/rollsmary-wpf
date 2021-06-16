using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class LogBlackListTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static LogBlackListTypeOptLst() {
            __lst.Add(new Option() { Key = "DICJ", Title = Lang.wIsDICJBlackList });
            __lst.Add(new Option() { Key = "COMP", Title = Lang.wIsCompBlackList });
            __lst.Add(new Option() { Key = "GROUP", Title = Lang.wIsGroupBlackList });
            __lst.Add(new Option() { Key = "EMPLOYEE", Title = Lang.IsEmployeeBlackList });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
