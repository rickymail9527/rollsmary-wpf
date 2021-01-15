using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class HotelAllotmentDailyRecordLstView : BaseCore {

        public HotelAllotmentDailyRecordLstView() {
            this.DataContext = ViewModelLocator.HotelAllotmentDailyRecordLstViewMain(null);
            InitializeComponent();
        }

        public HotelAllotmentDailyRecordLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.HotelAllotmentDailyRecordLstViewMain(pKey);
            InitializeComponent();
        }
    }
}