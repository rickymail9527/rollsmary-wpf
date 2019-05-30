using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class DepartmentLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAgentRemark = new List<Option>();
        private static List<Option> __lstRealDept = new List<Option>();
        private static List<Option> __lstRealDeptWithCode = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();
        private static List<Option> __lstRealDeptAll = new List<Option>();
        private static List<Option> __lstRealDeptWithCRMCode = new List<Option>();

        static DepartmentLst() {
            __lst = SysInfo.Department.Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp).OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = x.wCName, Key = x.wCode, KeyID = x.RowID }).ToList();
            __lstAgentRemark = SysInfo.Department.Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsForAgentRemark == 'Y').OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = x.wCName, Key = x.wCode, KeyID = x.RowID }).ToList();
            __lstRealDept = SysInfo.Department.Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y').OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = x.wCName, Key = x.wCode, KeyID = x.RowID }).ToList();
            __lstRealDeptWithCode = SysInfo.Department.Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y').OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = (x.wCode + " - " + x.wCName), Key = x.wCode, KeyID = x.RowID }).ToList();
            __lstAll.Add(new Option() { Title = Lang.global_txtCompanyGroup, Key = "", KeyID = 0 });
            __lstAll.AddRange(__lst);
            __lstRealDeptAll.Add(new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 });
            __lstRealDeptAll.AddRange(__lstRealDept);
            __lstRealDeptWithCRMCode = SysInfo.Department.Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y').OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = (x.wDeptCode_CRM + " - " + x.wCName), Key = x.wCode, KeyID = x.RowID }).ToList();
        }


        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsForAgentRemark {
            get {
                return __lstAgentRemark;
            }
        }

        public static List<Option> OptionsForRealDept {
            get {
                return __lstRealDept;
            }
        }

        public static List<Option> OptionsForRealDeptWithCode {
            get {
                return __lstRealDeptWithCode;
            }
        }
        public static List<Option> OptionsForRealDeptWithCRMCode {
            get {
                return __lstRealDeptWithCRMCode;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }

        public static List<Option> OptionsForRealDeptAll {
            get {
                return __lstRealDeptAll;
            }
        }

    }
}