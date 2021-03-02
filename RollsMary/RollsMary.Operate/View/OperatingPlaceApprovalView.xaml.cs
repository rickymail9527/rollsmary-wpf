using RollsMary.Base.View;


namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperatingPlaceApprovalView.xaml
    /// </summary>
    public partial class OperatingPlaceApprovalView : BaseCore {
        public OperatingPlaceApprovalView() {
            this.DataContext = ViewModel.ViewModelLocator.OperatingPlaceApproval(null);
            InitializeComponent();
        }

        public OperatingPlaceApprovalView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.OperatingPlaceApproval(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperatingPlaceApproval(null);
        }
    }
}
