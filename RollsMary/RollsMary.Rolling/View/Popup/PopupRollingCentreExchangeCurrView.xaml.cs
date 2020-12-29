
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCentreExchangeCurrView : BaseCore {
        public PopupRollingCentreExchangeCurrView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreExchangeCurr(null);
            InitializeComponent();
        }

        public PopupRollingCentreExchangeCurrView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreExchangeCurr(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCentreExchangeCurr(null);
        }
    }
}

