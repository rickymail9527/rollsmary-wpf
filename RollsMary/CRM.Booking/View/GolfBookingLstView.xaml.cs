using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    public partial class GolfBookingLstView : BaseCore {

        public GolfBookingLstView() {
            this.DataContext = ViewModelLocator.GolfBookingLstViewMain(null);
            InitializeComponent();
        }

        public GolfBookingLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.GolfBookingLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
