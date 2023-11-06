using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for PurchaseLstView.xaml
    /// </summary>
    public partial class PurchaseItemDtlView : BaseCore {
        public PurchaseItemDtlView() {
            this.DataContext = ViewModelLocator.PurchaseItemDtlViewMain(null);
            InitializeComponent();
        }
        public PurchaseItemDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PurchaseItemDtlViewMain(null);
            InitializeComponent();
        }

        private void ImageAwesome_MouseUp(object sender, System.Windows.Input.MouseButtonEventArgs e) {

        }
    }
}
