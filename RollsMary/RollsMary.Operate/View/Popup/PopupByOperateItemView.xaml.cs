namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Description for PopupByOperateItemxaml.
    /// </summary>
    public partial class PopupByOperateItemView : Base.View.BaseCore {
        /// <summary>
        /// Initializes a new instance of the PopupByOperateItemxaml class.
        /// </summary>
        public PopupByOperateItemView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupByOperateItem(null);
            InitializeComponent();
        }

        public PopupByOperateItemView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupByOperateItem(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupByOperateItem(null);
        }
    }
}