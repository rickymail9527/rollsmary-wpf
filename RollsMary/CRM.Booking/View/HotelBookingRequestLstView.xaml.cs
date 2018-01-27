using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestLstView.xaml
    /// </summary>
    public partial class HotelBookingRequestLstView : BaseCore {

        public HotelBookingRequestLstView() {
            this.DataContext = ViewModelLocator.HotelBookingRequestLstViewMain(null);
            InitializeComponent();
        }

        public HotelBookingRequestLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelBookingRequestLstViewMain(pKey);
            InitializeComponent();
        }
    }
}