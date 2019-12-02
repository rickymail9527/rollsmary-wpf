using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class RoomAllotmentDailyLstView : BaseCore {

        public RoomAllotmentDailyLstView() {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyLstViewMain(null);
            InitializeComponent();
        }

        public RoomAllotmentDailyLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.RoomAllotmentDailyLstViewMain(pKey);
            InitializeComponent();
        }
    }
}