using RollsMary.Base.View;

namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for IOUPenaltyStatusView.xaml
    /// </summary>
    public partial class IOUPenaltyStatusView : BaseCore {

        public IOUPenaltyStatusView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.IOUPenaltyStatus(null);
            InitializeComponent();
        }

        public IOUPenaltyStatusView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.IOUPenaltyStatus(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOUPenaltyStatus(null);
        }
    }
}
