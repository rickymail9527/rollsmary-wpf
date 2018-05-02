using RollsMary.Report.ReportService;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.ComponentModel;
using System.Windows.Controls;

namespace RollsMary.Report.Model {
    public class ReportSysGroupModel : ModelBase {
        public GetReportGrpListResult Group { get; set; }
        public ICollectionView ItemList { get; set; }
    }
}
