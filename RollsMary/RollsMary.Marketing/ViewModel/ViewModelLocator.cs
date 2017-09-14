using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.Marketing.ViewModel {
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
                SimpleIoc.Default.Register<Service.IMarketingRepository, Service.MarketingRepository>();
                //SimpleIoc.Default.Register<MarketingDtlV2ViewModel>();
                SimpleIoc.Default.Register<MonthlyReportViewModel>();
                SimpleIoc.Default.Register<MDWinLossViewModel>();
                SimpleIoc.Default.Register<AgentMDLstViewModel>();
            } else {
                //SimpleIoc.Default.Register<MarketingDtlV2ViewModel>();
                SimpleIoc.Default.Register<Service.IMarketingRepository, Service.MarketingRepository>();
                SimpleIoc.Default.Register<MonthlyReportViewModel>();
                SimpleIoc.Default.Register<MDWinLossViewModel>();
                SimpleIoc.Default.Register<AgentMDLstViewModel>();
            }

        }


        //public static IOUPenaltyStatusViewModel IOUPenaltyStatus(string pKey) {
        //    string _key = Func.Get_RealKey<IOUPenaltyStatusViewModel>(pKey);
        //    IOUPenaltyStatusViewModel _vm = ServiceLocator.Current.GetInstance<IOUPenaltyStatusViewModel>(_key);
        //    _vm.TypeKey = _key;
        //    return _vm;
        //}

        public static MonthlyReportViewModel MonthlyReportView(string pKey) {
            string _key = Func.Get_RealKey<MonthlyReportViewModel>(pKey);
            MonthlyReportViewModel _vm = ServiceLocator.Current.GetInstance<MonthlyReportViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MDWinLossViewModel MDWinLossView(string pKey) {
            string _key = Func.Get_RealKey<MDWinLossViewModel>(pKey);
            MDWinLossViewModel _vm = ServiceLocator.Current.GetInstance<MDWinLossViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentMDLstViewModel AgentMDLstView(string pKey) {
            string _key = Func.Get_RealKey<AgentMDLstViewModel>(pKey);
            AgentMDLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentMDLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;

        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.IMarketingRepository>();
            //SimpleIoc.Default.Unregister<MarketingDtlV2ViewModel>();
            SimpleIoc.Default.Unregister<MonthlyReportViewModel>();
            SimpleIoc.Default.Unregister<MDWinLossViewModel>();
            SimpleIoc.Default.Unregister<AgentMDLstViewModel>();
        }
    }
}