using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockInventoryLstView.xaml
    /// </summary>
    public partial class StockInventoryLstView : BaseCore {
        public StockInventoryLstView() {
            this.DataContext = ViewModelLocator.StockInventoryLstViewMain(null);
            InitializeComponent();
        }
        public StockInventoryLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockInventoryLstViewMain(null);
            InitializeComponent();
        }

        private void ListViewEx_Selected(object sender, System.Windows.RoutedEventArgs e) {

        }
    }
}
