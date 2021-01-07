using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class UcCompanyLst {
        private static List<UcCompanyModel> __lst = new List<UcCompanyModel>();
        private static List<UcCompanyModel> __lstAll = new List<UcCompanyModel>();
        private static List<UcCompanyModel> __lstGrp = new List<UcCompanyModel>();
        private static List<UcCompanyModel> __lstAllGrp = new List<UcCompanyModel>();//包括集團和全部

        static UcCompanyLst() {
            __lst = SysInfo.UcCompany.Where(x => x.wCompNo != 0).ToList();

            __lstAll.Add(new Share.Models.UcCompanyModel() { wCompNo = 0, wCageCodeIn = "", wCName = Lang.txtSearchComboEmpty, wCageCName = Lang.txtSearchComboEmpty, wLocation = "ALL", wSortSeq = 0 });
            __lstAll.AddRange(__lst);

            __lstGrp.Add(new Share.Models.UcCompanyModel() { wCompNo = 0, wCageCodeIn = "", wCName = Lang.typeCompAll, wCageCName = Lang.typeCompAll, wLocation = "ALL", wSortSeq = 0 });
            __lstGrp.AddRange(__lst);

            __lstAllGrp.Add(new Share.Models.UcCompanyModel() { wCompNo = -1, wCageCodeIn = "", wCName = Lang.txtSearchComboEmpty, wCageCName = Lang.txtSearchComboEmpty, wLocation = "ALL", wSortSeq = 0 });
            __lstAllGrp.Add(new Share.Models.UcCompanyModel() { wCompNo = 0, wCageCodeIn = "", wCName = Lang.typeCompAll, wCageCName = Lang.typeCompAll, wLocation = "ALL", wSortSeq = 0 });
            __lstAllGrp.AddRange(__lst);
        }

        public static List<UcCompanyModel> Options { get { return __lst; } }

        public static List<UcCompanyModel> OptionsAll { get { return __lstAll; } }
        public static List<UcCompanyModel> OptionsGrp { get { return __lstGrp; } }
        public static List<UcCompanyModel> OptionsAllGrp { get { return __lstAllGrp; } }
    }
}