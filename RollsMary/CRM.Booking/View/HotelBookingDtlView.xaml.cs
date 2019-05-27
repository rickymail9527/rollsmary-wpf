using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelBookingDtlView.xaml
    /// </summary>
    public partial class HotelBookingDtlView : BaseCore {

        public HotelBookingDtlView() {
            this.DataContext = ViewModelLocator.HotelBookingDtlViewMain(null);
            InitializeComponent();
        }

        public HotelBookingDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelBookingDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}