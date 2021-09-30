using RollsMary.Base.View;
namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class PitSupportCefView : BaseCore {
        public PitSupportCefView() {
            this.DataContext = ViewModel.ViewModelLocator.CefPitSupport(null);
            InitializeComponent();
        }

        public PitSupportCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.CefPitSupport(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
