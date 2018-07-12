namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Description for PopupOperateCompShareLstView.
    /// </summary>
    public partial class PopupOperateCompShareLstView : Base.View.BaseCore {
        /// <summary>
        /// Initializes a new instance of the PopupOperateCompShareLstView class.
        /// </summary>
        public PopupOperateCompShareLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateCompShareLst(null);
            InitializeComponent();
        }

        public PopupOperateCompShareLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateCompShareLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateCompShareLst(null);
        }
    }
}