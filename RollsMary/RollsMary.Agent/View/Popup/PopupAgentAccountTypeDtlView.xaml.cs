using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupAgentAccountTypeDtlView.xaml
    /// </summary>
    public partial class PopupAgentAccountTypeDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupAgentAccountTypeDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeDtl(null);
            InitializeComponent();
        }

        public PopupAgentAccountTypeDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupAgentAccountTypeDtl(null);
        }
    }


}
