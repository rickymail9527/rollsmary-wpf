using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {
    public class ServiceChoiceOptLst {
        private static List<Option> __lst = new List<Option>();

        static ServiceChoiceOptLst() {
            //if (__lst == null) {
            __lst = new List<Option>();

            //__lst.Add(new Option() { Key = "A", Title = Lang.txtTravelArrangement });
            //__lst.Add(new Option() { Key = "B", Title = Lang.txtServiceInfo });
            //__lst.Add(new Option() { Key = "C", Title = Lang.txtActivityInfo });
            //__lst.Add(new Option() { Key = "D", Title = Lang.txtPresentEat });
            //__lst.Add(new Option() { Key = "E", Title = Lang.txtSmallGift });
            //__lst.Add(new Option() { Key = "F", Title = Lang.txtDateMeet });

            if (SysInfo.mLookup.Count > 0) {
                __lst.AddRange(SysInfo.mLookup.Where(w => w.wType == "SERVICECHOICE").Select(s => new Option() { Key = s.wCode, Title = s.wTitle }).ToList());
            }
        }

        //}
        public static List<Option> Options { get { return __lst; } }
    }
}
