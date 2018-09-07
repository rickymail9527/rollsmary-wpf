using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// 營運系統跟單員工操作介面
    /// </summary>
    public partial class OperateFollowView : BaseCore {
        public OperateFollowView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateFollow(null);
            InitializeComponent();
        }

        public OperateFollowView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateFollow(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateFollow(null);
        }
    }
}
