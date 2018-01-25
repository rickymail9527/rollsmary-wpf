using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for CashTransferLstView.xaml
    /// </summary>
    public partial class CashTransferLstView : BaseCore {
        public CashTransferLstView() {
            this.DataContext = ViewModelLocator.CashTransferLstViewMain(null);
            InitializeComponent();
        }

        public CashTransferLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.CashTransferLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
