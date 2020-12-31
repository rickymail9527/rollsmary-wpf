using CRM.Booking.ViewModel;
using RollsMary.Base.View;

namespace CRM.Booking.View.UserControls {
    /// <summary>
    /// Interaction logic for UcRelatedCashTransferView.xaml
    /// </summary>
    public partial class UcRelatedCashTransferView : BaseCore {
        public UcRelatedCashTransferView() {
            this.DataContext = ViewModelLocator.UcRelatedCashTransferViewMain(null);
            InitializeComponent();
        }

        public UcRelatedCashTransferView(string pKey = null) {
            this.DataContext = ViewModelLocator.UcRelatedCashTransferViewMain(pKey);
            InitializeComponent();
        }
    }
}
