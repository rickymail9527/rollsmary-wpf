using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class OpenTranRequestTranTypeLst {
        public static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static OpenTranRequestTranTypeLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSource("OTR_TRANTYPE", false);
                __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                __lstAll.AddRange(__lst);
            }
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}
