using RollsMary.Base.View;


namespace RollsMary.Marker.View {
    /// <summary>
    /// Interaction logic for IOUBonusLstView.xaml
    /// </summary>
    public partial class IOUBonusLstView : BaseCore {
        public IOUBonusLstView() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.IOUBonusLst(null);
            InitializeComponent();
        }

        public IOUBonusLstView(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.IOUBonusLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOUBonusLst(null);
        }
    }
}
