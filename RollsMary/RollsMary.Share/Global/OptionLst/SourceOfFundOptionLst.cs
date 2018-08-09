using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SourceOfFundOptionLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static SourceOfFundOptionLst() {
            __lst.Add(new Option() { Key = "IOU", Title = Lang.typeCashType_IOU });
            __lst.Add(new Option() { Key = "SAVING", Title = Lang.txtSaving });
            __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}