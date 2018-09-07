namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// 
    /// </summary>
    public partial class PopupOperateTranFollowMovementView : Base.View.BaseCore {
        public PopupOperateTranFollowMovementView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateTranFollowMovement(null);
            InitializeComponent();
        }

        public PopupOperateTranFollowMovementView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateTranFollowMovement(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateTranFollowMovement(null);
        }
    }
}