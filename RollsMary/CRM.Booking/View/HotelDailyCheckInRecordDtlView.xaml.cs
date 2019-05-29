using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelDailyCheckInRecordDtlView.xaml
    /// </summary>
    public partial class HotelDailyCheckInRecordDtlView : BaseCore {

        public HotelDailyCheckInRecordDtlView() {
            this.DataContext = ViewModelLocator.HotelDailyCheckInRecordDtlViewModelMain(null);
            InitializeComponent();
        }

        public HotelDailyCheckInRecordDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelDailyCheckInRecordDtlViewModelMain(pKey);
            InitializeComponent();
        }
    }
}