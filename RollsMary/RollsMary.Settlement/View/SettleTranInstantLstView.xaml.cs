using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleTranInstantLstView.xaml
    /// </summary>
    public partial class SettleTranInstantLstView : BaseCore {
        public SettleTranInstantLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranInstantLst(null);
            InitializeComponent();
        }

        public SettleTranInstantLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranInstantLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleTranInstantLst(null);
        }
    }
}
