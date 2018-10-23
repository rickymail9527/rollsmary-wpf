using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for VendorLstView.xaml
    /// </summary>
    public partial class VendorLstView : BaseCore {
        public VendorLstView() {
            this.DataContext = ViewModelLocator.VendorLstViewMain(null);
            InitializeComponent();
        }
        public VendorLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.VendorLstViewMain(null);
            InitializeComponent();
        }
    }
}
