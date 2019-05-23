using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    /// <summary>
    /// CounterBalV2-->CurrCode
    /// OldCode: CounterBalV2.xaml.cs->Page_Loaded
    /// </summary>
    public class CounterBalCurrCodeTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static CounterBalCurrCodeTypeOptLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                string _currCodeAvailable = LoginInfo.wCurrCodeAvailable;
                if (LoginInfo.wCompLocationGrp == "mac01") {
                    _currCodeAvailable += ",HKD";
                    _currCodeAvailable += ",CNY";
                }
                else {
                    _currCodeAvailable += ",CNY";       // oversea, if R card, then 'RMB'
                }
                string[] _includeCurrCode = _currCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);

                __lst = CurrCodeLst.Options.OrderBy(p => p.Title).Where(q => _includeCurrCode.Contains(q.Key)).ToList(); ;
            }
        }

        public static List<Option> Options { get { return __lst; } }
    }
}