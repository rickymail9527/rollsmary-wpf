using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for WarehouseLstView.xaml
    /// </summary>
    public partial class WarehouseLstView : BaseCore {
        public WarehouseLstView() {
            this.DataContext = ViewModelLocator.WarehouseLstViewMain(null);
            InitializeComponent();
        }
        public WarehouseLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.WarehouseLstViewMain(null);
            InitializeComponent();
        }
    }
}
