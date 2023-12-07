using RollsMary.Base.View;
namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleTranLst_DICJView.xaml
    /// </summary>
    public partial class SettleTranComplexLst_DICJView : BaseCore {

        public SettleTranComplexLst_DICJView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranComplexLst_DICJ(null);
            InitializeComponent();
        }

        public SettleTranComplexLst_DICJView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranComplexLst_DICJ(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleTranComplexLst_DICJ(null);
        }
    }
}
