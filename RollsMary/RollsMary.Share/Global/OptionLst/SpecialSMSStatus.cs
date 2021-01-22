using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SpecialSMSStatus {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static SpecialSMSStatus() {
            _lst.Add(new Option() { Key = "A", Title = Lang.txtSpecialSMSStatus_A });
            _lst.Add(new Option() { Key = "S", Title = Lang.txtSpecialSMSStatus_S });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (_lst.Count > 0 && _lstAll.Count == 0) {
                    _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                    _lstAll.AddRange(_lst);
                }
                return _lstAll;
            }
        }
    }
}