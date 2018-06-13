using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.EMI.Service;
using RollsMary.EMI.ViewModel.Popup;
using RollsMary.Share.Global;

namespace RollsMary.EMI.ViewModel {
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
                SimpleIoc.Default.Register<IEMIRepository, EMIRepository>();

                SimpleIoc.Default.Register<UsrCapitalTranLstViewModel>();
                SimpleIoc.Default.Register<UsrCapitalTranDtlViewModel>();
                SimpleIoc.Default.Register<UsrPreviewDepositWithdrawViewModel>();
                SimpleIoc.Default.Register<UsrChipTranLstViewModel>();
                SimpleIoc.Default.Register<UsrChipTranDtlViewModel>();
                SimpleIoc.Default.Register<UsrChipTranWithdrawViewModel>();
                SimpleIoc.Default.Register<UsrDepositWithdrawRequestLstViewModel>();
                SimpleIoc.Default.Register<UsrDepositWithdrawRequestDtlViewModel>();
                SimpleIoc.Default.Register<UsrChipCapitalBalViewModel>();
            } else {
                SimpleIoc.Default.Register<IEMIRepository, EMIRepository>();

                SimpleIoc.Default.Register<UsrCapitalTranLstViewModel>();
                SimpleIoc.Default.Register<UsrCapitalTranDtlViewModel>();
                SimpleIoc.Default.Register<UsrPreviewDepositWithdrawViewModel>();
                SimpleIoc.Default.Register<UsrChipTranLstViewModel>();
                SimpleIoc.Default.Register<UsrChipTranDtlViewModel>();
                SimpleIoc.Default.Register<UsrChipTranWithdrawViewModel>();
                SimpleIoc.Default.Register<UsrDepositWithdrawRequestLstViewModel>();
                SimpleIoc.Default.Register<UsrDepositWithdrawRequestDtlViewModel>();
                SimpleIoc.Default.Register<UsrChipCapitalBalViewModel>();
            }

        }

        public static UsrCapitalTranLstViewModel UsrCapitalTranLstView(string pKey) {
            string _key = Func.Get_RealKey<UsrCapitalTranLstViewModel>(pKey);
            UsrCapitalTranLstViewModel _vm = ServiceLocator.Current.GetInstance<UsrCapitalTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UsrCapitalTranDtlViewModel UsrCapitalTranDtlView(string pKey) {
            string _key = Func.Get_RealKey<UsrCapitalTranDtlViewModel>(pKey);
            UsrCapitalTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<UsrCapitalTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UsrPreviewDepositWithdrawViewModel UsrPreviewDepositWithdrawView(string pKey) {
            string _key = Func.Get_RealKey<UsrPreviewDepositWithdrawViewModel>(pKey);
            UsrPreviewDepositWithdrawViewModel _vm = ServiceLocator.Current.GetInstance<UsrPreviewDepositWithdrawViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UsrChipTranLstViewModel UsrChipTranLstView(string pKey) {
            string _key = Func.Get_RealKey<UsrChipTranLstViewModel>(pKey);
            UsrChipTranLstViewModel _vm = ServiceLocator.Current.GetInstance<UsrChipTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UsrChipTranDtlViewModel UsrChipTranDtlView(string pKey) {
            string _key = Func.Get_RealKey<UsrChipTranDtlViewModel>(pKey);
            UsrChipTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<UsrChipTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UsrChipTranWithdrawViewModel UsrChipTranWithdrawView(string pKey) {
            string _key = Func.Get_RealKey<UsrChipTranWithdrawViewModel>(pKey);
            UsrChipTranWithdrawViewModel _vm = ServiceLocator.Current.GetInstance<UsrChipTranWithdrawViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UsrDepositWithdrawRequestLstViewModel UsrDepositWithdrawRequestLstView(string pKey) {
            string _key = Func.Get_RealKey<UsrDepositWithdrawRequestLstViewModel>(pKey);
            UsrDepositWithdrawRequestLstViewModel _vm = ServiceLocator.Current.GetInstance<UsrDepositWithdrawRequestLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UsrDepositWithdrawRequestDtlViewModel UsrDepositWithdrawRequestDtlView(string pKey) {
            string _key = Func.Get_RealKey<UsrDepositWithdrawRequestDtlViewModel>(pKey);
            UsrDepositWithdrawRequestDtlViewModel _vm = ServiceLocator.Current.GetInstance<UsrDepositWithdrawRequestDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static UsrChipCapitalBalViewModel UsrChipCapitalBalView(string pKey) {
            string _key = Func.Get_RealKey<UsrChipCapitalBalViewModel>(pKey);
            UsrChipCapitalBalViewModel _vm = ServiceLocator.Current.GetInstance<UsrChipCapitalBalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IEMIRepository>();
            SimpleIoc.Default.Unregister<UsrCapitalTranLstViewModel>();
            SimpleIoc.Default.Unregister<UsrCapitalTranDtlViewModel>();
            SimpleIoc.Default.Unregister<UsrPreviewDepositWithdrawViewModel>();
            SimpleIoc.Default.Unregister<UsrChipTranLstViewModel>();
            SimpleIoc.Default.Unregister<UsrChipTranDtlViewModel>();
            SimpleIoc.Default.Unregister<UsrChipTranWithdrawViewModel>();
            SimpleIoc.Default.Unregister<UsrDepositWithdrawRequestLstViewModel>();
            SimpleIoc.Default.Unregister<UsrDepositWithdrawRequestDtlViewModel>();
            SimpleIoc.Default.Unregister<UsrChipCapitalBalViewModel>();
        }
    }
}