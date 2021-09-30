using RollsMary.Base.View;
using RollsMary.Core.ViewModel;

namespace RollsMary.Core.View {

    /// <summary>
    /// Description for ShiftCutView.
    /// </summary>
    public partial class ShiftCutView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the ShiftCutView class.
        /// </summary>
        public ShiftCutView() {
            InitializeComponent();
            this.DataContext = ViewModelLocator.ShiftCut(null);
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ShiftCut(null);
        }
    }
}