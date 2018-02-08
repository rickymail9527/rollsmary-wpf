using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSRecipientTypeLst {
        private static List<Option> __lst = new List<Option>();

        static SMSRecipientTypeLst() {
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.wAgent });
            __lst.Add(new Option() { Key = "CUSTOMER", Title = Lang.global_txtCustomer });
            __lst.Add(new Option() { Key = "SHARE", Title = Lang.global_txtShare });
            __lst.Add(new Option() { Key = "MANAGEMENT", Title = Lang.global_txtManagement });
            __lst.Add(new Option() { Key = "ROLLING_AGENT", Title = "ROLLING_AGENT" });
            __lst.Add(new Option() { Key = "INTRODUCER", Title = Lang.wIntroducer });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}