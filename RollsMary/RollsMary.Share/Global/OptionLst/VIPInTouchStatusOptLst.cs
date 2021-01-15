
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class VIPInTouchStatusOptLst {


        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __Colorlst = new List<Option>();
        private static List<Option> __lstAll_ExceptNoTouch = new List<Option>();


        static VIPInTouchStatusOptLst() {
            if (SysInfo.mLookup.Count > 0) {
                __lst.AddRange(
                    SysInfo.mLookup.Where(w => w.wType == "TOUCH_STATUS").OrderBy(x => x.wSeqNo)
                    .Select(s => new Option() { Key = s.wCode, Title = s.wDescr }).ToList()

                    );
            }

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
            __lstAll_ExceptNoTouch.AddRange(__lstAll);
            __lstAll_ExceptNoTouch.RemoveAll(a => a.Key == "N");

            __Colorlst.Add(new Option() { Key = "D", Title = "#E7D274" }); //不便打擾
            __Colorlst.Add(new Option() { Key = "L", Title = "#A4A4A4" }); //已離場
            __Colorlst.Add(new Option() { Key = "N", Title = "#DA8D8D" }); //未接觸
            __Colorlst.Add(new Option() { Key = "T", Title = "#8BBE57" }); //已接觸

        }


        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> Options_Color { get { return __Colorlst; } }

        public static List<Option> OptionsAll_ExceptNoTouch { get { return __lstAll_ExceptNoTouch; } }


    }
}