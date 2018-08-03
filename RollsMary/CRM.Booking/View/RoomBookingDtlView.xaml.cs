using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestDtlView.xaml
    /// </summary>
    public partial class RoomBookingDtlView : BaseCore {

        public RoomBookingDtlView() {
            this.DataContext = ViewModelLocator.RoomBookingDtlViewMain(null);
            InitializeComponent();
        }

        public RoomBookingDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomBookingDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}