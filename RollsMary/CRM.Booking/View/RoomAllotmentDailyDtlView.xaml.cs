using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RoomAllotmentDailyDtlView : BaseCore {

        public RoomAllotmentDailyDtlView() {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyDtlViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentDailyDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}