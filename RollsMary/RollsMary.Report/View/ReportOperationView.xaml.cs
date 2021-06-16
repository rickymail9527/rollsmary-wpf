using RollsMary.Base.View;

namespace RollsMary.Report.View {
    /// <summary>
    /// Description for ReportOperationView.
    /// </summary>
    public partial class ReportOperationView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the ReportOperationView class.
        /// </summary>
        public ReportOperationView() {
            InitializeComponent();
            this.DataContext = ViewModel.ViewModelLocator.ReportOperation(null);
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ReportOperation(null);
        }
    }
}