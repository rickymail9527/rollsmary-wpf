
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCentreFundProcessingView : BaseCore {
        public PopupRollingCentreFundProcessingView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreFundProcessingView(null);
            InitializeComponent();
        }

        public PopupRollingCentreFundProcessingView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreFundProcessingView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCentreFundProcessingView(null);
        }
    }
}

