using RollsMary.Agent.ViewModel;
using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupIOURejectSMSPreviewView.xaml
    /// </summary>
    public partial class PopupIOURejectSMSPreviewView : BaseCore {
        public PopupIOURejectSMSPreviewView() {
            this.DataContext = ViewModelLocator.PopupIOURejectSMSPreviewView(null);
            InitializeComponent();
        }

        public PopupIOURejectSMSPreviewView(string pKey = null) {
            this.DataContext = ViewModelLocator.PopupIOURejectSMSPreviewView(pKey);
            InitializeComponent();
        }
    }
}
