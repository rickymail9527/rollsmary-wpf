using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for HotelDailyCheckInRecordLstView.xaml
    /// </summary>
    public partial class ChangeCheckInDateLstView : BaseCore {

        public ChangeCheckInDateLstView() {
            this.DataContext = ViewModelLocator.ChangeCheckInDateLstViewMain(null);
            InitializeComponent();
        }

        public ChangeCheckInDateLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.ChangeCheckInDateLstViewMain(null);
            InitializeComponent();
        }
    }
}