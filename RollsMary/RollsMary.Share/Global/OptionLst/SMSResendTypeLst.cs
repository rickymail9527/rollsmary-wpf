using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSResendTypeLst {
        private static List<Option> __lst = new List<Option>();

        static SMSResendTypeLst() {
            __lst.Add(new Option() { Key = "2", Title = Lang.SMS_OPERATE_OPEN });
            __lst.Add(new Option() { Key = "5", Title = Lang.SMS_OPERATE_ADDCAPITAL });
            __lst.Add(new Option() { Key = "10", Title = Lang.SMS_OPERATE_CLOSE });
            __lst.Add(new Option() { Key = "11", Title = Lang.SMS_OPERATE_SETTLE_CU });


        }

        public static List<Option> Options { get { return __lst; } }
    }
}