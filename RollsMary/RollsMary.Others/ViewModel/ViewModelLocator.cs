using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.Others.ViewModel {
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                //will change to design service
                SimpleIoc.Default.Register<Service.IOthersRepository, Service.OthersRepository>();
                SimpleIoc.Default.Register<CustExternalRollApprovalViewModel>();
                SimpleIoc.Default.Register<IOUWarnLstViewModel>();
                SimpleIoc.Default.Register<RemittanceTranDtlViewModel>();
                SimpleIoc.Default.Register<RemittanceTranLstViewModel>();
                SimpleIoc.Default.Register<RollingDailyViewModel>();
                SimpleIoc.Default.Register<ShiftUserLstViewModel>();
                SimpleIoc.Default.Register<OtherJunketLstViewModel>();
                SimpleIoc.Default.Register<OtherJunketDtlViewModel>();
                SimpleIoc.Default.Register<Popup.RemittanceExchangeViewModel>();
                SimpleIoc.Default.Register<EventLstViewModel>();
                SimpleIoc.Default.Register<EventDtlViewModel>();
                SimpleIoc.Default.Register<LIMOBookingViewModel>();
                SimpleIoc.Default.Register<GiftTranLstViewModel>();
                SimpleIoc.Default.Register<GiftTranRedemViewModel>();
                SimpleIoc.Default.Register<MDDashboardViewModel>();
                SimpleIoc.Default.Register<TargetRollingLstViewModel>();
                SimpleIoc.Default.Register<TargetRollingDtlViewModel>();
                SimpleIoc.Default.Register<RemittanceCefViewModel>();
                SimpleIoc.Default.Register<ApprovalCefViewModel>();
                SimpleIoc.Default.Register<RemittanceTranExchangeViewModel>();
                SimpleIoc.Default.Register<Popup.RemittanceExchangeCancelViewModel>();

            } else {
                SimpleIoc.Default.Register<Others.Service.IOthersRepository, Others.Service.OthersRepository>();
                SimpleIoc.Default.Register<CustExternalRollApprovalViewModel>();
                SimpleIoc.Default.Register<IOUWarnLstViewModel>();
                SimpleIoc.Default.Register<RemittanceTranDtlViewModel>();
                SimpleIoc.Default.Register<RemittanceTranLstViewModel>();
                SimpleIoc.Default.Register<RollingDailyViewModel>();
                SimpleIoc.Default.Register<ShiftUserLstViewModel>();
                SimpleIoc.Default.Register<OtherJunketLstViewModel>();
                SimpleIoc.Default.Register<OtherJunketDtlViewModel>();
                SimpleIoc.Default.Register<Popup.RemittanceExchangeViewModel>();
                SimpleIoc.Default.Register<EventLstViewModel>();
                SimpleIoc.Default.Register<EventDtlViewModel>();
                SimpleIoc.Default.Register<LIMOBookingViewModel>();
                SimpleIoc.Default.Register<GiftTranLstViewModel>();
                SimpleIoc.Default.Register<GiftTranRedemViewModel>();
                SimpleIoc.Default.Register<MDDashboardViewModel>();
                SimpleIoc.Default.Register<TargetRollingLstViewModel>();
                SimpleIoc.Default.Register<TargetRollingDtlViewModel>();
                SimpleIoc.Default.Register<RemittanceCefViewModel>();
                SimpleIoc.Default.Register<ApprovalCefViewModel>();
                SimpleIoc.Default.Register<RemittanceTranExchangeViewModel>();
                SimpleIoc.Default.Register<Popup.RemittanceExchangeCancelViewModel>();
            }

        }

        public static CustExternalRollApprovalViewModel CustExternalRollApproval(string pKey) {
            string _key = Func.Get_RealKey<CustExternalRollApprovalViewModel>(pKey);
            CustExternalRollApprovalViewModel _vm = ServiceLocator.Current.GetInstance<CustExternalRollApprovalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static IOUWarnLstViewModel IOUWarnLst(string pKey) {
            string _key = Func.Get_RealKey<IOUWarnLstViewModel>(pKey);
            IOUWarnLstViewModel _vm = ServiceLocator.Current.GetInstance<IOUWarnLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RemittanceTranDtlViewModel RemittanceTranDtl(string pKey) {
            string _key = Func.Get_RealKey<RemittanceTranDtlViewModel>(pKey);
            RemittanceTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<RemittanceTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RemittanceTranLstViewModel RemittanceTranLst(string pKey) {
            string _key = Func.Get_RealKey<RemittanceTranLstViewModel>(pKey);
            RemittanceTranLstViewModel _vm = ServiceLocator.Current.GetInstance<RemittanceTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RollingDailyViewModel RollingDaily(string pKey) {
            string _key = Func.Get_RealKey<RollingDailyViewModel>(pKey);
            RollingDailyViewModel _vm = ServiceLocator.Current.GetInstance<RollingDailyViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ShiftUserLstViewModel ShiftUserLst(string pKey) {
            string _key = Func.Get_RealKey<ShiftUserLstViewModel>(pKey);
            ShiftUserLstViewModel _vm = ServiceLocator.Current.GetInstance<ShiftUserLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        public static OtherJunketLstViewModel OtherJunketLst(string pKey) {
            string _key = Func.Get_RealKey<OtherJunketLstViewModel>(pKey);
            OtherJunketLstViewModel _vm = ServiceLocator.Current.GetInstance<OtherJunketLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static OtherJunketDtlViewModel OtherJunketDtl(string pKey) {
            string _key = Func.Get_RealKey<OtherJunketDtlViewModel>(pKey);
            OtherJunketDtlViewModel _vm = ServiceLocator.Current.GetInstance<OtherJunketDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.RemittanceExchangeViewModel RemittanceExchange(string pKey) {
            string _key = Func.Get_RealKey<Popup.RemittanceExchangeViewModel>(pKey);
            Popup.RemittanceExchangeViewModel _vm = ServiceLocator.Current.GetInstance<Popup.RemittanceExchangeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.RemittanceExchangeCancelViewModel RemittanceExchangeCancel(string pKey) {
            string _key = Func.Get_RealKey<Popup.RemittanceExchangeCancelViewModel>(pKey);
            Popup.RemittanceExchangeCancelViewModel _vm = ServiceLocator.Current.GetInstance<Popup.RemittanceExchangeCancelViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static EventLstViewModel EventLst(string pKey) {
            string _key = Func.Get_RealKey<EventLstViewModel>(pKey);
            EventLstViewModel _vm = ServiceLocator.Current.GetInstance<EventLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static EventDtlViewModel EventDtl(string pKey) {
            string _key = Func.Get_RealKey<EventDtlViewModel>(pKey);
            EventDtlViewModel _vm = ServiceLocator.Current.GetInstance<EventDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static LIMOBookingViewModel LIMOBooking(string pKey) {
            string _key = Func.Get_RealKey<LIMOBookingViewModel>(pKey);
            LIMOBookingViewModel _vm = ServiceLocator.Current.GetInstance<LIMOBookingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static GiftTranLstViewModel GiftTranLst(string pKey) {
            string _key = Func.Get_RealKey<GiftTranLstViewModel>(pKey);
            GiftTranLstViewModel _vm = ServiceLocator.Current.GetInstance<GiftTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static GiftTranRedemViewModel GiftTranRedem(string pKey) {
            string _key = Func.Get_RealKey<GiftTranRedemViewModel>(pKey);
            GiftTranRedemViewModel _vm = ServiceLocator.Current.GetInstance<GiftTranRedemViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MDDashboardViewModel MDDashboard(string pKey) {
            string _key = Func.Get_RealKey<MDDashboardViewModel>(pKey);
            MDDashboardViewModel _vm = ServiceLocator.Current.GetInstance<MDDashboardViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static TargetRollingDtlViewModel TargetRollingDtl(string pKey) {
            string _key = Func.Get_RealKey<TargetRollingDtlViewModel>(pKey);
            TargetRollingDtlViewModel _vm = ServiceLocator.Current.GetInstance<TargetRollingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static TargetRollingLstViewModel TargetRollingLst(string pKey) {
            string _key = Func.Get_RealKey<TargetRollingLstViewModel>(pKey);
            TargetRollingLstViewModel _vm = ServiceLocator.Current.GetInstance<TargetRollingLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RemittanceCefViewModel RemittanceCef(string pKey) {
            string _key = Func.Get_RealKey<RemittanceCefViewModel>(pKey);
            RemittanceCefViewModel _vm = ServiceLocator.Current.GetInstance<RemittanceCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ApprovalCefViewModel ApprovalCef(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(ApprovalCefViewModel));
            ApprovalCefViewModel _vm = ServiceLocator.Current.GetInstance<ApprovalCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static RemittanceTranExchangeViewModel RemittanceTranExchange(string pKey) {
            string _key = Func.Get_RealKey<RemittanceTranExchangeViewModel>(pKey);
            RemittanceTranExchangeViewModel _vm = ServiceLocator.Current.GetInstance<RemittanceTranExchangeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Others.Service.IOthersRepository>();
            SimpleIoc.Default.Unregister<IOUWarnLstViewModel>();
            SimpleIoc.Default.Unregister<RemittanceTranDtlViewModel>();
            SimpleIoc.Default.Unregister<RemittanceTranLstViewModel>();
            SimpleIoc.Default.Unregister<RollingDailyViewModel>();
            SimpleIoc.Default.Unregister<ShiftUserLstViewModel>();
            SimpleIoc.Default.Unregister<OtherJunketLstViewModel>();
            SimpleIoc.Default.Unregister<OtherJunketDtlViewModel>();
            SimpleIoc.Default.Unregister<Popup.RemittanceExchangeViewModel>();
            SimpleIoc.Default.Unregister<EventLstViewModel>();
            SimpleIoc.Default.Unregister<EventDtlViewModel>();
            SimpleIoc.Default.Unregister<LIMOBookingViewModel>();
            SimpleIoc.Default.Unregister<GiftTranLstViewModel>();
            SimpleIoc.Default.Unregister<GiftTranRedemViewModel>();
            SimpleIoc.Default.Unregister<MDDashboardViewModel>();
            SimpleIoc.Default.Unregister<TargetRollingLstViewModel>();
            SimpleIoc.Default.Unregister<TargetRollingDtlViewModel>();
            SimpleIoc.Default.Unregister<RemittanceCefViewModel>();
            //SimpleIoc.Default.Unregister<ApprovalCefViewModel>();
            SimpleIoc.Default.Unregister<RemittanceTranExchangeViewModel>();
            SimpleIoc.Default.Unregister<Popup.RemittanceExchangeCancelViewModel>();




        }
    }
}