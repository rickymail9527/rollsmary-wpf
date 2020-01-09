using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class OperateSettleCurrCodeLst {
        private static List<Option> _lst = new List<Option>();

        static OperateSettleCurrCodeLst() {
            _lst.Add(new Option() { Key = "HKD", Title = Lang.txtHKD });
            _lst.Add(new Option() { Key = "CNY", Title = Lang.txtCNY });
            _lst.Add(new Option() { Key = "PHP", Title = Lang.txtPHP });
            _lst.Add(new Option() { Key = "TWD", Title = Lang.txtTWD });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
