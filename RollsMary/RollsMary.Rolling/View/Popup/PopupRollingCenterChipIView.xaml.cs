
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCenterChipIView : BaseCore {
        public PopupRollingCenterChipIView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterChipIView(null);
            InitializeComponent();
        }

        public PopupRollingCenterChipIView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterChipIView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCenterChipIView(null);
        }
    }
}

