using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateMasterFollowShiftLstView.xaml
    /// </summary>
    public partial class OperateMasterFollowShiftLstView : BaseCore {
        public OperateMasterFollowShiftLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateMasterFollowShiftLst(null);
            InitializeComponent();
        }

        public OperateMasterFollowShiftLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateMasterFollowShiftLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateMasterFollowShiftLst(null);
        }
    }
}

