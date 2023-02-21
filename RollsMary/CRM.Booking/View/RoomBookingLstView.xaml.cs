using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    public partial class RoomBookingLstView : BaseCore {

        public RoomBookingLstView() {
            this.DataContext = ViewModelLocator.RoomBookingLstViewMain(null);
            InitializeComponent();
        }

        public RoomBookingLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomBookingLstViewMain(pKey);
            InitializeComponent();
        }
    }
}