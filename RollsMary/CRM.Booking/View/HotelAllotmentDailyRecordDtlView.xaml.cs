using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class HotelAllotmentDailyRecordDtlView : BaseCore {

        public HotelAllotmentDailyRecordDtlView() {
            this.DataContext = ViewModelLocator.HotelAllotmentDailyRecordDtlViewMain(null);
            InitializeComponent();
        }

        public HotelAllotmentDailyRecordDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelAllotmentDailyRecordDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}