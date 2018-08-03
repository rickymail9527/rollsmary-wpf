using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleInstantCardSetLstView.xaml
    /// </summary>
    public partial class SettleInstantCardSetLstView : BaseCore {
        public SettleInstantCardSetLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantCardSetLst(null);
            InitializeComponent();
        }

        public SettleInstantCardSetLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleInstantCardSetLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleInstantCardSetLst(null);
        }
    }
}
