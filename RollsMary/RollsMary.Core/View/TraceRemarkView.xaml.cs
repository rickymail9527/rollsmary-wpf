using RollsMary.Base.View;
using RollsMary.Core.ViewModel;

namespace RollsMary.Core.View {

    /// <summary>
    /// Description for TraceRemarkView.
    /// </summary>
    public partial class TraceRemarkView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the TraceRemarkView class.
        /// </summary>
        public TraceRemarkView() {
            InitializeComponent();
            this.DataContext = ViewModelLocator.TraceRemark;
            tbTraceID.Text = RollsMary.Share.Global.Variable.TraceID;
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TraceRemark;
        }
    }
}

