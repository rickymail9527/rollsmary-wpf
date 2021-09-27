using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingShowTicketLstView.xaml
    /// </summary>
    public partial class BookingShowTicketLstView : BaseCore {

        public BookingShowTicketLstView() {
            this.DataContext = ViewModelLocator.BookingShowTicketInfoLstViewMain(null);
            InitializeComponent();
        }

        public BookingShowTicketLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingShowTicketInfoLstViewMain(null);
            InitializeComponent();
        }
    }
}