using RollsMary.Base.View;

namespace RollsMary.Report.View {

    /// <summary>
    /// Description for AgentSummaryView.
    /// </summary>
    public partial class ReportSummaryView : BaseCore {

        public ReportSummaryView() {
            this.DataContext = Report.ViewModel.ViewModelLocator.ReportSummary(null);
            InitializeComponent();
        }

        public ReportSummaryView(string pKey = null) {
            this.DataContext = Report.ViewModel.ViewModelLocator.ReportSummary(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ReportSummary(null);
        }
    }
}