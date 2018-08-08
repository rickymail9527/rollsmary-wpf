using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;
using RollsMary.VIP.ViewModel.PopUp;

namespace RollsMary.VIP.ViewModel {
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
                SimpleIoc.Default.Register<Service.IVIPRepository, Service.VIPRepository>();
                //SimpleIoc.Default.Register<MarketingDtlV2ViewModel>();
                SimpleIoc.Default.Register<TipsTranLstViewModel>();
                SimpleIoc.Default.Register<TipsTranDtlViewModel>();
                SimpleIoc.Default.Register<VIPServiceListViewModel>();
                SimpleIoc.Default.Register<RollTranInTouchDtlViewModel>();
                SimpleIoc.Default.Register<VIPServicePopUpViewModel>();
                SimpleIoc.Default.Register<RollTranInTouchLstViewModel>();
                SimpleIoc.Default.Register<VIPRealTimeWorkListViewModel>();
                SimpleIoc.Default.Register<VIPRealTimeWorkPopUpViewModel>();



            } else {
                //SimpleIoc.Default.Register<MarketingDtlV2ViewModel>();
                SimpleIoc.Default.Register<Service.IVIPRepository, Service.VIPRepository>();
                SimpleIoc.Default.Register<TipsTranLstViewModel>();
                SimpleIoc.Default.Register<TipsTranDtlViewModel>();
                SimpleIoc.Default.Register<RollTranInTouchDtlViewModel>();
                SimpleIoc.Default.Register<VIPServiceListViewModel>();
                SimpleIoc.Default.Register<VIPServicePopUpViewModel>();
                SimpleIoc.Default.Register<RollTranInTouchLstViewModel>();
                SimpleIoc.Default.Register<VIPRealTimeWorkListViewModel>();
                SimpleIoc.Default.Register<VIPRealTimeWorkPopUpViewModel>();
            }

        }

        public static TipsTranLstViewModel TipsTranLstView(string pKey) {
            string _key = Func.Get_RealKey<TipsTranLstViewModel>(pKey);
            TipsTranLstViewModel _vm = ServiceLocator.Current.GetInstance<TipsTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TipsTranDtlViewModel TipsTranDtlView(string pKey) {
            string _key = Func.Get_RealKey<TipsTranDtlViewModel>(pKey);
            TipsTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<TipsTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RollTranInTouchDtlViewModel RollTranInTouchDtlView(string pKey) {
            string _key = Func.Get_RealKey<RollTranInTouchDtlViewModel>(pKey);
            RollTranInTouchDtlViewModel _vm = ServiceLocator.Current.GetInstance<RollTranInTouchDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static VIPServiceListViewModel VIPServiceListView(string pKey) {
            string _key = Func.Get_RealKey<VIPServiceListViewModel>(pKey);
            VIPServiceListViewModel _vm = ServiceLocator.Current.GetInstance<VIPServiceListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static VIPServicePopUpViewModel VIPServicePopUpView(string pKey) {
            string _key = Func.Get_RealKey<VIPServicePopUpViewModel>(pKey);
            VIPServicePopUpViewModel _vm = ServiceLocator.Current.GetInstance<VIPServicePopUpViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static VIPRealTimeWorkPopUpViewModel VIPRealTimeWorkPopUpView(string pKey) {
            string _key = Func.Get_RealKey<VIPRealTimeWorkPopUpViewModel>(pKey);
            VIPRealTimeWorkPopUpViewModel _vm = ServiceLocator.Current.GetInstance<VIPRealTimeWorkPopUpViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RollTranInTouchLstViewModel RollTranInTouchLstView(string pKey) {
            string _key = Func.Get_RealKey<RollTranInTouchLstViewModel>(pKey);
            RollTranInTouchLstViewModel _vm = ServiceLocator.Current.GetInstance<RollTranInTouchLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static VIPRealTimeWorkListViewModel VIPRealTimeWorkList(string pKey) {
            string _key = Func.Get_RealKey<VIPRealTimeWorkListViewModel>(pKey);
            VIPRealTimeWorkListViewModel _vm = ServiceLocator.Current.GetInstance<VIPRealTimeWorkListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.IVIPRepository>();
            SimpleIoc.Default.Unregister<TipsTranLstViewModel>();
            SimpleIoc.Default.Unregister<TipsTranDtlViewModel>();
            SimpleIoc.Default.Unregister<RollTranInTouchDtlViewModel>();
            SimpleIoc.Default.Unregister<VIPServicePopUpViewModel>();
            SimpleIoc.Default.Unregister<VIPServiceListViewModel>();
            SimpleIoc.Default.Unregister<RollTranInTouchLstViewModel>();
            SimpleIoc.Default.Unregister<VIPRealTimeWorkListViewModel>();
            SimpleIoc.Default.Unregister<VIPRealTimeWorkPopUpViewModel>();
        }



    }
}
