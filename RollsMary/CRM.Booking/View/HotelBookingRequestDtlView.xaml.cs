using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestDtlView.xaml
    /// </summary>
    public partial class HotelRequestDtlView : BaseCore {

        public HotelRequestDtlView() {
            this.DataContext = ViewModelLocator.HotelBookingRequestDtlViewMain(null);
            InitializeComponent();
        }

        public HotelRequestDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelBookingRequestDtlViewMain(null);
            InitializeComponent();
        }
    }
}