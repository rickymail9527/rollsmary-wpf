using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class SysTableTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static SysTableTypeOptLst() {
            foreach (var item in SysInfo.mSysTableType)
                __lst.Add(new Option() { Key = item.wType, Title = item.wType });

            if (__lst.Count > 0 && __lstAll.Count == 0) {
                __lstAll.Add(new Option() { Key = "", Title = "" });
                __lstAll.AddRange(__lst);
            }
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}
