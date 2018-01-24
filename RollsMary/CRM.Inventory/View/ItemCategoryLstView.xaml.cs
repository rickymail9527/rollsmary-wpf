using CRM.Inventory.ViewModel;
using RollsMary.Base.View;


namespace CRM.Inventory.View {
    /// <summary>
    /// Interaction logic for ItemCategoryLstView.xaml
    /// </summary>
    public partial class ItemCategoryLstView : BaseCore {
        public ItemCategoryLstView() {
            this.DataContext = ViewModelLocator.ItemCategoryLstViewMain(null);
            InitializeComponent();
        }
        public ItemCategoryLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.ItemCategoryLstViewMain(null);
            InitializeComponent();
        }
    }
}
