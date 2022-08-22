using RollsMary.Base.View;


namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Interaction logic for IOU_IOEnquiry.xaml
    /// </summary>
    public partial class IOU_IOEnquiryView : BaseCore {
        public IOU_IOEnquiryView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.IOU_IOEnquiry(null);
            InitializeComponent();
        }

        public IOU_IOEnquiryView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.IOU_IOEnquiry(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOU_IOEnquiry(null);
        }
    }
}
