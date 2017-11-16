using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for AgentCategoryDtlView.xaml
    /// </summary>
    public partial class SettleItemDrinkSetDtlView : BaseCore {
        public SettleItemDrinkSetDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemDrinkSetDtl(null);
            InitializeComponent();
        }

        public SettleItemDrinkSetDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemDrinkSetDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleItemDrinkSetDtl(null);
        }
    }
}
