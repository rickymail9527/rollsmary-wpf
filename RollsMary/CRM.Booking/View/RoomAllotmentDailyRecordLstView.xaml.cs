using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RoomAllotmentDailyRecordLstView : BaseCore {

        public RoomAllotmentDailyRecordLstView() {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyLstViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentDailyRecordLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyLstViewMain(pKey);
            InitializeComponent();
        }
    }
}