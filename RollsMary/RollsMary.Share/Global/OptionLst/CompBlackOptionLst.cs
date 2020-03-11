using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CompBlackOptionLst {
        private static List<Option> __lst;

        private static void Reload() {
            __lst = new List<Option>();
            List<UcCompanyModel> UcCompanyLst = RollsMary.Share.Global.OptionLst.UcCompanyLst.OptionsAllGrp;
            //公司
            foreach (var i in UcCompanyLst) {
                if (i.wCageCodeIn != "")
                    __lst.Add(new Option() { Key = i.wCageCodeIn, Title = i.wCageCName });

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