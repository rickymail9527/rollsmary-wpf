using System.ComponentModel;
using System.Linq;

namespace RollsMary.Share.Models {
    public class KPICommSetImportModel {
        [Description("部門")]
        public string wDeptCName { get; set; }

        public long wDeptRid {
            get {
                return Global.OptionLst.DepartmentLst.Options.Where(m => m.Title == wDeptCName).Select(s => s.KeyID).FirstOrDefault() ?? 0;
            }
        }

        [Description("年份")]
        public string wYear { get; set; }

        [Description("月份")]
        public string wMonth { get; set; }

        [Description("組")]
        public string wGroupIDStr { get; set; }

        public string wGroupID {
            get {
                return Global.OptionLst.MDTeamLst.Options.Where(m => m.Title == wGroupIDStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("轉碼種類")]
        public string wCommTypeStr { get; set; }

        public string wCommType {
            get {
                return Global.OptionLst.KPICommType.Options.Where(m => m.Title == wCommTypeStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("地區")]
        public string wLocationStr { get; set; }

        public string wLocation {
            get {
                return Global.OptionLst.LocationLst.Options.Where(m => m.Title == wLocationStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("組別地區")]
        public string wTeamLocationStr { get; set; }

        public string wTeamLocation {
            get {
                return Global.OptionLst.LocationLst.Options.Where(m => m.Title == wTeamLocationStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("數類")]
        public string wTypeStr { get; set; }

        public char wType {
            get {
                var _tmp = Global.OptionLst.ChipTypeOptLst.Options.Where(m => m.Title == wTypeStr).Select(s => s.Key).FirstOrDefault();
                return _tmp == null ? ' ' : _tmp[0];
            }
        }

        [Description("上下數")]
        public string wWinLossTypeStr { get; set; }

        public char wWinLossType {
            get {
                var _tmp = Global.OptionLst.KPIWinLossTypeLst.Options.Where(m => m.Title == wWinLossTypeStr).Select(s => s.Key).FirstOrDefault();
                return _tmp == null ? ' ' : _tmp[0];
            }
        }

        [Description("貨幣")]
        public string wCurrCodeStr { get; set; }

        public string wCurrCode {
            get {
                return Global.OptionLst.CurrCodeLst.Options.Where(m => m.Title == wCurrCodeStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("老闆客")]
        public string wIsBossCustomerStr { get; set; }

        public string wIsBossCustomer {
            get {
                return Global.OptionLst.YesNoOptLst.Options.Where(m => m.Title == wIsBossCustomerStr).Select(s => s.Key).FirstOrDefault();
            }
        }

        [Description("佣金(每10萬)")]
        public decimal wCommRate { get; set; }
    }
}
