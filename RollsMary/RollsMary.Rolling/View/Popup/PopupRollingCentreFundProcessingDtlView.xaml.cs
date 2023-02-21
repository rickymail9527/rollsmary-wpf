
using RollsMary.Base.View;

namespace RollsMary.Rolling.View.Popup {
    /// <summary>
    /// Interaction logic for RollingCapitalLst.xaml
    /// </summary>
    public partial class PopupRollingCentreFundProcessingDtlView : BaseCore {
        public PopupRollingCentreFundProcessingDtlView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreFundProcessingDtlView(null);
            InitializeComponent();
        }

        public PopupRollingCentreFundProcessingDtlView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PopupRollingCentreFundProcessingDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRollingCentreFundProcessingDtlView(null);
        }
    }
}

