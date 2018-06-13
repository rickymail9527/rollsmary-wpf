using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class RptLangLst {
        private static List<Option> _lst = new List<Option>();
       static RptLangLst() {
            /*
            _lst.Add(new Option() { Key = "HKG", Title = Lang.txtLangBig5 });
            _lst.Add(new Option() { Key = "ENG", Title = Lang.txtLangEn });
            _lst.Add(new Option() { Key = "JPN", Title = Lang.txtLangJPN });
            _lst.Add(new Option() { Key = "TH", Title = Lang.txtLangTH });
            _lst.Add(new Option() { Key = "KOR", Title = Lang.txtLangKOR });
            */
            _lst.Add(new Option() { Key = "zh-TW", Title = Lang.txtLangBig5 });
            _lst.Add(new Option() { Key = "en-GB", Title = Lang.txtLangEn });
            _lst.Add(new Option() { Key = "ja-JP", Title = Lang.txtLangJPN });
            _lst.Add(new Option() { Key = "th-TH", Title = Lang.txtLangTH });
            _lst.Add(new Option() { Key = "ko-KR", Title = Lang.txtLangKOR });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
