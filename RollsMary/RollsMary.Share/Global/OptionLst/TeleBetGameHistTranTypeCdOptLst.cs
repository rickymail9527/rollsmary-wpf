using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TeleBetGameHistTranTypeCdOptLst {
        private static List<Option> _list = new List<Option>();

        static TeleBetGameHistTranTypeCdOptLst() {
            _list.Add(new Option() { Key = "BH", Title = Lang.txtTeleBetGameHistTranTypeCd_BH });
            _list.Add(new Option() { Key = "MFI", Title = Lang.txtTeleBetGameHistTranTypeCd_MFI });
            _list.Add(new Option() { Key = "MFO", Title = Lang.txtTeleBetGameHistTranTypeCd_MFO });
            _list.Add(new Option() { Key = "MEX", Title = Lang.txtTeleBetGameHistTranTypeCd_MEX });

        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }
    }
}
