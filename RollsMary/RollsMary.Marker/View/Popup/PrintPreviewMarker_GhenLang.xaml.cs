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
    /// Interaction logic for PrintPreviewMarker_GhenLang.xaml
    /// </summary>
    public partial class PrintPreviewMarker_GhenLang : BaseCore {
        public PrintPreviewMarker_GhenLang() {
            this.DataContext = Marker.ViewModel.ViewModelLocator.PrintPreviewMarker_GhenLang(null);
            InitializeComponent();
        }

        public PrintPreviewMarker_GhenLang(string pKey = null) {
            this.DataContext = Marker.ViewModel.ViewModelLocator.PrintPreviewMarker_GhenLang(pKey);
            InitializeComponent();
        }
    }
}
