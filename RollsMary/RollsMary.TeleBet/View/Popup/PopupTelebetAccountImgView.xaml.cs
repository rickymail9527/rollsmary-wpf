using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {
    /// <summary>
    /// Interaction logic for PopupTelebetAccountImgView.xaml
    /// </summary>
    public partial class PopupTelebetAccountImgView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirm class.
        /// </summary>
        public PopupTelebetAccountImgView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetAccountImg(null);
            InitializeComponent();
        }

        public PopupTelebetAccountImgView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetAccountImg(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetAccountImg(null);
        }

    }
}