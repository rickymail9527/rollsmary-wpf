using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class FoodCategorySettingCefView : BaseCore {

        public FoodCategorySettingCefView() {
            this.DataContext = ViewModel.ViewModelLocator.FoodCategorySettingCef(null);
            InitializeComponent();
        }

        public FoodCategorySettingCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.FoodCategorySettingCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}