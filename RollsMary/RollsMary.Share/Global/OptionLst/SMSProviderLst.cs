using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSProviderLst {
        private static List<Option> _lst = new List<Option>();

        static SMSProviderLst() {
            _lst.Add(new Option() { Key = "UO", Title = "UO" });
            _lst.Add(new Option() { Key = "MD", Title = "MD" });
            _lst.Add(new Option() { Key = "GCM", Title = "GCM" });
            _lst.Add(new Option() { Key = "SUNPPL", Title = "SP" });
            _lst.Add(new Option() { Key = "SUNPPL_ID", Title = "SP" });
            _lst.Add(new Option() { Key = "SUNSMS", Title = "SC" });
            _lst.Add(new Option() { Key = "SMS_SC", Title = "SCSMS" });
            _lst.Add(new Option() { Key = "INT", Title = RollsMary.Share.Resources.Lang.txtStore });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}