using CRM.Other.Service;
using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace CRM.Other.ViewModel {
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
                SimpleIoc.Default.Register<IOtherRepository, OtherRepository>();
                SimpleIoc.Default.Register<ComplaintLstViewModel>();
                SimpleIoc.Default.Register<ComplaintDtlViewModel>();
                SimpleIoc.Default.Register<ComplaintFollowDtlViewModel>();
                SimpleIoc.Default.Register<AdviceLstViewModel>();
                SimpleIoc.Default.Register<AdviceDtlViewModel>();
                SimpleIoc.Default.Register<PointsTradingLstViewModel>();
                SimpleIoc.Default.Register<PointsTradingDtlViewModel>();
                SimpleIoc.Default.Register<PointsTradingRemarksDtlViewModel>();
                SimpleIoc.Default.Register<PointsTradingHistoryDtlViewModel>();
                SimpleIoc.Default.Register<ComplaintDtlViewModel>();
            } else {
                SimpleIoc.Default.Register<IOtherRepository, OtherRepository>();
                SimpleIoc.Default.Register<ComplaintLstViewModel>();
                SimpleIoc.Default.Register<ComplaintDtlViewModel>();
                SimpleIoc.Default.Register<ComplaintFollowDtlViewModel>();
                SimpleIoc.Default.Register<AdviceLstViewModel>();
                SimpleIoc.Default.Register<AdviceDtlViewModel>();
                SimpleIoc.Default.Register<PointsTradingLstViewModel>();
                SimpleIoc.Default.Register<PointsTradingDtlViewModel>();
                SimpleIoc.Default.Register<PointsTradingRemarksDtlViewModel>();
                SimpleIoc.Default.Register<PointsTradingHistoryDtlViewModel>();
                SimpleIoc.Default.Register<ComplaintRequestSummaryViewModel>();
            }

        }
        #region 投訴管理
        internal static ComplaintLstViewModel ComplaintLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<ComplaintLstViewModel>(pKey);
            ComplaintLstViewModel _vm = ServiceLocator.Current.GetInstance<ComplaintLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ComplaintDtlViewModel ComplaintDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ComplaintDtlViewModel>(pKey);
            ComplaintDtlViewModel _vm = ServiceLocator.Current.GetInstance<ComplaintDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ComplaintFollowDtlViewModel ComplaintFollowDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ComplaintFollowDtlViewModel>(pKey);
            ComplaintFollowDtlViewModel _vm = ServiceLocator.Current.GetInstance<ComplaintFollowDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region 集團意見及需求管理
        internal static AdviceLstViewModel AdviceLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<AdviceLstViewModel>(pKey);
            AdviceLstViewModel _vm = ServiceLocator.Current.GetInstance<AdviceLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static AdviceDtlViewModel AdviceDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<AdviceDtlViewModel>(pKey);
            AdviceDtlViewModel _vm = ServiceLocator.Current.GetInstance<AdviceDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region 積分買賣管理
        internal static PointsTradingLstViewModel PointsTradingLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<PointsTradingLstViewModel>(pKey);
            PointsTradingLstViewModel _vm = ServiceLocator.Current.GetInstance<PointsTradingLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static PointsTradingDtlViewModel PointsTradingDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PointsTradingDtlViewModel>(pKey);
            PointsTradingDtlViewModel _vm = ServiceLocator.Current.GetInstance<PointsTradingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static PointsTradingRemarksDtlViewModel PointsTradingRemarksDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PointsTradingRemarksDtlViewModel>(pKey);
            PointsTradingRemarksDtlViewModel _vm = ServiceLocator.Current.GetInstance<PointsTradingRemarksDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PointsTradingHistoryDtlViewModel PointsTradingHistoryDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PointsTradingHistoryDtlViewModel>(pKey);
            PointsTradingHistoryDtlViewModel _vm = ServiceLocator.Current.GetInstance<PointsTradingHistoryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        internal static ComplaintRequestSummaryViewModel ComplaintRequestSummary(string pKey) {
            string _key = Func.Get_RealKey<ComplaintRequestSummaryViewModel>(pKey);
            ComplaintRequestSummaryViewModel _vm = ServiceLocator.Current.GetInstance<ComplaintRequestSummaryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IOtherRepository>();
            SimpleIoc.Default.Unregister<ComplaintLstViewModel>();
            SimpleIoc.Default.Unregister<ComplaintDtlViewModel>();
            SimpleIoc.Default.Unregister<ComplaintFollowDtlViewModel>();
            SimpleIoc.Default.Unregister<AdviceLstViewModel>();
            SimpleIoc.Default.Unregister<AdviceDtlViewModel>();
            SimpleIoc.Default.Unregister<PointsTradingLstViewModel>();
            SimpleIoc.Default.Unregister<PointsTradingDtlViewModel>();
            SimpleIoc.Default.Unregister<PointsTradingRemarksDtlViewModel>();
            SimpleIoc.Default.Unregister<PointsTradingHistoryDtlViewModel>();
            SimpleIoc.Default.Unregister<ComplaintRequestSummaryViewModel>();
        }
    }
}