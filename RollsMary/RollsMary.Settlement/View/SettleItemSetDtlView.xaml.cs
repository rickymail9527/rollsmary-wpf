using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleItemSetDtlView.xaml
    /// </summary>
    public partial class SettleItemSetDtlView : BaseCore {
        public SettleItemSetDtlView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetDtl(null);
            InitializeComponent();
        }

        public SettleItemSetDtlView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleItemSetDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleItemSetDtl(null);
        }
    }
}
