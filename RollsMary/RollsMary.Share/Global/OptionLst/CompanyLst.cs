using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class CompanyLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CompanyLst() {
            foreach (var item in SysInfo.UcCompany) {
                __lstAll.Add(new Option() { Key = item.wCompNo.ToString(), Title = item.wCName });
            }

            __lst.AddRange(__lstAll.Where(q => q.Key != "0"));
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}