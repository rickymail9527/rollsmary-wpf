using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for PurchaseConfirmQtyDtlView.xaml
    /// </summary>
    public partial class PurchaseConfirmQtyDtlView : BaseCore {
        public PurchaseConfirmQtyDtlView() {
            this.DataContext = ViewModelLocator.PurchaseConfirmQtyDtlViewMain(null);
            InitializeComponent();
        }
        public PurchaseConfirmQtyDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PurchaseConfirmQtyDtlViewMain(null);
            InitializeComponent();
        }
    }
}
