using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestDtlView.xaml
    /// </summary>
    public partial class PickupServiceDtlView : BaseCore {

        public PickupServiceDtlView() {
            this.DataContext = ViewModelLocator.PickupServiceDtlViewMain(null);
            InitializeComponent();
        }

        public PickupServiceDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PickupServiceDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}