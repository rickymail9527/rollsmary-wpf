using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingCheckInLstView.xaml
    /// </summary>
    public partial class BookingCheckInPassengerLstView : BaseCore {

        public BookingCheckInPassengerLstView() {
            this.DataContext = ViewModelLocator.BookingCheckInPassengerLstView(null);
            InitializeComponent();
        }

        public BookingCheckInPassengerLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingCheckInPassengerLstView(null);
            InitializeComponent();
        }
    }
}