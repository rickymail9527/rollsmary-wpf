using RollsMary.Base.View;
namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class CefPitRegisterView : BaseCore {
        public CefPitRegisterView() {
            this.DataContext = ViewModel.ViewModelLocator.CefPitRegister(null);
            InitializeComponent();
        }

        public CefPitRegisterView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.CefPitRegister(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
