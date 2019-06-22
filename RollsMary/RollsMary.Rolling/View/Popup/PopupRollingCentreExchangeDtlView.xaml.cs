
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCentreExchangeDtlView : BaseCore {
        public PopupRollingCentreExchangeDtlView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreExchangeDtlView(null);
            InitializeComponent();
        }

        public PopupRollingCentreExchangeDtlView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreExchangeDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCentreExchangeDtlView(null);
        }
    }
}

