using RollsMary.Base.View;
namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleTranLstView.xaml
    /// </summary>
    public partial class SettleTranComplexLstView : BaseCore {

        public SettleTranComplexLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranComplexLst(null);
            InitializeComponent();
        }

        public SettleTranComplexLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranComplexLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleTranComplexLst(null);
        }
    }
}
