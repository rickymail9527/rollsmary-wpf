using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CountryLst {
        private static List<vwCountryModel> __clst = new List<vwCountryModel>();
        private static List<vwCountryModel> __clstAll = new List<vwCountryModel>();

        static CountryLst() {
            if (SysInfo.vwCountry.Count > 0 && __clst.Count == 0) {
                __clst = SysInfo.vwCountry;
            }

            if (__clst.Count > 0 && __clstAll.Count == 0) {
                //Share.Global.SysInfo.vwCountry.Insert(0, new vwCountry() { wLocation = "", wTitle = Lang.global_txtSelectAll, wCurrCode = "", wLocationGrp = "" });
                __clstAll.Add(new vwCountryModel() { wLocation = "", wTitle = Lang.global_txtSelectAll, wCurrCode = "", wLocationGrp = "" });
                __clstAll.AddRange(__clst);
            }
        }

        public static List<vwCountryModel> Countries { get { return __clst; } }

        public static List<vwCountryModel> CountriesAll { get { return __clstAll; } }
    }
}