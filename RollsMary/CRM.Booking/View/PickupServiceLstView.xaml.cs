using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestLstView.xaml
    /// </summary>
    public partial class PickupServiceLstView : BaseCore {

        public PickupServiceLstView() {
            this.DataContext = ViewModelLocator.PickupServiceLstViewMain(null);
            InitializeComponent();
        }

        public PickupServiceLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.PickupServiceLstViewMain(pKey);
            InitializeComponent();
        }
    }
}