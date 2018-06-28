using RollsMary.Base.View;
using RollsMary.Place.ViewModel;

namespace RollsMary.Place.View.PopUp {
    /// <summary>
    /// Interaction logic for PopupRejectOpenTranRequestView.xaml
    /// </summary>
    public partial class PopupRejectOpenTranRequestView : BaseCore {
        public PopupRejectOpenTranRequestView() {
            this.DataContext = ViewModelLocator.PopupRejectOpenTranRequest(null);
            InitializeComponent();
        }

        public PopupRejectOpenTranRequestView(string pKey = null) {
            this.DataContext = ViewModelLocator.PopupRejectOpenTranRequest(pKey);
            InitializeComponent();
        }
    }
}
