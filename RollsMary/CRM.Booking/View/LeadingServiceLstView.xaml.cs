using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestLstView.xaml
    /// </summary>
    public partial class LeadingServiceLstView : BaseCore {

        public LeadingServiceLstView() {
            this.DataContext = ViewModelLocator.LeadingServiceLstViewMain(null);
            InitializeComponent();
        }

        public LeadingServiceLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.LeadingServiceLstViewMain(pKey);
            InitializeComponent();
        }
    }
}