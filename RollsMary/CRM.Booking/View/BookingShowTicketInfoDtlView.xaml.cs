using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class BookingShowTicketInfoDtlView : BaseCore {

        public BookingShowTicketInfoDtlView() {
            this.DataContext = ViewModelLocator.BookingShowTicketInfoDtlViewMain(null);
            InitializeComponent();
        }

        public BookingShowTicketInfoDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingShowTicketInfoDtlViewMain(null);
            InitializeComponent();
        }
    }
}