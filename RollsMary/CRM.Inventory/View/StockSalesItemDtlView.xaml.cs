using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockSalesDtlView.xaml
    /// </summary>
    public partial class StockSalesItemDtlView : BaseCore {
        public StockSalesItemDtlView() {
            this.DataContext = ViewModelLocator.StockSalesItemDtlViewMain(null);
            InitializeComponent();
        }
        public StockSalesItemDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockSalesItemDtlViewMain(null);
            InitializeComponent();
        }
    }
}
