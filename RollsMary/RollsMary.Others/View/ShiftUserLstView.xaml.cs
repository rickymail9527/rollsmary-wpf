using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for ShiftUserLstView.xaml
    /// </summary>
    public partial class ShiftUserLstView : BaseCore {
        public ShiftUserLstView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.ShiftUserLst(null);
            InitializeComponent();
        }

        public ShiftUserLstView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.ShiftUserLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ShiftUserLst(null);
        }
    }
}
