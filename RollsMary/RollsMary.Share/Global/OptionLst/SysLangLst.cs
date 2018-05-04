using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class SysLangLst {
        private static List<Option> _lst = new List<Option>();
        static SysLangLst() {
            _lst.Add(new Option() { Key = "zh-TW",Title=Lang.txtLangBig5 });
            _lst.Add(new Option() { Key = "en-GB", Title = Lang.txtLangEn });
        }
        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
