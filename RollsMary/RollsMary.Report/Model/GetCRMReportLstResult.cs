
namespace RollsMary.Report.CRMReportService {
    public partial class GetCRMReportLstResult {
        public string SysGroup { get; set; }

        private string title;
        public string Title {
            get { return title; }
            set {
                if (title != value) {
                    title = value;
                    this.RaisePropertyChanged("Title");
                }
            }
        }

        private bool isExpanded;
        public bool IsExpanded {
            get { return isExpanded; }
            set {
                if (isExpanded != value) {
                    isExpanded = value;
                    this.RaisePropertyChanged("IsExpanded");
                }
            }
        }
    }
}
