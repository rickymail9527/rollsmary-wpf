using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class HoldStatusLst {
        private static List<Option> _lst = new List<Option>();

        static HoldStatusLst() {
            _lst.Add(new Option() { Key = "O", Title = Lang.txtHoldStatus_O });
            _lst.Add(new Option() { Key = "C", Title = Lang.txtHoldStatus_C });
            //_lst.Add(new Option() { Key = "T", Title = Lang.typeStatusRequest_Cancel });
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }

    }
}
