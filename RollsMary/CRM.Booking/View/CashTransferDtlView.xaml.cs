using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View {
    /// <summary>
    /// Interaction logic for CashTransferDtlView.xaml
    /// </summary>
    public partial class CashTransferDtlView : BaseCore {
        public CashTransferDtlView() {
            this.DataContext = ViewModelLocator.CashTransferDtlViewMain(null);
            InitializeComponent();
        }

        public CashTransferDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.CashTransferDtlViewMain(pKey);
            InitializeComponent();
        }
    }
}
