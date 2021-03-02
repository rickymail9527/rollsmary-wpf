using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSAreaCodeLst {
        private static List<Option> __lst = new List<Option>();

        static SMSAreaCodeLst() {
            __lst.Add(new Option() { Key = "+86", Title = Lang.wTelSMS_CHN });
            __lst.Add(new Option() { Key = "+853", Title = Lang.wTelSMS_MAC });
            __lst.Add(new Option() { Key = "+852", Title = Lang.wTelSMS_HK });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}