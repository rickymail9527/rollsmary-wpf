using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockMovementLstView.xaml
    /// </summary>
    public partial class StockMovementLstView : BaseCore {
        public StockMovementLstView() {
            this.DataContext = ViewModelLocator.StockMovementLstViewMain(null);
            InitializeComponent();
        }
        public StockMovementLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockMovementLstViewMain(null);
            InitializeComponent();
        }
    }
}
