using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for ItemSerialDtlView.xaml
    /// </summary>
    public partial class ItemSerialDtlView : BaseCore {
        public ItemSerialDtlView() {
            this.DataContext = ViewModelLocator.ItemSerialDtlViewMain(null);
            InitializeComponent();
        }
        public ItemSerialDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ItemSerialDtlViewMain(null);
            InitializeComponent();
        }
    }
}
