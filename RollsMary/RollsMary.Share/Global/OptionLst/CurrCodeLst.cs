using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class CurrCodeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        private static List<string> CurrencyConvert = new List<string> { "HKD", "CNY", "PHP", "KRW", "AUD", "TWD", "USD" };
        private static List<Option> __lstCurrencyConvert = new List<Option>();

        private static List<Option> __lstForComp_30 = new List<Option>();
        private static List<Option> __lstForComp_96 = new List<Option>();
        private static List<Option> __lstForComp_30_ALL = new List<Option>();
        private static List<Option> __lstForComp_96_ALL = new List<Option>();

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

            foreach (var currency in CurrencyConvert) {
                foreach (var item in SysInfo.CurrencyList) {
                    if (currency == item.wCurrCode) {
                        if (currency == "HKD")
                            __lstCurrencyConvert.Add(new Option() { Title = item.wCName, Key = item.wCurrCode, IsSelected = true });
                        else
                            __lstCurrencyConvert.Add(new Option() { Title = item.wCName, Key = item.wCurrCode });

                        break;
                    }
                }
            }

            __lstForComp_30.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "CNY").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());

            __lstForComp_96.AddRange(__lstForComp_30);
            __lstForComp_96.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "HKD").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());

            __lstForComp_30_ALL.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lstForComp_30_ALL.AddRange(__lstForComp_30);

            __lstForComp_96_ALL.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lstForComp_96_ALL.AddRange(__lstForComp_96);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> OptionsCurrencyConvert { get { return __lstCurrencyConvert; } }


        public static List<Option> OptionsForComp30 { get { return __lstForComp_30; } }
        public static List<Option> OptionsForComp96 { get { return __lstForComp_96; } }
        public static List<Option> OptionsAllForComp30 { get { return __lstForComp_30_ALL; } }
        public static List<Option> OptionsAllForComp96 { get { return __lstForComp_96_ALL; } }

    }
}