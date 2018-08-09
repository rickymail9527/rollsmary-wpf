namespace CRM.Report.ReportService {
    public partial class GetReportGrpListResult {
        private string __title;
        public string Title {
            get { return __title; }
            set { __title = value; }
        }

        private bool __IsExpanded = false;
        public bool IsExpanded {
            get { return __IsExpanded; }
            set { __IsExpanded = value; }
        }
    }
}
