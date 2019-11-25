using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockSalesDtlView.xaml
    /// </summary>
    public partial class StockSalesDtlView : BaseCore {
        public StockSalesDtlView() {
            this.DataContext = ViewModelLocator.StockSalesDtlViewMain(null);
            InitializeComponent();
        }
        public StockSalesDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockSalesDtlViewMain(null);
            InitializeComponent();
        }
    }
}
