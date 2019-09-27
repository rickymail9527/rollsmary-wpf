using System.ComponentModel;
using System.Linq;

namespace RollsMary.Share.Models {
    public class KPITeamTargetSetImportModel {
        [Description("部門")]
        public string wDeptCName { get; set; }

        public long wDeptRid {
            get {
                return Global.OptionLst.DepartmentLst.Options.Where(m => m.Title == wDeptCName).Select(s => s.KeyID).FirstOrDefault() ?? 0;
            }
        }

        [Description("小組")]
        public string wTeamName { get; set; }

        public long wTeamRid { get; set; }

        [Description("週期")]
        public string wYearMth { get; set; }

        [Description("組別ID")]
        public string wGroupIDStr { get; set; }

        public string wGroupID {
            get {
                return Global.OptionLst.MDTeamLst.Options.Where(m => m.Title == wGroupIDStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("目標類型")]
        public string wTypeStr { get; set; }

        public string wType {
            get {
                string rtn = "";

                switch (wTypeStr) {
                    case "開發目標":
                        rtn = "KPI_DEVELOP";
                        break;
                    case "回M目標":
                        rtn = "KPI_RETURNM";
                        break;
                }

                return rtn;
            }
        }

        [Description("分")]
        public int wPoint { get; set; }

        [Description("目標%")]
        public decimal wTarget { get; set; }

        [Description("金額")]
        public decimal wAmount { get; set; }
    }
}
