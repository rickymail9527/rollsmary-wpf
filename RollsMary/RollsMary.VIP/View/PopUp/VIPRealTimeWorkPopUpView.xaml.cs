
using RollsMary.Base.View;

namespace RollsMary.VIP.View.PopUp {
    /// <summary>
    /// Interaction logic for VIPServicePopUpView.xaml
    /// </summary>
    public partial class VIPRealTimeWorkPopUpView : BaseCore {
        public VIPRealTimeWorkPopUpView() {
            this.DataContext = ViewModel.ViewModelLocator.VIPRealTimeWorkPopUpView(null);
            InitializeComponent();
        }
        public VIPRealTimeWorkPopUpView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.VIPRealTimeWorkPopUpView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.VIPRealTimeWorkPopUpView(null);
        }
    }
}
