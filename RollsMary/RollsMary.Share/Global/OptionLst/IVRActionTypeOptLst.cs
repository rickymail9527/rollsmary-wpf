using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class IVRActionTypeOptLst {
        private static List<Option> _lst = new List<Option>();
        static IVRActionTypeOptLst() {
            _lst.Add(new Option() { Key = "WITHDRAW", Title = Lang.txtIVRWithdraw });
            _lst.Add(new Option() { Key = "TRANSFER", Title = Lang.txtTransfer });
            _lst.Add(new Option() { Key = "MARKER_ROLL", Title = Lang.txtIVRMarker_Roll });
            _lst.Add(new Option() { Key = "CHIPB_ROLL", Title = Lang.txtIVRChipB_Roll });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
