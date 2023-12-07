using RollsMary.Base.View;
namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleTranLstView.xaml
    /// </summary>
    public partial class SettleTranLstView : BaseCore {

        public SettleTranLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranLst(null);
            InitializeComponent();
        }

        public SettleTranLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleTranLst(null);
        }
    }
}
