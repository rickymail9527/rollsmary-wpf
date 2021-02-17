
namespace RollsMary.Report.ReportService {
    public partial class GetReportListResult {
        private string __title;

        public string Title {
            get { return __title; }
            set { __title = value; RaisePropertyChanged("Title"); }
        }

        public string SysGroup { get; set; }

        private bool __IsExpanded = false;
        public bool IsExpanded {
            get { return __IsExpanded; }
            set { __IsExpanded = value;RaisePropertyChanged("IsExpanded"); }
        }
    }
}
