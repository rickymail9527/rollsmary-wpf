using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class YearLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstExtend = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static YearLst() {
            //2019-11-15 Update 週期年份 SHOW當前年份 -10 +1   
            int thisYear = DateTime.UtcNow.AddHours(8).Year;
            for (int i = thisYear - 10; i <= thisYear + 1; i++) {
                __lst.Add(new Option() { Key = i.ToString(), Title = i.ToString() });
            }

            //2020-05-22 OP#35292,[新會籍] 手動編輯會籍功能優化-->不能給用家選擇比現在更舊的月份. (介面上會delete 左D 唔應該既月份)
            for (int i = thisYear ; i <= thisYear + 6; i++) {
                __lstExtend.Add(new Option() { Key = i.ToString(), Title = i.ToString() });
            }
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> ExtendOptions { get { return __lstExtend; } }

        public static List<Option> OptionsAll {
            get {
                if (__lstAll.Count == 0 && Options != null && Options.Count > 0) {
                    __lstAll.Add(new Option() { Key = String.Empty, Title = Lang.txtSearchComboEmpty });
                    foreach (Option item in Options) {
                        __lstAll.Add(item);
                    }
                }
                return __lstAll;
            }
        }
    }
}