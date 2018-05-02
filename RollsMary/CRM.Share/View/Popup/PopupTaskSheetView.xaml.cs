using CRM.Share.ViewModel;
using RollsMary.Base.View;

namespace CRM.Share.View.Popup {

    /// <summary>
    /// Interaction logic for PopupTaskSheetView.xaml
    /// </summary>
    public partial class PopupTaskSheetView : BaseCore {

        public PopupTaskSheetView() {
            this.DataContext = ViewModelLocator.PopupTaskSheetViewMain(null);
            InitializeComponent();
        }

        public PopupTaskSheetView(string pKey = null) {
            this.DataContext = ViewModelLocator.PopupTaskSheetViewMain(pKey);
            InitializeComponent();
        }
    }
}