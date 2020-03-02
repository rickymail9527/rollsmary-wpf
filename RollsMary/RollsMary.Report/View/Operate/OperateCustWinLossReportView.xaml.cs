using System.Windows;
using GalaSoft.MvvmLight.Ioc;
using RollsMary.Report.Service;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Base.View;
using RollsMary.Report.ViewModel;

namespace RollsMary.Report.Operate.View {
    /// <summary>
    /// Description for OperateCustWinLossReportView.
    /// </summary>
    public partial class OperateCustWinLossReportView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the OperateCustWinLossReportView class.
        /// </summary>
        public OperateCustWinLossReportView() {
            InitializeComponent();

            if (!SimpleIoc.Default.IsRegistered<ReportRepository>()) {
                SimpleIoc.Default.Register<ReportRepository>();
            }

            if (!SimpleIoc.Default.IsRegistered<OperateCustWinLossReportViewModel>()) {
                SimpleIoc.Default.Register<OperateCustWinLossReportViewModel>();
            }
            
            this.DataContext = ServiceLocator.Current.GetInstance<OperateCustWinLossReportViewModel>();            
        }
    }
}