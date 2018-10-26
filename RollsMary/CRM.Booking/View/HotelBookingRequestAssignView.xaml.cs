using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestDtlView.xaml
    /// </summary>
    public partial class HotelBookingRequestAssignView : BaseCore {

        public HotelBookingRequestAssignView() {
            this.DataContext = ViewModelLocator.HotelBookingRequestAssignViewMain(null);
            InitializeComponent();
        }

        public HotelBookingRequestAssignView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelBookingRequestAssignViewMain(null);
            InitializeComponent();
        }
    }
}