using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TranLogTableOptLst {
        private static List<Option> __lst = new List<Option>();

        static TranLogTableOptLst() {
            foreach (var item in SysInfo.TranLogTable)
                __lst.Add(new Option() { Key = item.wDataCode, Title = item.wCName });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}