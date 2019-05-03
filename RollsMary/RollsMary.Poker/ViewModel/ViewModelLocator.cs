using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Poker.ViewModel.Popup;
using RollsMary.Share.Global;

namespace RollsMary.Poker.ViewModel {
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
                //  SimpleIoc.Default.Register<Service.IVIPRepository, Service.VIPRepository>();
                SimpleIoc.Default.Register<Service.IPokerRepository, Service.PokerRepository>();
                SimpleIoc.Default.Register<PokerLstViewModel>();
                SimpleIoc.Default.Register<PokerApproveLstViewModel>();
                SimpleIoc.Default.Register<PokerDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerAgentAddCapitalViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceAddCapitalViewModel>();
                SimpleIoc.Default.Register<PokerApproveLstViewModel>();
                SimpleIoc.Default.Register<PopupPokerEndViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceBettingViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceTranEditViewModel>();
                SimpleIoc.Default.Register<PokerCentreDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerCentreConfirmViewModel>();
                SimpleIoc.Default.Register<PokerCommRateSetViewModel>();
                SimpleIoc.Default.Register<PokerRatioViewModel>();



            } else {
                //SimpleIoc.Default.Register<MarketingDtlV2ViewModel>();
                //  SimpleIoc.Default.Register<Service.IVIPRepository, Service.VIPRepository>();
                SimpleIoc.Default.Register<Service.IPokerRepository, Service.PokerRepository>();
                SimpleIoc.Default.Register<PokerLstViewModel>();
                SimpleIoc.Default.Register<PokerApproveLstViewModel>();
                SimpleIoc.Default.Register<PokerDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerAgentAddCapitalViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceAddCapitalViewModel>();
                SimpleIoc.Default.Register<PokerApproveLstViewModel>();
                SimpleIoc.Default.Register<PopupPokerEndViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceBettingViewModel>();
                SimpleIoc.Default.Register<PopupPokerInsuranceTranEditViewModel>();
                SimpleIoc.Default.Register<PokerCentreDtlViewModel>();
                SimpleIoc.Default.Register<PopupPokerCentreConfirmViewModel>();
                SimpleIoc.Default.Register<PokerCommRateSetViewModel>();
                SimpleIoc.Default.Register<PokerRatioViewModel>();

            }

        }

        public static PokerLstViewModel PokerLstView(string pKey) {


            string _key = Func.Get_RealKey<PokerLstViewModel>(pKey);

            PokerLstViewModel _vm = ServiceLocator.Current.GetInstance<PokerLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PokerDtlViewModel PokerDtlView(string pKey) {


            string _key = Func.Get_RealKey<PokerDtlViewModel>(pKey);

            PokerDtlViewModel _vm = ServiceLocator.Current.GetInstance<PokerDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PopupPokerInsuranceTranEditViewModel PopupPokerInsuranceTranEditView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerInsuranceTranEditViewModel>(pKey);
            PopupPokerInsuranceTranEditViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerInsuranceTranEditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerInsuranceBettingViewModel PopupPokerInsuranceBettingView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerInsuranceBettingViewModel>(pKey);
            PopupPokerInsuranceBettingViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerInsuranceBettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerEndViewModel PopupPokerEndView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerEndViewModel>(pKey);
            PopupPokerEndViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerEndViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static PokerApproveLstViewModel PokerApproveLstView(string pKey) {
            string _key = Func.Get_RealKey<PokerApproveLstViewModel>(pKey);

            PokerApproveLstViewModel _vm = ServiceLocator.Current.GetInstance<PokerApproveLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerAgentAddCapitalViewModel PopupPokerAgentAddCapitalView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerAgentAddCapitalViewModel>(pKey);
            PopupPokerAgentAddCapitalViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerAgentAddCapitalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerInsuranceAddCapitalViewModel PopupPokerInsuranceAddCapitalView(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerInsuranceAddCapitalViewModel>(pKey);
            PopupPokerInsuranceAddCapitalViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerInsuranceAddCapitalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        public static PokerCentreDtlViewModel PokerCentreDtlViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerCentreDtlViewModel>(pKey);
            PokerCentreDtlViewModel _vm = ServiceLocator.Current.GetInstance<PokerCentreDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopupPokerCentreConfirmViewModel PopupPokerCentreConfirmViewModel(string pKey) {
            string _key = Func.Get_RealKey<PopupPokerCentreConfirmViewModel>(pKey);
            PopupPokerCentreConfirmViewModel _vm = ServiceLocator.Current.GetInstance<PopupPokerCentreConfirmViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerCommRateSetViewModel PokerCommRateSetViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerCommRateSetViewModel>(pKey);
            PokerCommRateSetViewModel _vm = ServiceLocator.Current.GetInstance<PokerCommRateSetViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PokerRatioViewModel PokerRatioViewModel(string pKey) {
            string _key = Func.Get_RealKey<PokerRatioViewModel>(pKey);
            PokerRatioViewModel _vm = ServiceLocator.Current.GetInstance<PokerRatioViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.IPokerRepository>();
            SimpleIoc.Default.Unregister<PokerLstViewModel>();
            SimpleIoc.Default.Unregister<PokerApproveLstViewModel>();
            SimpleIoc.Default.Unregister<PokerDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerAgentAddCapitalViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerInsuranceAddCapitalViewModel>();
            SimpleIoc.Default.Unregister<PokerApproveLstViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerEndViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerInsuranceBettingViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerInsuranceTranEditViewModel>();
            SimpleIoc.Default.Unregister<PokerCentreDtlViewModel>();
            SimpleIoc.Default.Unregister<PopupPokerCentreConfirmViewModel>();
            SimpleIoc.Default.Unregister<PokerCommRateSetViewModel>();
            SimpleIoc.Default.Unregister<PokerRatioViewModel>();
        }



    }
}
