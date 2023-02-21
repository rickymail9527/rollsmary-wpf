using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class ExpiryTypeLst {
        private static List<Option> _lst = new List<Option>();

        static ExpiryTypeLst() {
            _lst.Add(new Option() { Key = "LONGTERM", Title = Lang.type_LongTerm });
            _lst.Add(new Option() { Key = "ONETIME", Title = Lang.type_OneTime });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

    }
}
