using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelRequestDtlView.xaml
    /// </summary>
    public partial class TourGuideDtlView : BaseCore {

        public TourGuideDtlView() {
            this.DataContext = ViewModelLocator.TourGuideDtlViewMain(null);
            InitializeComponent();
        }

        public TourGuideDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.TourGuideDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}