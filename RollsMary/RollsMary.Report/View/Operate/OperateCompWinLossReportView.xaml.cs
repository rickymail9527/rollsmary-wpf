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
using Microsoft.Practices.ServiceLocation;
using RollsMary.Report.ViewModel;

namespace RollsMary.Report.View.Operate {
    /// <summary>
    /// Interaction logic for OperateCompWinLossReportView.xaml
    /// </summary>
    public partial class OperateCompWinLossReportView : UserControl {
        public OperateCompWinLossReportView() {
            try {
                InitializeComponent();
                this.DataContext = ServiceLocator.Current.GetInstance<OperateCompWinLossReportViewModel>();
            }
            catch (Exception ex) {
                MessageBox.Show(ex.Message, "OperateCompWinLossReportView");
            }
        }
    }
}
