using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingRestaurantDtlView.xaml
    /// </summary>
    public partial class BookingRestaurantDtlView : BaseCore {

        public BookingRestaurantDtlView() {
            this.DataContext = ViewModelLocator.BookingRestaurantDtlViewMain(null);
            InitializeComponent();
        }

        public BookingRestaurantDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingRestaurantDtlViewMain(null);
            InitializeComponent();
        }
    }
}