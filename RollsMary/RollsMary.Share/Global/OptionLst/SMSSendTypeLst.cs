using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSSendTypeLst {
        private static List<Option> __lst = new List<Option>();

        static SMSSendTypeLst() {
            __lst.Add(new Option() { Key = "", Title = "" });
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.wAgent });
            __lst.Add(new Option() { Key = "MANAGE", Title = Lang.global_txtManagement });
            __lst.Add(new Option() { Key = "CUST", Title = Lang.global_txtCustomer });
            __lst.Add(new Option() { Key = "MANUAL", Title = Lang.txtSMSManual });
            __lst.Add(new Option() { Key = "ACCOUNT", Title = Lang.txtAccounting });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}