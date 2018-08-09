using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TripStatusLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();
        static TripStatusLst() {
            _lst.Add(new Option() { Key = "O", Title = Lang.txtUnHandle });
            _lst.Add(new Option() { Key = "A", Title = Lang.global_txtInProgress });
            _lst.Add(new Option() { Key = "C", Title = Lang.global_txtComplete });
            _lst.Add(new Option() { Key = "T", Title = Lang.global_btnCancel });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
        public static List<Option> OptionsAll {
            get {
                if (_lst.Count > 0 && _lstAll.Count == 0) {
                    _lstAll.Add(new Option() { Key = " ", Title = Lang.global_txtSelectAll });
                    foreach (Option _item in _lst) {
                        _lstAll.Add(_item);
                    }

                }
                return _lstAll;
            }
        }


    }
}