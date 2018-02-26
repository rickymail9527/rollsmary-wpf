using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class WinLossChipTypeList {
        private static List<Option> _lst = new List<Option>();
        static WinLossChipTypeList() {
            _lst.Add(new Option() { Key = "", Title = Lang.global_txtAll });
            _lst.Add(new Option() { Key = "A", Title = Lang.txtANumber });
            _lst.Add(new Option() { Key = "B", Title = Lang.txtBNumber });
        }
        public static List<Option> Options {
            get {
                return _lst;
            }
        }

    }
}
