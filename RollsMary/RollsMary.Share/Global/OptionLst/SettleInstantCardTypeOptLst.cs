using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class SettleInstantCardTypeOptLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __filterLst = new List<Option>();


        static SettleInstantCardTypeOptLst() {
            __lst.Add(new Option() { Key = "BFEXP_CARD", Title = Lang.txtInstantCardTypeBFEXP });
            __lst.Add(new Option() { Key = "BPLAY_CARD", Title = Lang.txtInstantCardTypeBPLAY });
            __lst.Add(new Option() { Key = "EASYBET_CARD", Title = Lang.txtInstantCardTypeEASYBET });
            __lst.Add(new Option() { Key = "EXP_CARD2", Title = Lang.txtInstantCardTypeEXP });
            __lst.Add(new Option() { Key = "INST_CARD", Title = Lang.txtInstantCard });
            __lst.Add(new Option() { Key = "RC_INST_CARD", Title = Lang.txtRC_InstantCard });

            __filterLst.AddRange(__lst);
            __filterLst.Insert(0, new Option() { Key = "", Title = Lang.txtAll });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> FilterOptions { get { return __filterLst; } }
    }
}
