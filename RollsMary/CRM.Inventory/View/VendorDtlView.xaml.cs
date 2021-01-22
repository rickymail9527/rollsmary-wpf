using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for VendorLstView.xaml
    /// </summary>
    public partial class VendorDtlView : BaseCore {
        public VendorDtlView() {
            this.DataContext = ViewModelLocator.VendorDtlViewMain(null);
            InitializeComponent();
        }
        public VendorDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.VendorDtlViewMain(null);
            InitializeComponent();
        }
    }
}
