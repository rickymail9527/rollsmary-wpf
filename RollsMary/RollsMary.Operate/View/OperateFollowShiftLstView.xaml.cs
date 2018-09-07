using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateFollowShiftLstView.xaml
    /// </summary>
    public partial class OperateFollowShiftLstView : BaseCore {
        public OperateFollowShiftLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateFollowShiftLst(null);
            InitializeComponent();
        }

        public OperateFollowShiftLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateFollowShiftLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateFollowShiftLst(null);
        }
    }
}
