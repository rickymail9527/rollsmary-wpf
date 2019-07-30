using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for VendorLstView.xaml
    /// </summary>
    public partial class ItemLstView : BaseCore {
        public ItemLstView() {
            this.DataContext = ViewModelLocator.ItemLstViewMain(null);
            InitializeComponent();
        }
        public ItemLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.ItemLstViewMain(null);
            InitializeComponent();
        }
    }
}
