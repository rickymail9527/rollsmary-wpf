using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class CreidtControlContactsV2HoldCommLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static CreidtControlContactsV2HoldCommLst() {
            __lst.Add(new Option() { Key = "Y", Title = Lang.RollSourceType_HOLD_COMM });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtNotShowHoldComm });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                if (__lst.Count > 0 && _lstAll.Count == 0) {
                    _lstAll.Add(new Option() { Key = "A", Title = Lang.All });
                    _lstAll.AddRange(__lst);

                }
                return _lstAll;
            }
        }
    }
}
