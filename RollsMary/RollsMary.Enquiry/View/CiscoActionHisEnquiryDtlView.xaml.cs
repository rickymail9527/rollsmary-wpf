using RollsMary.Base.View;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;

namespace RollsMary.Enquiry.View {
    /// <summary>
    /// Interaction logic for CiscoActionHisEnquiryDtlView.xaml
    /// </summary>
    public partial class CiscoActionHisEnquiryDtlView : BaseCore {
        public CiscoActionHisEnquiryDtlView() {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.CiscoActionHisEnquiryDtl(null);
            InitializeComponent();
        }

        public CiscoActionHisEnquiryDtlView(string pKey = null) {
            this.DataContext = Enquiry.ViewModel.ViewModelLocator.CiscoActionHisEnquiryDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CiscoActionHisEnquiryDtl(null);
        }
    }
}
