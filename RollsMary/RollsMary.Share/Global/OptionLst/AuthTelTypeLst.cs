using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AuthTelTypeLst {
        private static List<Option> _lst = new List<Option>();

        static AuthTelTypeLst() {
            _lst.Add(new Option() { Key = "TEL_GRP_TEL", Title = Lang.global_txtTel });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}