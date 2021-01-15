using RollsMary.Base.View;

namespace CRM.Other.View {
    /// <summary>
    /// Interaction logic for ComplaintRequestSummaryView.xaml
    /// </summary>
    public partial class ComplaintRequestSummaryView : BaseCore {
        public ComplaintRequestSummaryView() {
            this.DataContext = ViewModel.ViewModelLocator.ComplaintRequestSummary(null);
            InitializeComponent();
        }
        public ComplaintRequestSummaryView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ComplaintRequestSummary(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ComplaintRequestSummary(null);
        }
    }
}
