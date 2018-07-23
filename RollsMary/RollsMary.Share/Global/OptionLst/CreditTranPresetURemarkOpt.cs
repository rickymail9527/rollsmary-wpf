using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CreditTranPresetURemarkOpt {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CreditTranPresetURemarkOpt() {
            //__lst.Add(new Option() { Key = "", Title = string.Empty });
            __lst.Add(new Option() { Key = "PAUSE", Title = Lang.wURemarkOptPause });
            __lst.Add(new Option() { Key = "CIOU", Title = Lang.wURemarkOptCIOU });

            __lstAll.AddRange(__lst);
            __lstAll.Add(new Option() { Key = "PAUSE,CIOU", Title = Lang.txtCreditTranURemarkAll });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}