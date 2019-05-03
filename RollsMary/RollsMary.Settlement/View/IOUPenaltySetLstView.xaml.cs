using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for IOUPenaltySetLstView.xaml
    /// </summary>
    public partial class IOUPenaltySetLstView : BaseCore {
        public IOUPenaltySetLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltySetLst(null);
            InitializeComponent();
        }

        public IOUPenaltySetLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltySetLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOUPenaltySetLst(null);
        }
    }
}
