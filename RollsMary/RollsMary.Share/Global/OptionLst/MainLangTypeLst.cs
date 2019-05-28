using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MainLangTypeLst {
        private static List<Option> __lstCH = new List<Option>();

        public static List<Option> OptionsCH {
            get {
                if (SysInfo.mLookup.Count > 0 && __lstCH.Count == 0) {
                    __lstCH.Add(new Option() { Key = "", Title = Lang.global_txtEmptyString });
                    __lstCH.AddRange(Func.Get_ValueSource("AGENTLANG", false));
                }
                return __lstCH;
            }
        }
    }
}