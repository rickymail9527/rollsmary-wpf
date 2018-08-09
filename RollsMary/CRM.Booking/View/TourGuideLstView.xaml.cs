using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestLstView.xaml
    /// </summary>
    public partial class TourGuideLstView : BaseCore {

        public TourGuideLstView() {
            this.DataContext = ViewModelLocator.TourGuideLstViewMain(null);
            InitializeComponent();
        }

        public TourGuideLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.TourGuideLstViewMain(pKey);
            InitializeComponent();
        }
    }
}