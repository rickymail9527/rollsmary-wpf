using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Base.View;
using RollsMary.BPlay.ViewModel.Popup;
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

namespace RollsMary.BPlay.View.Popup {
    /// <summary>
    /// Interaction logic for PrintPreviewConfirmSheet.xaml
    /// </summary>
    public partial class PrintPreviewConfirmSheet : BaseCore {
        public PrintPreviewConfirmSheet() {
            if (!SimpleIoc.Default.IsRegistered<PrintPreviewConfirmSheetViewModel>()) {
                SimpleIoc.Default.Register<PrintPreviewConfirmSheetViewModel>();
            }

            //Create ViewModel Instance and set it to DataContext
            string Key = Share.Global.Func.Get_IncrementTypeKey(typeof(PrintPreviewConfirmSheetViewModel));
            this.DataContext = ServiceLocator.Current.GetInstance<PrintPreviewConfirmSheetViewModel>(Key);
            ((PrintPreviewConfirmSheetViewModel)this.DataContext).TypeKey = Key;
            InitializeComponent();
        }
    }
}
