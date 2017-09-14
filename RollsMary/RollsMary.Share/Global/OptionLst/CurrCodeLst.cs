using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CurrCodeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CurrCodeLst() {

            if (SysInfo.CurrencyList.Count > 0 && __lst.Count == 0) {
                foreach (var item in SysInfo.CurrencyList) {
                    __lst.Add(new Option() { Title = item.wCName, Key = item.wCurrCode });
                }
            }

            if (__lst.Count > 0 && __lstAll.Count == 0) {
                __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                __lstAll.AddRange(__lst);
            }
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}