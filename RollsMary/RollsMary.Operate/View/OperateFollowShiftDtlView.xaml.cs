using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    public partial class OperateFollowShiftDtlView : BaseCore {
        public OperateFollowShiftDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateFollowShiftDtl(null);
            InitializeComponent();
        }

        public OperateFollowShiftDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateFollowShiftDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateFollowShiftDtl(null);
        }
    }
}
