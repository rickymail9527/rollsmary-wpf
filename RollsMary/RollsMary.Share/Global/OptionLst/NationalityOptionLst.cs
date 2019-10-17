using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class NationalityOptionLst {
        private static List<Option> __lst;

        private static void Reload() {
            __lst = new List<Option>();
            List<mCountryDtlModel> CountryDtlLst = SysInfo.CountryDtlModel;
            //國籍
            __lst.Add(new Option() { Key = "", Title = "" });
            foreach (var i in CountryDtlLst) {
                if (i.wLevel == 0) {
                    __lst.Add(new Option() { Key = i.wCountryCode, Title = i.wCName });
                }
            }
        }
        public static List<Option> Options {
            get {
                if (__lst == null) Reload();
                return __lst;
            }
        }

    }
}