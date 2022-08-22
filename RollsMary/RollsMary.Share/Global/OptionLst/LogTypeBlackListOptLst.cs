using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class LogTypeBlackListOptLst {
        private static List<Option> __lst = new List<Option>();

        static LogTypeBlackListOptLst() {
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.mAgent });
            __lst.Add(new Option() { Key = "CUST", Title = Lang.txtCustomer });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
