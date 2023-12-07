using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Interaction logic for CCAgentIOUArView.xaml
    /// </summary>
    public partial class CCAgentIOUArView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the CCAgentIOUOsView class.
        /// </summary>
        public CCAgentIOUArView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentIOUAr(null);
            InitializeComponent();
        }

        public CCAgentIOUArView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentIOUAr(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentIOUAr(null);
        }
    }
}
