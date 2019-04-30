using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelTypeLst {
        private static List<Option> _lst = new List<Option>();

        static TelTypeLst() {
            _lst.Add(new Option() { Key = "TEL_GRP_TEL", Title = Lang.global_txtTel });
            _lst.Add(new Option() { Key = "TEL_GRP_OTHERS", Title = Lang.txtOther });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}