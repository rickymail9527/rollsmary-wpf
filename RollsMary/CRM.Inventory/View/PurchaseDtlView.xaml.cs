using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for PurchaseDtlView.xaml
    /// </summary>
    public partial class PurchaseDtlView : BaseCore {
        public PurchaseDtlView() {
            this.DataContext = ViewModelLocator.PurchaseDtlViewMain(null);
            InitializeComponent();
        }
        public PurchaseDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PurchaseDtlViewMain(null);
            InitializeComponent();
        }
    }
}
