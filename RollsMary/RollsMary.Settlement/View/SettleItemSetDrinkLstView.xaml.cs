using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleItemSetDrinkLstView.xaml
    /// </summary>
    public partial class SettleItemSetDrinkLstView : BaseCore {
        public SettleItemSetDrinkLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetDrinkLst(null);
            InitializeComponent();
        }

        public SettleItemSetDrinkLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetDrinkLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleItemSetDrinkLst(null);
        }
    }
}
