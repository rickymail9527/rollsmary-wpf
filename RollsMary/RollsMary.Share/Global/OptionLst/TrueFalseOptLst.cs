using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TrueFalseOptLst : OptionLstBase {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static TrueFalseOptLst() {
            _lst.Add(new Option() { Key = "T", Title = Lang.txtStatusYes });
            _lst.Add(new Option() { Key = "F", Title = Lang.txtStatusNo });
        }

        public static List<Option> Options { get { return _lst; } }

        public static List<Option> OptionsAll {
            get {
                if (_lstAll.Count == 0 && Options != null && Options.Count > 0) {
                    foreach (Option item in Options) {
                        _lstAll.Add(item);
                    }
                }
                return _lstAll;
            }
        }
    }
}