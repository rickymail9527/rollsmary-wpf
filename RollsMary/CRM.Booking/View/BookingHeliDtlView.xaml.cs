using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class BookingHeliDtlView : BaseCore {

        public BookingHeliDtlView() {
            this.DataContext = ViewModelLocator.BookingHeliDtlViewMain(null);
            InitializeComponent();
        }

        public BookingHeliDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingHeliDtlViewMain(null);
            InitializeComponent();
        }
    }
}