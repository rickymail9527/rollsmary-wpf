using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockAdjustmentLstView.xaml
    /// </summary>
    public partial class StockAdjustmentDtlView : BaseCore {
        public StockAdjustmentDtlView() {
            this.DataContext = ViewModelLocator.StockAdjustmentDtlViewMain(null);
            InitializeComponent();
        }
        public StockAdjustmentDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockAdjustmentDtlViewMain(null);
            InitializeComponent();
        }
    }
}
