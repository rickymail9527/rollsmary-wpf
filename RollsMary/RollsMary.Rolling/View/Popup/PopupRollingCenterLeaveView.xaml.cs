
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCenterLeaveView : BaseCore {
        public PopupRollingCenterLeaveView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterLeaveView(null);
            InitializeComponent();
        }

        public PopupRollingCenterLeaveView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterLeaveView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCenterLeaveView(null);
        }
    }
}

