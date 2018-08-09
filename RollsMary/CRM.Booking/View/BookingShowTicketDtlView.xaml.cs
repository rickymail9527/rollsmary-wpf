using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class BookingShowTicketDtlView : BaseCore {

        public BookingShowTicketDtlView() {
            this.DataContext = ViewModelLocator.BookingShowTicketDtlViewMain(null);
            InitializeComponent();
        }
    }
}