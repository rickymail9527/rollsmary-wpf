using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMDeptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CRMDeptLst() {
            __lst = SysInfo.Department.Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp).OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = x.wCName, Key = x.RowID.ToString() }).ToList();
            __lstAll.Add(new Option() { Title = Lang.global_txtCompanyGroup, Key = "" });
            __lstAll.AddRange(__lst);
        }

        //private static List<DepartmentModel> __Department = new List<DepartmentModel>();

        //public static List<DepartmentModel> Department {
        //    get {
        //        return __Department;
        //    }

        //    set {
        //        __Department = value;
        //    }
        //}

        public static List<Option> Options {
            get {
                //if (Share.Global.SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                //    __lst = Func.Get_ValueSource("DEPT", false);
                //}
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                //if (Share.Global.SysInfo.mLookup.Count > 0 && __lstAll.Count == 0) {
                //    __lstAll = Func.Get_ValueSource("DEPT", true);
                //}
                return __lstAll;
            }
        }



        //private static List<CRMDeptModel> __lst = new List<CRMDeptModel>();

        //static CRMDeptLst() {
        //    __lst.Add(new CRMDeptModel() { RowID = 1, wCode = "ACCOUNT", wCName = "會計部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 2, wCode = "ACCOUNT", wCName = "會計部", wUserLineGrp = "F" });
        //    __lst.Add(new CRMDeptModel() { RowID = 3, wCode = "ACCOUNT", wCName = "會計部", wUserLineGrp = "H" });
        //    __lst.Add(new CRMDeptModel() { RowID = 4, wCode = "ACCOUNT", wCName = "會計部", wUserLineGrp = "N" });
        //    __lst.Add(new CRMDeptModel() { RowID = 5, wCode = "ACCOUNT", wCName = "會計部", wUserLineGrp = "Q" });
        //    __lst.Add(new CRMDeptModel() { RowID = 6, wCode = "ACCOUNT", wCName = "會計部", wUserLineGrp = "R" });
        //    __lst.Add(new CRMDeptModel() { RowID = 7, wCode = "ACCOUNT", wCName = "會計部", wUserLineGrp = "V" });
        //    __lst.Add(new CRMDeptModel() { RowID = 8, wCode = "ADMIN", wCName = "總管部", wUserLineGrp = "I" });
        //    __lst.Add(new CRMDeptModel() { RowID = 9, wCode = "AUDITOR", wCName = "核數師", wUserLineGrp = "" });

        //    __lst.Add(new CRMDeptModel() { RowID = 10, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 11, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "F" });
        //    __lst.Add(new CRMDeptModel() { RowID = 12, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "H" });
        //    __lst.Add(new CRMDeptModel() { RowID = 13, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "N" });
        //    __lst.Add(new CRMDeptModel() { RowID = 14, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "P" });

        //    __lst.Add(new CRMDeptModel() { RowID = 15, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "Q" });
        //    __lst.Add(new CRMDeptModel() { RowID = 16, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "R" });
        //    __lst.Add(new CRMDeptModel() { RowID = 17, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "U" });
        //    __lst.Add(new CRMDeptModel() { RowID = 18, wCode = "CAGE", wCName = "賬房", wUserLineGrp = "V" });

        //    __lst.Add(new CRMDeptModel() { RowID = 19, wCode = "CENTRALCREDIT", wCName = "中央信貸部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 20, wCode = "CLIENT", wCName = "客戶", wUserLineGrp = "ZU" });


        //    __lst.Add(new CRMDeptModel() { RowID = 21, wCode = "CRM", wCName = "CRM", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 22, wCode = "DEVELOP", wCName = "市場拓展部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 23, wCode = "FINANCIAL", wCName = "財務部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 24, wCode = "FRONT", wCName = "市場及貴賓部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 25, wCode = "FRONT", wCName = "場面", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 26, wCode = "HKSERV", wCName = "香港服務部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 27, wCode = "HOUSEKEEPER", wCName = "業務發展部", wUserLineGrp = "" });

        //    __lst.Add(new CRMDeptModel() { RowID = 28, wCode = "IT", wCName = "I.T部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 29, wCode = "IT", wCName = "I.T部", wUserLineGrp = "F" });
        //    __lst.Add(new CRMDeptModel() { RowID = 30, wCode = "IT", wCName = "I.T部", wUserLineGrp = "H" });
        //    __lst.Add(new CRMDeptModel() { RowID = 31, wCode = "IT", wCName = "I.T部", wUserLineGrp = "I" });
        //    __lst.Add(new CRMDeptModel() { RowID = 32, wCode = "IT", wCName = "I.T部", wUserLineGrp = "N" });
        //    __lst.Add(new CRMDeptModel() { RowID = 33, wCode = "IT", wCName = "I.T部", wUserLineGrp = "P" });
        //    __lst.Add(new CRMDeptModel() { RowID = 34, wCode = "IT", wCName = "I.T部", wUserLineGrp = "Q" });
        //    __lst.Add(new CRMDeptModel() { RowID = 35, wCode = "IT", wCName = "I.T部", wUserLineGrp = "R" });
        //    __lst.Add(new CRMDeptModel() { RowID = 36, wCode = "IT", wCName = "I.T部", wUserLineGrp = "U" });
        //    __lst.Add(new CRMDeptModel() { RowID = 37, wCode = "IT", wCName = "I.T部", wUserLineGrp = "V" });

        //    __lst.Add(new CRMDeptModel() { RowID = 38, wCode = "MEMBER", wCName = "會籍部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 39, wCode = "PHILPSERV", wCName = "菲律賓部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 40, wCode = "ROOM", wCName = "客戶服務部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 44, wCode = "TEST", wCName = "TESTC", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 41, wCode = "UO", wCName = "UO", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 42, wCode = "VEHICLE", wCName = "車務部", wUserLineGrp = "" });
        //    __lst.Add(new CRMDeptModel() { RowID = 43, wCode = "VIPCLUB", wCName = "貴賓會", wUserLineGrp = "V" });
        //}

        //public static List<CRMDeptModel> Options { get { return __lst.Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp).OrderBy(x => x.wCName).ToList(); } }
    }
}