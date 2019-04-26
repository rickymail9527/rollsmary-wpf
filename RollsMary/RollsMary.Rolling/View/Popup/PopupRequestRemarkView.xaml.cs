using RollsMary.Base.View;


namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for PopupRequestRemark
    /// </summary>
    public partial class PopupRequestRemarkView : BaseCore {
        public PopupRequestRemarkView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRequestRemark(null);
            InitializeComponent();
        }

        public PopupRequestRemarkView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRequestRemark(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRequestRemark(null);
        }
    }
}
