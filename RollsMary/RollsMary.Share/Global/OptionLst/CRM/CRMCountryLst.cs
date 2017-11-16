using System.Collections.Generic;
using RollsMary.Share.Models;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMCountryLst {
        private static List<CountryCodeModel> __lst = new List<CountryCodeModel>();

        static CRMCountryLst() {
            if (SysInfo.vwCountry.Count > 0) {
                __lst = SysInfo.CountryCode;
            }
        }

        public static List<CountryCodeModel> Countries { get { return __lst; } }
    }       


    
}
