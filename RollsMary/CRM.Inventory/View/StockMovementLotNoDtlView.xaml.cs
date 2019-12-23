using CRM.Inventory.ViewModel;
using RollsMary.Base.View;

namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockMovementLotNoDtlView.xaml
    /// </summary>
    public partial class StockMovementLotNoDtlView : BaseCore {
        public StockMovementLotNoDtlView() {
            this.DataContext = ViewModelLocator.StockMovementLotNoDtlViewMain(null);
            InitializeComponent();
        }
        public StockMovementLotNoDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockMovementLotNoDtlViewMain(null);
            InitializeComponent();
        }
    }
}
