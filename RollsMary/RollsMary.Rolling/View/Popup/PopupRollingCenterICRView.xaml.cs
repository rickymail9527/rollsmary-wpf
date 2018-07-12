using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCenterICRView : BaseCore {
        public PopupRollingCenterICRView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterICRView(null);
            InitializeComponent();
        }

        public PopupRollingCenterICRView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterICRView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCenterICRView(null);
        }
    }
}

