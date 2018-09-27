
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class VIPTouchStatusOptLst {


        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lstAllEmpty = new List<Option>();
        private static List<Option> __Colorlst = new List<Option>();



        static VIPTouchStatusOptLst() {
            if (SysInfo.mLookup.Count > 0) {
                __lst.AddRange(
                    SysInfo.mLookup.Where(w => w.wType == "Serv_Status").OrderBy(x => x.wSeqNo)
                    .Select(s => new Option() { Key = s.wCode, Title = s.wDescr }).ToList()

                    );
            }

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);

            __lstAllEmpty.Add(new Option() { Key = "", Title = string.Empty });
            __lstAllEmpty.AddRange(__lst);

            __Colorlst.Add(new Option() { Key = "C", Title = "#8bbe57" });
            __Colorlst.Add(new Option() { Key = "D", Title = "#ff8080" });
            __Colorlst.Add(new Option() { Key = "P", Title = "#e7d274" });

        }


        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }

        public static List<Option> OptionsAllEmpty { get { return __lstAllEmpty; } }

        public static List<Option> Options_Color { get { return __Colorlst; } }




    }
}