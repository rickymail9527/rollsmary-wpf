using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class BookingFerryTicketsAllotmentView : BaseCore {

        public BookingFerryTicketsAllotmentView() {
            this.DataContext = ViewModelLocator.BookingFerryTicketsAllotmentViewMain(null);
            InitializeComponent();
        }

        public BookingFerryTicketsAllotmentView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingFerryTicketsAllotmentViewMain(null);
            InitializeComponent();
        }
    }
}