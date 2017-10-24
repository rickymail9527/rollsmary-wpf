using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class CageLst {
        //private static List<Option> __lst = new List<Option>();
        private static List<CageOption> __lstAll = new List<CageOption>();
        private static List<CageOption> __lstCage = new List<CageOption>();

        static CageLst() {
            foreach (var item in SysInfo.UcCompany) {
                __lstAll.Add(new CageOption() { Key = item.wCageCodeIn ?? "", Title = item.wCageCName ?? "", wCompNo = item.wCompNo, wCageCName = item.wCageCName ?? "", wCageCodeIn = item.wCageCodeIn ?? "" });
            }

            __lstCage.AddRange(__lstAll.Where(q => q.Key != "" && q.Key != null));
        }

        //public static List<Option> Options { get { return __lst; } }

        public static List<CageOption> Options { get { return __lstCage; } }


        public static List<CageOption> OptionsAll { get { return __lstAll; } }




    }
}