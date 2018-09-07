using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestDtlView.xaml
    /// </summary>
    public partial class TravelAgencyInvoiceDtlView : BaseCore {

        public TravelAgencyInvoiceDtlView() {
            this.DataContext = ViewModelLocator.TravelAgencyInvoiceDtlViewMain(null);
            InitializeComponent();
        }

        public TravelAgencyInvoiceDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.TravelAgencyInvoiceDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}