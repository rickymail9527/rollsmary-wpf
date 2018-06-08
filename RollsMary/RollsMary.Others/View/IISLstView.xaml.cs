using RollsMary.Base.View;
namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for GetIISLstView.xaml
    /// </summary>
    public partial class GetIISLstView : BaseCore {
        public GetIISLstView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.GetIISLst(null);
            InitializeComponent();
        }

        public GetIISLstView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.GetIISLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.GetIISLst(null);
        }
    }
}
