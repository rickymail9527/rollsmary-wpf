using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleOutlineItemSetLstView.xaml
    /// </summary>
    public partial class SettleOutlineItemSetLstView : BaseCore {
        public SettleOutlineItemSetLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleOutlineItemSetLst(null);
            InitializeComponent();
        }

        public SettleOutlineItemSetLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleOutlineItemSetLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleOutlineItemSetLst(null);
        }
    }
}
