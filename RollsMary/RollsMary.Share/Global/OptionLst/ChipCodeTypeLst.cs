using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class ChipCodeTypeLst {
        private static List<Option> __clst = new List<Option>();

        static ChipCodeTypeLst() {
            if (SysInfo.ChipList.Count > 0 && __clst.Count == 0) {
                foreach (var item in SysInfo.ChipList) {
                    __clst.Add(new Option() { Title = item.wCName, Key = item.wChipCode });
                }
                //Grouping
                __clst = __clst.GroupBy(p => new { p.Key }).Select(g => g.First()).ToList();
            }
            __clst.Insert(0, new Option() { Key = string.Empty, Title = Lang.global_txtAll });
        }

    public static List<Option> Options { get { return __clst; } }
    }
}