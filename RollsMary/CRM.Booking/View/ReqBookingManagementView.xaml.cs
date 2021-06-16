using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for ReqBookingManagementView.xaml
    /// </summary>
    public partial class ReqBookingManagementView : BaseCore {
        public ReqBookingManagementView() {
            this.DataContext = ViewModel.ViewModelLocator.ReqBookingManagement(null);
            InitializeComponent();
        }

        public ReqBookingManagementView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ReqBookingManagement(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ReqBookingManagement(null);
        }
    }
}
