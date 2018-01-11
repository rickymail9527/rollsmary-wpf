using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingRestaurantLstView.xaml
    /// </summary>
    public partial class BookingRestaurantLstView : BaseCore {

        public BookingRestaurantLstView() {
            this.DataContext = ViewModelLocator.BookingRestaurantLstViewMain(null);
            InitializeComponent();
        }

        public BookingRestaurantLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.BookingRestaurantLstViewMain(null);
            InitializeComponent();
        }
    }
}