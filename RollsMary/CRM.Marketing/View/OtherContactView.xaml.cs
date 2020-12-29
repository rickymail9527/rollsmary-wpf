using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for OtherContactView.xaml
    /// </summary>
    public partial class OtherContactView : BaseCore {
        public OtherContactView() {
            this.DataContext = ViewModel.ViewModelLocator.OtherContactMain(null);
            InitializeComponent();
        }

        public OtherContactView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.OtherContactMain(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OtherContactMain(null);
        }
    }
}
