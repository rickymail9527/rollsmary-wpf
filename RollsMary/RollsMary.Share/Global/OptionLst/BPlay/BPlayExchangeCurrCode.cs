using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.BPlay {

    public class BPlayExchangeCurrCodeLst {
        private static List<Option> _lst = new List<Option>();

        static BPlayExchangeCurrCodeLst() {
            _lst.Add(new Option() { Key = "HKD", Title = Lang.txtHKD });
            _lst.Add(new Option() { Key = "CNY", Title = Lang.txtCNY });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}