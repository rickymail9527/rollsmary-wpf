using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for BookingFerryLstView.xaml
    /// </summary>
    public partial class TravelAgencyInvoiceLstView : BaseCore {

        public TravelAgencyInvoiceLstView() {
            this.DataContext = ViewModelLocator.TravelAgencyInvoiceLstViewMain(null);
            InitializeComponent();
        }

        public TravelAgencyInvoiceLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.TravelAgencyInvoiceLstViewMain(null);
            InitializeComponent();
        }
    }
}