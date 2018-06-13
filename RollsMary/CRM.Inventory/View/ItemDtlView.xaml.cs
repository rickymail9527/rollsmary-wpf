using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for ItemLstView.xaml
    /// </summary>
    public partial class ItemDtlView : BaseCore {
        public ItemDtlView() {
            this.DataContext = ViewModelLocator.ItemDtlViewMain(null);
            InitializeComponent();
        }
        public ItemDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ItemDtlViewMain(null);
            InitializeComponent();
        }
    }
}
