
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCenterRtnRollingView : BaseCore {
        public PopupRollingCenterRtnRollingView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterRtnRollingView(null);
            InitializeComponent();
        }

        public PopupRollingCenterRtnRollingView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterRtnRollingView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCenterRtnRollingView(null);
        }
    }
}

