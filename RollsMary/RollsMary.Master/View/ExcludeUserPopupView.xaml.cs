using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for ExcludeUserPopup.
    /// </summary>
    public partial class ExcludeUserPopupView : BaseCore {

        public ExcludeUserPopupView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.ExcludeUserPopup(null);
            InitializeComponent();
        }

        public ExcludeUserPopupView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.ExcludeUserPopup(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExcludeUserPopup(null);
        }
    }
}