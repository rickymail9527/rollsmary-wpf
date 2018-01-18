using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class LocationGrpLst {
        private static List<Option> __clst = new List<Option>();
        private static List<Option> __clstAll = new List<Option>();

        public static List<Option> Options {
            get {
                if (SysInfo.vwCountry.Count > 0 && __clst.Count == 0) {
                    foreach (vwCountryModel item in SysInfo.vwCountry) {
                        __clst.Add(new Option() { Key = item.wLocationGrp, Title = item.wTitle });
                    }
                }
                return __clst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (SysInfo.vwCountry.Count > 0 && __clstAll.Count == 0) {
                    __clstAll.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });
                    foreach (vwCountryModel item in SysInfo.vwCountry) {
                        __clstAll.Add(new Option() { Key = item.wLocationGrp, Title = item.wTitle });
                    }
                }
                return __clstAll;
            }
        }
    }
}