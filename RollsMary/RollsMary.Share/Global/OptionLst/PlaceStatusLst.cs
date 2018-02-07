using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class PlaceStatusLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();
        private static List<Option> _optionlst = new List<Option>();

        static PlaceStatusLst() {
            _lst.Add(new Option() { Key = "1", Title = DbLang.wStatusPlaceNotConfrim });
            _lst.Add(new Option() { Key = "2", Title = DbLang.wStatusPlaceConfrimed });
            _lst.Add(new Option() { Key = "3", Title = DbLang.wStatusPlaceNotApproved });

            _optionlst.Add(new Option() { Key = "Y", Title = Lang.global_txtYes });
            _optionlst.Add(new Option() { Key = "N", Title = Lang.global_txtNo });
        }

        public static List<Option> Options {
            get { return _lst; }
        }

        public static List<Option> YesNoOptions {
            get { return _optionlst; }
        }

        public static List<Option> OptionsAll {
            get {
                if (_lst.Count > 0 && _lstAll.Count == 0) {
                    foreach (Option _item in _lst) {
                        _lstAll.Add(_item);
                    }
                    _lstAll.Add(new Option() { Key = "All", Title = Lang.global_txtSelectAll });
                }
                return _lstAll;
            }
        }
    }
}