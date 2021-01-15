using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for PurchaseLstView.xaml
    /// </summary>
    public partial class PurchaseItemSerialLstView : BaseCore {
        public PurchaseItemSerialLstView() {
            this.DataContext = ViewModelLocator.PurchaseItemSerialLstViewMain(null);
            InitializeComponent();
        }
        public PurchaseItemSerialLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.PurchaseItemSerialLstViewMain(null);
            InitializeComponent();
        }        
    }
}
