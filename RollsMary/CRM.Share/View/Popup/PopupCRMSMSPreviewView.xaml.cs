using CRM.Share.ViewModel;
using RollsMary.Base.View;

namespace CRM.Share.View.Popup {

    /// <summary>
    /// Interaction logic for PopupSMSPreviewView.xaml
    /// </summary>
    public partial class PopupCRMSMSPreviewView : BaseCore {

        public PopupCRMSMSPreviewView() {
            this.DataContext = ViewModelLocator.PopupCRMSMSPreviewViewMain(null);
            InitializeComponent();
        }

        public PopupCRMSMSPreviewView(string pKey = null) {
            this.DataContext = ViewModelLocator.PopupCRMSMSPreviewViewMain(pKey);
            InitializeComponent();
        }
    }
}