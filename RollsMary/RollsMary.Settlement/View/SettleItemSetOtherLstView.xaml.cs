using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleItemSetOtherLstView.xaml
    /// </summary>
    public partial class SettleItemSetOtherLstView : BaseCore {
        public SettleItemSetOtherLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetOtherLst(null);
            InitializeComponent();
        }

        public SettleItemSetOtherLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetOtherLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleItemSetOtherLst(null);
        }
    }
}
