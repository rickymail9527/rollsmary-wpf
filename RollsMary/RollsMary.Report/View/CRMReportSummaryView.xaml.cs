using RollsMary.Base.View;
using RollsMary.Report.ViewModel;

namespace RollsMary.Report.View {

    /// <summary>
    /// Description for AgentSummaryView.
    /// </summary>
    public partial class CRMReportSummaryView : BaseCore {

        public CRMReportSummaryView() : this(null) {
        }

        public CRMReportSummaryView(string pKey = null) {
            this.DataContext = ViewModelLocator.CRMReportSummary(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CRMReportSummary(null);
        }
    }
}