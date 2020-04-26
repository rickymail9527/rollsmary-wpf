/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.Report.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Report.Service;
using RollsMary.Share.Global;

namespace RollsMary.Report.ViewModel {
    /// <summary>
    /// This class contains static references to all the view models in the
    /// application and provides an entry point for the bindings.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                SimpleIoc.Default.Register<IReportRepository, ReportRepository>();
                SimpleIoc.Default.Register<ReportSummaryViewModel>();
                SimpleIoc.Default.Register<ReportOperationViewModel>();
                SimpleIoc.Default.Register<ICRMReportRepository, CRMReportRepository>();
                SimpleIoc.Default.Register<CRMReportSummaryViewModel>();
            } else {
                SimpleIoc.Default.Register<IReportRepository, ReportRepository>();
                SimpleIoc.Default.Register<ReportSummaryViewModel>();
                SimpleIoc.Default.Register<ReportOperationViewModel>();
                SimpleIoc.Default.Register<ICRMReportRepository, CRMReportRepository>();
                SimpleIoc.Default.Register<CRMReportSummaryViewModel>();
            }

        }

        public static ReportSummaryViewModel ReportSummary(string pKey) {
            string _key = Func.Get_RealKey<ReportSummaryViewModel>(pKey);
            ReportSummaryViewModel _vm = ServiceLocator.Current.GetInstance<ReportSummaryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CRMReportSummaryViewModel CRMReportSummary(string key) {
            string _key = Func.Get_RealKey<CRMReportSummaryViewModel>(key);
            var vm = ServiceLocator.Current.GetInstance<CRMReportSummaryViewModel>(_key);
            vm.TypeKey = _key;
            return vm;
        }

        public static ReportOperationViewModel ReportOperation(string pKey) {
            string _key = Func.Get_RealKey<ReportOperationViewModel>(pKey);
            ReportOperationViewModel _vm = ServiceLocator.Current.GetInstance<ReportOperationViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IReportRepository>();
            SimpleIoc.Default.Unregister<ReportSummaryViewModel>();
            SimpleIoc.Default.Unregister<ICRMReportRepository>();
            SimpleIoc.Default.Unregister<CRMReportSummaryViewModel>();
        }
    }
}