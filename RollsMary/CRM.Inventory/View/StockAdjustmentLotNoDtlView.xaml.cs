using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockAdjustmentLotNoDtlView.xaml
    /// </summary>
    public partial class StockAdjustmentLotNoDtlView : BaseCore {
        public StockAdjustmentLotNoDtlView() {
            this.DataContext = ViewModelLocator.StockAdjustmentLotNoDtlViewMain(null);
            InitializeComponent();
        }
        public StockAdjustmentLotNoDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockAdjustmentLotNoDtlViewMain(null);
            InitializeComponent();
        }
    }
}
