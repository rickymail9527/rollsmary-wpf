using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockMovementDtlView.xaml
    /// </summary>
    public partial class StockMovementDtlView : BaseCore {
        public StockMovementDtlView() {
            this.DataContext = ViewModelLocator.StockMovementDtlViewMain(null);
            InitializeComponent();
        }
        public StockMovementDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockMovementDtlViewMain(null);
            InitializeComponent();
        }
    }
}
