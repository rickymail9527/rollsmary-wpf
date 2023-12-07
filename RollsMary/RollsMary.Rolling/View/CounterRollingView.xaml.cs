using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Description for CompanyLst.
    /// </summary>
    public partial class CounterRollingView : BaseCore {

        public CounterRollingView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterRolling(null);
            InitializeComponent();
        }

        public CounterRollingView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterRolling(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}