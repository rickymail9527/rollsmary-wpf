using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class WinLossPlayTypeList {
        private static List<Option> _lst = new List<Option>();
        static WinLossPlayTypeList() {
            _lst.Add(new Option() { Key = "", Title = Lang.global_txtAll });
            _lst.Add(new Option() { Key = "LIVE", Title = Lang.global_txtLive });
            _lst.Add(new Option() { Key = "LIVE_RM", Title = Lang.global_txtOperate });
            _lst.Add(new Option() { Key = "TEL", Title = Lang.global_txtTelbDetail });
        }
        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}
