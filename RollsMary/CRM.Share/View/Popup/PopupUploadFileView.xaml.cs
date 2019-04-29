using CRM.Share.ViewModel;
using RollsMary.Base.View;

namespace CRM.Share.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupUploadFileView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupUploadFileView() {
            this.DataContext = ViewModelLocator.PopupUploadFile(null);
            InitializeComponent();
        }

        public PopupUploadFileView(string pKey = null) {
            this.DataContext = ViewModelLocator.PopupUploadFile(pKey);
            InitializeComponent();
        }
    }
}