using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for MDRequestRoomView.xaml
    /// </summary>
    public partial class CashTransferRefundLstView : BaseCore {
        public CashTransferRefundLstView() {
            this.DataContext = ViewModelLocator.CashTransferRefundLstViewMain(null);
            InitializeComponent();
        }

        public CashTransferRefundLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.CashTransferRefundLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
