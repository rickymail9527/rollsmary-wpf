using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Base.View;
using RollsMary.Marker.ViewModel.Popup;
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
using System.Windows.Shapes;

namespace RollsMary.Marker.View.Popup {
    /// <summary>
    /// Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel
    /// Interaction logic for PrintPreviewPenaltyRtnReceipt.xaml
    /// </summary>
    public partial class PrintPreviewPenaltyRtnReceipt : BaseCore {
        public PrintPreviewPenaltyRtnReceipt() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.PrintPreviewPenaltyRtnReceipt(null);
            InitializeComponent();
        }

        public PrintPreviewPenaltyRtnReceipt(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.PrintPreviewPenaltyRtnReceipt(pKey);
            InitializeComponent();
        }
    }
}
