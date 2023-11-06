using RollsMary.Base.View;

namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Description for PopupOperateSettleView.
    /// </summary>
    public partial class PopupOperateSettleView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the PopupOperateSettleView class.
        /// </summary>
        public PopupOperateSettleView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateSettle(null);
            InitializeComponent();
        }

        public PopupOperateSettleView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateSettle(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateSettle(null);
        }
    }
}