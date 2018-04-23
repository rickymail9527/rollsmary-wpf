using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockSalesLotNoDtlView.xaml
    /// </summary>
    public partial class StockSalesLotNoDtlView : BaseCore {
        public StockSalesLotNoDtlView() {
            this.DataContext = ViewModelLocator.StockSalesLotNoDtlViewMain(null);
            InitializeComponent();
        }
        public StockSalesLotNoDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockSalesLotNoDtlViewMain(null);
            InitializeComponent();
        }
    }
}
