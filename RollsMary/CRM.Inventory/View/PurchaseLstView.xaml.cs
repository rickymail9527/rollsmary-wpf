using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for PurchaseLstView.xaml
    /// </summary>
    public partial class PurchaseLstView : BaseCore {
        public PurchaseLstView() {
            this.DataContext = ViewModelLocator.PurchaseLstViewMain(null);
            InitializeComponent();
        }
        public PurchaseLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.PurchaseLstViewMain(null);
            InitializeComponent();
        }
    }
}
