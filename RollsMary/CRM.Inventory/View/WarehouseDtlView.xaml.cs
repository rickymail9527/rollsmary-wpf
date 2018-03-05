using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for WarehouseLstView.xaml
    /// </summary>
    public partial class WarehouseDtlView : BaseCore {
        public WarehouseDtlView() {
            this.DataContext = ViewModelLocator.WarehouseDtlViewMain(null);
            InitializeComponent();
        }
        public WarehouseDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.WarehouseDtlViewMain(null);
            InitializeComponent();
        }
    }
}
