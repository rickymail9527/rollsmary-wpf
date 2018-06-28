using RollsMary.Base.View;
using RollsMary.Settlement.ViewModel;

namespace RollsMary.Settlement.View.Popup {
    /// <summary>
    /// Interaction logic for PopupPayCommOpenTranRequestView.xaml
    /// </summary>
    public partial class PopupPayCommOpenTranRequestView : BaseCore {
        public PopupPayCommOpenTranRequestView() {
            this.DataContext = ViewModelLocator.PopupPayCommOpenTranRequest(null);
            InitializeComponent();
        }

        public PopupPayCommOpenTranRequestView(string pKey = null) {
            this.DataContext = ViewModelLocator.PopupPayCommOpenTranRequest(pKey);
            InitializeComponent();
        }
    }
}
