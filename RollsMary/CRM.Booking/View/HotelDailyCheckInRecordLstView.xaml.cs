using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelDailyCheckInRecordLstView.xaml
    /// </summary>
    public partial class HotelDailyCheckInRecordLstView : BaseCore {

        public HotelDailyCheckInRecordLstView() {
            this.DataContext = ViewModelLocator.HotelDailyCheckInRecordLstViewMain(null);
            InitializeComponent();
        }

        public HotelDailyCheckInRecordLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelDailyCheckInRecordLstViewMain(null);
            InitializeComponent();
        }
    }
}