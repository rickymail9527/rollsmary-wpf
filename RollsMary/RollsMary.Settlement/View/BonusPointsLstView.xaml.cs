using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for BonusPointsLstView.xaml
    /// </summary>
    public partial class BonusPointsLstView : BaseCore {
        public BonusPointsLstView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsLst(null);
            InitializeComponent();
        }

        public BonusPointsLstView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.BonusPointsLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BonusPointsLst(null);
        }
    }
}
