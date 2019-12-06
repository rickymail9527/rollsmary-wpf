using CRM.Report.ViewModel;
using RollsMary.Base.View;

namespace CRM.Report.View {

    /// <summary>
    /// Description for AgentSummaryView.
    /// </summary>
    public partial class ReportSummaryView : BaseCore {

        public ReportSummaryView() : this(null) {
        }

        public ReportSummaryView(string pKey = null) {
            this.DataContext = ViewModelLocator.ReportSummary(pKey);
            InitializeComponent();
        }
    }
}