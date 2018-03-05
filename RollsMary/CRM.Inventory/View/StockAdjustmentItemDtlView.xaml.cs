using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockAdjustmentDtlView.xaml
    /// </summary>
    public partial class StockAdjustmentItemDtlView : BaseCore {
        public StockAdjustmentItemDtlView() {
            this.DataContext = ViewModelLocator.StockAdjustmentItemDtlViewMain(null);
            InitializeComponent();
        }
        public StockAdjustmentItemDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockAdjustmentItemDtlViewMain(null);
            InitializeComponent();
        }
    }
}
