using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockInventoryDetailLstView.xaml
    /// </summary>
    public partial class StockInventoryDetailLstView : BaseCore {
        public StockInventoryDetailLstView() {
            this.DataContext = ViewModelLocator.StockInventoryDetailLstViewMain(null);
            InitializeComponent();
        }

        public StockInventoryDetailLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockInventoryDetailLstViewMain(null);
            InitializeComponent();
        }

        private void ListViewEx_Selected(object sender, System.Windows.RoutedEventArgs e) {

        }
    }
}
