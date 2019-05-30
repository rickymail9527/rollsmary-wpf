using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleItemSetOtherDtlView.xaml
    /// </summary>
    public partial class SettleItemSetOtherDtlView : BaseCore {
        public SettleItemSetOtherDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetOtherDtl(null);
            InitializeComponent();
        }

        public SettleItemSetOtherDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetOtherDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleItemSetOtherDtl(null);
        }
    }
}
