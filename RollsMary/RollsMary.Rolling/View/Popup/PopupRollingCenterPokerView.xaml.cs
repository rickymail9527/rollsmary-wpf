
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCenterPokerView : BaseCore {
        public PopupRollingCenterPokerView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterPokerView(null);
            InitializeComponent();
        }

        public PopupRollingCenterPokerView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCenterPokerView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCenterPokerView(null);
        }
    }
}

