using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TeleBetGameHistBetResultOptLst {
        private static List<Option> _list = new List<Option>();

        static TeleBetGameHistBetResultOptLst() {
            _list.Add(new Option() { Key = "W", Title = Lang.global_txtChipWin });
            _list.Add(new Option() { Key = "L", Title = Lang.typeChip_Lose });
            _list.Add(new Option() { Key = "T", Title = Lang.txtBet });
            _list.Add(new Option() { Key = "MFI", Title = Lang.Capital });
            _list.Add(new Option() { Key = "MFO", Title = Lang.Capital });
            _list.Add(new Option() { Key = "MEX", Title = Lang.Capital });
        }

        public static List<Option> Options {
            get {
                return _list;
            }
        }
    }
}
