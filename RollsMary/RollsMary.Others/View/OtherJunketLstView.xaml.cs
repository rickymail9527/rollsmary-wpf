using RollsMary.Base.View;
namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for OtherJunkerLstView.xaml
    /// </summary>
    public partial class OtherJunketLstView : BaseCore {
        public OtherJunketLstView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.OtherJunketLst(null);
            InitializeComponent();
        }

        public OtherJunketLstView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.OtherJunketLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OtherJunketLst(null);
        }
    }
}
