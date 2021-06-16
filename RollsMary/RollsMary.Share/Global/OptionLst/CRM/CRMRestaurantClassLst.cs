using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMRestaurantClassLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CRMRestaurantClassLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSource("CRM_REST_CLASS", false);
            }

            if (SysInfo.mLookup.Count > 0 && __lstAll.Count == 0) {
                __lstAll = Func.Get_ValueSource("CRM_REST_CLASS", true);
            }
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
