using System;
using RollsMary.Base.View;
using CRM.Booking.ViewModel;

namespace CRM.Booking.View.UserControls {
    /// <summary>
    /// Interaction logic for UcCashTransferView.xaml
    /// </summary>
    public partial class UcCashTransferView : BaseCore {
        public UcCashTransferView() {
            this.DataContext = ViewModelLocator.UcCashTransferViewMain(null);
            InitializeComponent();
        }

        public UcCashTransferView(string pKey = null) {
            this.DataContext = ViewModelLocator.UcCashTransferViewMain(pKey);
            InitializeComponent();
        }
    }
}
