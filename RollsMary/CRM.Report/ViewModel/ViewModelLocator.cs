using CRM.Report.Service;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace CRM.Report.ViewModel {
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);
            SimpleIoc.Default.Register<IReportRepository, ReportRepository>();
            SimpleIoc.Default.Register<ReportSummaryViewModel>();
        }

        public static ReportSummaryViewModel ReportSummary(string key) {
            string _key = Func.Get_RealKey<ReportSummaryViewModel>(key);
            var vm = ServiceLocator.Current.GetInstance<ReportSummaryViewModel>(_key);
            vm.TypeKey = _key;
            return vm;
        }

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IReportRepository>();
            SimpleIoc.Default.Unregister<ReportSummaryViewModel>();
        }
    }
}