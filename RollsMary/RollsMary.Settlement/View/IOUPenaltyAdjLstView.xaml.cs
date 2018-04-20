using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for IOUPenaltyAdjLstView.xaml
    /// </summary>
    public partial class IOUPenaltyAdjLstView : BaseCore {
        public IOUPenaltyAdjLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltyAdjLst(null);
            InitializeComponent();
        }

        public IOUPenaltyAdjLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltyAdjLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOUPenaltyAdjLst(null);
        }
    }
}
