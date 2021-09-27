using RollsMary.Base.View;


namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for OperatingApprovalView.xaml
    /// </summary>
    public partial class OperatingApprovalView : BaseCore {
        public OperatingApprovalView() {
            this.DataContext = ViewModel.ViewModelLocator.OperatingApproval(null);
            InitializeComponent();
        }

        public OperatingApprovalView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.OperatingApproval(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperatingApproval(null);
        }
    }
}
