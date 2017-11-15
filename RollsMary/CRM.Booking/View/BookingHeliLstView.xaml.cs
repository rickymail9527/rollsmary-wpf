using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HelicopterTicketBookingLstView.xaml
    /// </summary>
    public partial class BookingHeliLstView : BaseCore {

        public BookingHeliLstView() {
            this.DataContext = ViewModelLocator.BookingHeliLstViewMain(null);
            InitializeComponent();
        }

        public BookingHeliLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingHeliLstViewMain(null);
            InitializeComponent();
        }
    }
}