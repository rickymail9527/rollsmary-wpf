using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TelbTranVerOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        static TelbTranVerOptLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.txtTelbTranVer_v1 });
            __lst.Add(new Option() { Key = "2", Title = Lang.txtTelbTranVer_v2 });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll {
            get {
                if (__lst.Count > 0 && _lstAll.Count == 0) {
                    _lstAll.Add(new Option() { Key = "0", Title = Lang.All });
                    _lstAll.AddRange(__lst);

                }
                return _lstAll;
            }
        }
    }
}
