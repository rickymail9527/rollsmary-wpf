using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for PurchaseItemSerialDtlView.xaml
    /// </summary>
    public partial class PurchaseItemSerialDtlView : BaseCore {
        public PurchaseItemSerialDtlView() {
            this.DataContext = ViewModelLocator.PurchaseItemSerialDtlViewMain(null);
            InitializeComponent();
        }
        public PurchaseItemSerialDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PurchaseItemSerialDtlViewMain(null);
            InitializeComponent();
        }
    }
}
