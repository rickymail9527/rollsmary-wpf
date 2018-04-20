using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {

    /// <summary>
    /// Interaction logic for Hotel
    /// </summary>
    public partial class ChangeCheckinDateDtlView : BaseCore {

        public ChangeCheckinDateDtlView() {
            this.DataContext = ViewModelLocator.ChangeCheckinDateDtlViewMain(null);
            InitializeComponent();
        }

        public ChangeCheckinDateDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ChangeCheckinDateDtlViewMain(null);
            InitializeComponent();
        }
    }
}