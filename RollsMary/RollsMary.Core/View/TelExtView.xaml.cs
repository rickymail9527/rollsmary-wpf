using RollsMary.Base.View;
using RollsMary.Core.ViewModel;

namespace RollsMary.Core.View {

    /// <summary>
    /// Description for TelExtView.
    /// </summary>
    public partial class TelExtView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the TelExtView class.
        /// </summary>
        public TelExtView() {
            InitializeComponent();
            DataContext = ViewModelLocator.TelExt;
        }
    }
}