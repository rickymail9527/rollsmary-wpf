
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopRollingCentreExchangeView : BaseCore {
        public PopRollingCentreExchangeView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopRollingCentreExchangeView(null);
            InitializeComponent();
        }

        public PopRollingCentreExchangeView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopRollingCentreExchangeView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopRollingCentreExchangeView(null);
        }
    }
}

