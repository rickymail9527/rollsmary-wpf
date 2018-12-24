using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockSalesLstView.xaml
    /// </summary>
    public partial class StockSalesLstView : BaseCore {
        public StockSalesLstView() {
            this.DataContext = ViewModelLocator.StockSalesLstViewMain(null);
            InitializeComponent();
        }
        public StockSalesLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockSalesLstViewMain(null);
            InitializeComponent();
        }
    }
}
