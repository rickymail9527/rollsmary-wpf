using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleItemSetLstV2View.xaml
    /// </summary>
    public partial class SettleItemSetLstV2View : BaseCore {
        public SettleItemSetLstV2View() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetLstV2(null);
            InitializeComponent();
        }

        public SettleItemSetLstV2View(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.SettleItemSetLstV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleItemSetLstV2(null);
        }

    }
}
