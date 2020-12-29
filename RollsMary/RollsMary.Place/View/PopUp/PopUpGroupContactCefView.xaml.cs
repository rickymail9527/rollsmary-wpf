using RollsMary.Base.View;

namespace RollsMary.Place.View.PopUp {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class PopUpGroupContactCefView : BaseCore {

        public PopUpGroupContactCefView() {
            this.DataContext = ViewModel.ViewModelLocator.PopUpGroupContact(null);
            InitializeComponent();
        }

        public PopUpGroupContactCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopUpGroupContact(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopUpGroupContact(null);
        }
    }
}