using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for StockMovementDtlView.xaml
    /// </summary>
    public partial class StockMovementItemDtlView : BaseCore {
        public StockMovementItemDtlView() {
            this.DataContext = ViewModelLocator.StockMovementItemDtlViewMain(null);
            InitializeComponent();
        }
        public StockMovementItemDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.StockMovementItemDtlViewMain(null);
            InitializeComponent();
        }
    }
}
