using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class CurrCodeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        private static List<string> CurrencyConvert = new List<string> { "HKD", "CNY", "PHP", "KRW", "AUD", "TWD", "USD", "UDC" };
        private static List<Option> __lstCurrencyConvert = new List<Option>();

        private static List<Option> __lstForComp_30 = new List<Option>();
        private static List<Option> __lstForPhi = new List<Option>();
        private static List<Option> __lstForComp_30_ALL = new List<Option>();
        private static List<Option> __lstForPhi_ALL = new List<Option>();
        private static List<Option> __lstForMTB = new List<Option>();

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

            //__lstForComp_30.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "CNY").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());

            //__lstForPhi.AddRange(__lstForComp_30);
            __lstForPhi.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "HKD").Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());

            //__lstForComp_30_ALL.Add(new Option() { Key = "", Title = Lang.txtAll });
            //__lstForComp_30_ALL.AddRange(__lstForComp_30);

            __lstForPhi_ALL.Add(new Option() { Key = "", Title = Lang.txtAll });
            __lstForPhi_ALL.AddRange(__lstForPhi);


            //__lstForMTB.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "CNY" && w.wCurrCodeAvailable == 'Y').Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            __lstForMTB.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "HKD" && w.wCurrCodeAvailable == 'Y').Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            //__lstForMTB.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "USD" && w.wCurrCodeAvailable == 'Y').Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            __lstForMTB.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "PHP" && w.wCurrCodeAvailable == 'Y').Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            //__lstForMTB.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "KRW" && w.wCurrCodeAvailable == 'Y').Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());
            __lstForMTB.Add(SysInfo.CurrencyList.Where(w => w.wCurrCode == "UDC" && w.wCurrCodeAvailable == 'Y').Select(s => new Option { Key = s.wCurrCode, Title = s.wCName }).First());

        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> OptionsCurrencyConvert { get { return __lstCurrencyConvert; } }


        public static List<Option> OptionsForComp30 { get { return __lstForComp_30; } }
        public static List<Option> OptionsForPHI { get { return __lstForPhi; } }
        public static List<Option> OptionsAllForComp30 { get { return __lstForComp_30_ALL; } }
        public static List<Option> OptionsAllForPHI { get { return __lstForPhi_ALL; } }
        public static List<Option> OptionsAllForMTB { get { return __lstForMTB; } }

    }
}
