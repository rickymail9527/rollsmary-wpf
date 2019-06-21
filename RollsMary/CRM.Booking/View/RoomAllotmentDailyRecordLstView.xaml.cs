using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RoomAllotmentDailyRecordLstView : BaseCore {

        public RoomAllotmentDailyRecordLstView() {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyRecordLstViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentDailyRecordLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyRecordLstViewMain(pKey);
            InitializeComponent();
        }
    }
}