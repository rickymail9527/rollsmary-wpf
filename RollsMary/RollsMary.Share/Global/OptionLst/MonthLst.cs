using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MonthLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static MonthLst() {
            for (int i = 1; i <= 12; i++) {
                __lst.Add(new Option() { Key = i.ToString().PadLeft(2, '0'), Title = i.ToString().PadLeft(2, '0') });
            }
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                if (__lstAll.Count == 0) {
					__lstAll.Add(new Option() { Key = String.Empty, Title = Lang.txtSearchComboEmpty });
					for (int i = 1; i <= 12; i++) {
                        __lstAll.Add(new Option() { Key = i.ToString().PadLeft(2, '0'), Title = i.ToString().PadLeft(2, '0') });
                    }
                }
                return __lstAll;
            }
        }
    }
}