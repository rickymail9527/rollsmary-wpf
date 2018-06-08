using RollsMary.Base.View;


namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateTableHisView.xaml
    /// </summary>
    public partial class PopupOperateTableHisView : BaseCore {
        public PopupOperateTableHisView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateTableHis(null);
            InitializeComponent();
        }

        public PopupOperateTableHisView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateTableHis(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateTableHis(null);
        }
    }
}
