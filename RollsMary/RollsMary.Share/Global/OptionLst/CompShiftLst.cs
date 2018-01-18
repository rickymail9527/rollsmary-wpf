using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class CompShiftLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CompShiftLst() {
            RefreshData();
        }

        public static void RefreshData() {
            __lst = new List<Option>();
            __lstAll = new List<Option>();

            foreach (var item in SysInfo.CompShift.OrderByDescending(o => o.wStartDateTime))
                __lst.Add(new Option() { Key = item.wDateShift, Title = item.wDateShift });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.txtSearchComboEmpty });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}