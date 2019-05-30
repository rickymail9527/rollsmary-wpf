
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCentreExchangeView : BaseCore {
        public PopupRollingCentreExchangeView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreExchangeView(null);
            InitializeComponent();
        }

        public PopupRollingCentreExchangeView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreExchangeView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCentreExchangeView(null);
        }
    }
}

