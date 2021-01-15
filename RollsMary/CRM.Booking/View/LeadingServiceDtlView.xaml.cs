using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestDtlView.xaml
    /// </summary>
    public partial class LeadingServiceDtlView : BaseCore {

        public LeadingServiceDtlView() {
            this.DataContext = ViewModelLocator.LeadingServiceDtlViewMain(null);
            InitializeComponent();
        }

        public LeadingServiceDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.LeadingServiceDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}