using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.Enquiry.ViewModel {
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                //will change to design service
                SimpleIoc.Default.Register<Enquiry.Service.IEnquiryRepository, Enquiry.Service.EnquiryRepository>();

                SimpleIoc.Default.Register<IOU_IOEnquiryViewModel>();
                SimpleIoc.Default.Register<PoteRollingAgenEnquiryViewModel>();
                SimpleIoc.Default.Register<RollingEnquiryViewModel>();
                SimpleIoc.Default.Register<SMSEnquiryViewModel>();
                SimpleIoc.Default.Register<TranLogEnquiryViewModel>();
                SimpleIoc.Default.Register<SettleCommisionEnquiryViewModel>();
                SimpleIoc.Default.Register<CiscoActionHisEnquiryViewModel>();
                SimpleIoc.Default.Register<CiscoActionHisEnquiryDtlViewModel>();
                SimpleIoc.Default.Register<ApiAuthTranEnquiryViewModel>();

            } else {
                SimpleIoc.Default.Register<Enquiry.Service.IEnquiryRepository, Enquiry.Service.EnquiryRepository>();

                SimpleIoc.Default.Register<IOU_IOEnquiryViewModel>();
                SimpleIoc.Default.Register<PoteRollingAgenEnquiryViewModel>();
                SimpleIoc.Default.Register<RollingEnquiryViewModel>();
                SimpleIoc.Default.Register<SMSEnquiryViewModel>();
                SimpleIoc.Default.Register<TranLogEnquiryViewModel>();
                SimpleIoc.Default.Register<SettleCommisionEnquiryViewModel>();
                SimpleIoc.Default.Register<CiscoActionHisEnquiryDtlViewModel>();
                SimpleIoc.Default.Register<CiscoActionHisEnquiryViewModel>();
                SimpleIoc.Default.Register<ApiAuthTranEnquiryViewModel>();
            }


        }


        public static IOU_IOEnquiryViewModel IOU_IOEnquiry(string pKey) {
            string _key = Func.Get_RealKey<IOU_IOEnquiryViewModel>(pKey);
            IOU_IOEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<IOU_IOEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static PoteRollingAgenEnquiryViewModel PoteRollingAgenEnquiry(string pKey) {
            string _key = Func.Get_RealKey<PoteRollingAgenEnquiryViewModel>(pKey);
            PoteRollingAgenEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<PoteRollingAgenEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RollingEnquiryViewModel RollingEnquiry(string pKey) {
            string _key = Func.Get_RealKey<RollingEnquiryViewModel>(pKey);
            RollingEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<RollingEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SMSEnquiryViewModel SMSEnquiry(string pKey) {
            string _key = Func.Get_RealKey<SMSEnquiryViewModel>(pKey);
            SMSEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<SMSEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TranLogEnquiryViewModel TranLogEnquiry(string pKey) {
            string _key = Func.Get_RealKey<TranLogEnquiryViewModel>(pKey);
            TranLogEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<TranLogEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleCommisionEnquiryViewModel SettleCommisionEnquiry(string pKey) {
            string _key = Func.Get_RealKey<SettleCommisionEnquiryViewModel>(pKey);
            SettleCommisionEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<SettleCommisionEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CiscoActionHisEnquiryViewModel CiscoActionHisEnquiry(string pKey) {
            string _key = Func.Get_RealKey<CiscoActionHisEnquiryViewModel>(pKey);
            CiscoActionHisEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<CiscoActionHisEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CiscoActionHisEnquiryDtlViewModel CiscoActionHisEnquiryDtl(string pKey) {
            string _key = Func.Get_RealKey<CiscoActionHisEnquiryViewModel>(pKey);
            CiscoActionHisEnquiryDtlViewModel _vm = ServiceLocator.Current.GetInstance<CiscoActionHisEnquiryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ApiAuthTranEnquiryViewModel ApiAuthTranEnquiry(string pKey) {
            string _key = Func.Get_RealKey<ApiAuthTranEnquiryViewModel>(pKey);
            ApiAuthTranEnquiryViewModel _vm = ServiceLocator.Current.GetInstance<ApiAuthTranEnquiryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Enquiry.Service.IEnquiryRepository>();
            SimpleIoc.Default.Unregister<IOU_IOEnquiryViewModel>();
            SimpleIoc.Default.Unregister<PoteRollingAgenEnquiryViewModel>();
            SimpleIoc.Default.Unregister<RollingEnquiryViewModel>();
            SimpleIoc.Default.Unregister<SMSEnquiryViewModel>();
            SimpleIoc.Default.Unregister<TranLogEnquiryViewModel>();
            SimpleIoc.Default.Unregister<SettleCommisionEnquiryViewModel>();
            SimpleIoc.Default.Unregister<CiscoActionHisEnquiryViewModel>();
            SimpleIoc.Default.Unregister<CiscoActionHisEnquiryDtlViewModel>();
            SimpleIoc.Default.Unregister<ApiAuthTranEnquiryViewModel>();
        }
    }
}
