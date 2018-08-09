using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RoomAllotmentDailyRecordDtlView : BaseCore {

        public RoomAllotmentDailyRecordDtlView() {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyRecordDtlViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentDailyRecordDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyRecordDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}