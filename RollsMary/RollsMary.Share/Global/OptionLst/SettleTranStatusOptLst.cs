using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class SettleTranStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static SettleTranStatusOptLst() {
            __lst.Add(new Option() { Key = "O", Title = Lang.global_eSettleTranStatusOpt_O });
            __lst.Add(new Option() { Key = "C", Title = Lang.global_eSettleTranStatusOpt_C });
            __lstAll.Add(new Option() { Key = "", Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}