using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class BookingFerryDtlView : BaseCore {

        public BookingFerryDtlView() {
            this.DataContext = ViewModelLocator.BookingFerryDtlViewMain(null);
            InitializeComponent();
        }

        public BookingFerryDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingFerryDtlViewMain(null);
            InitializeComponent();
        }
    }
}