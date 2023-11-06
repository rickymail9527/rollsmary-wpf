using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SMSLangLst {
        private static List<Option> _lst = new List<Option>();

        static SMSLangLst() {
            _lst.Add(new Option() { Key = "HKG", Title = Lang.txtLangBig5 });
            _lst.Add(new Option() { Key = "CHN", Title = Lang.txtLangCHN });
            _lst.Add(new Option() { Key = "ENG", Title = Lang.txtLangEn });
            _lst.Add(new Option() { Key = "JPN", Title = Lang.txtLangJPN });
            _lst.Add(new Option() { Key = "KOR", Title = Lang.txtLangKOR });
            _lst.Add(new Option() { Key = "TH", Title = Lang.txtLangTH });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}