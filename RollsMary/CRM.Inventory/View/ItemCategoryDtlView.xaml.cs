using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for ItemCategoryLstView.xaml
    /// </summary>
    public partial class ItemCategoryDtlView : BaseCore {
        public ItemCategoryDtlView() {
            this.DataContext = ViewModelLocator.ItemCategoryDtlViewMain(null);
            InitializeComponent();
        }
        public ItemCategoryDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.ItemCategoryDtlViewMain(null);
            InitializeComponent();
        }
    }
}
