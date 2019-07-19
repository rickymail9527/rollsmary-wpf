using RollsMary.Base.View;


namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for OperatingApprovalView.xaml
    /// </summary>
    public partial class PlaceNotifyApprovalView : BaseCore {
        public PlaceNotifyApprovalView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceNotifyApproval(null);
            InitializeComponent();
        }

        public PlaceNotifyApprovalView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceNotifyApproval(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceNotifyApproval(null);
        }
    }
}
