using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockAdjustmentLstView.xaml
    /// </summary>
    public partial class StockAdjustmentLstView : BaseCore {
        public StockAdjustmentLstView() {
            this.DataContext = ViewModelLocator.StockAdjustmentLstViewMain(null);
            InitializeComponent();
        }
        public StockAdjustmentLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockAdjustmentLstViewMain(null);
            InitializeComponent();
        }
    }
}
