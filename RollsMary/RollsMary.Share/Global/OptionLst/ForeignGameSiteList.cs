using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ForeignGameSiteList {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static ForeignGameSiteList() {
            if (SysInfo.mLookup.Count > 0) {
                if (SysInfo.mLookup.Count > 0 && _lst.Count == 0) {
                    _lst = Func.Get_ValueSource("F_GAMESITE", false);
                }
            }
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (_lst.Count > 0 && _lstAll.Count == 0) {
                    _lstAll.Add(new Option() { Key = "", Title = "" });
                    _lstAll.AddRange(_lst);
                }
                return _lstAll;
            }
        }
    }
}