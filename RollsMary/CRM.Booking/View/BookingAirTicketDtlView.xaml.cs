using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class BookingAirTicketDtlView : BaseCore {

        public BookingAirTicketDtlView() {
            this.DataContext = ViewModelLocator.BookingAirTicketDtlViewMain(null);
            InitializeComponent();
        }

        public BookingAirTicketDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingAirTicketDtlViewMain(null);
            InitializeComponent();
        }
    }
}