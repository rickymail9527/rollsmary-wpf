using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestLstView.xaml
    /// </summary>
    public partial class HotelBookingLstView : BaseCore {

        public HotelBookingLstView() {
            this.DataContext = ViewModelLocator.HotelBookingLstViewMain(null);
            InitializeComponent();
        }

        public HotelBookingLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelBookingLstViewMain(pKey);
            InitializeComponent();
        }
    }
}