using RollsMary.Base.View;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class CefSharpTestView : BaseCore {

        public CefSharpTestView() {
            this.DataContext = ViewModel.ViewModelLocator.CefSharp(null);
            InitializeComponent();
        }

        public CefSharpTestView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.CefSharp(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CefSharp(null);
        }
    }
}