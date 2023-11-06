using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Description for CompanyLst.
    /// </summary>
    public partial class CounterRollingView_DICJ : BaseCore {

        public CounterRollingView_DICJ() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterRolling_DICJ(null);
            InitializeComponent();
        }

        public CounterRollingView_DICJ(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterRolling_DICJ(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}