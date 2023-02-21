using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingAirTicketLstView.xaml
    /// </summary>
    public partial class BookingAirTicketLstView : BaseCore {

        public BookingAirTicketLstView() {
            this.DataContext = ViewModelLocator.BookingAirTicketLstViewMain(null);
            InitializeComponent();
        }

        public BookingAirTicketLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingAirTicketLstViewMain(null);
            InitializeComponent();
        }
    }
}