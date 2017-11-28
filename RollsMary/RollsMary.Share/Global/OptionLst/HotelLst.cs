using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class HotelLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static HotelLst() {
            __lst = SysInfo.Hotel.Where(x => (x.wLineGrp ?? string.Empty) == LoginInfo.wLineGrp).Where(x => (x.wIsExternal.Equals('N') && !x.wParentHotelRID.Equals(-1)) || (x.wIsExternal.Equals('Y') && x.wParentHotelRID.Equals(-1))).OrderBy(x => x.wSortSeqNo).Select(x => new Option() { Title = x.wCName, Key = x.RowID.ToString() }).ToList();
            __lstAll.Add(new Option { Title = "", Key = "0" });
            foreach (Option opt in __lst)
                __lstAll.Add(opt);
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