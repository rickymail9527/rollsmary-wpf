
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class VIPTouchStatusOptLst {


        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static VIPTouchStatusOptLst() {
            if (SysInfo.mLookup.Count > 0) {
                __lst.AddRange(
                    SysInfo.mLookup.Where(w => w.wType == "TOUCH_STATUS").OrderBy(x => x.wSeqNo)
                    .Select(s => new Option() { Key = s.wCode, Title = s.wDescr }).ToList()

                    );
            }

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }


        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }




    }
}