using System;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class IVRSourceCurrCodeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static IVRSourceCurrCodeOptLst() {
            __lst.Add(new Option() { Key = "HKD", Title = "HKD" });
            __lst.Add(new Option() { Key = "CNY", Title = "CNY" });

            __lstAll.Add(new Option() { Key = string.Empty, Title = string.Empty });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}
