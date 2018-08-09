using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.TeleBet.ViewModel {
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                //will change to design service
                SimpleIoc.Default.Register<TeleBet.Service.ITelebetRepository, TeleBet.Service.TelebetRepository>();
                SimpleIoc.Default.Register<Popup.PopupTelebetCustLogDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupEasybetGameHistViewModel>();
                SimpleIoc.Default.Register<Popup.PopupEasyBetGameRollingHistViewModel>();
                SimpleIoc.Default.Register<CustChipTranDtlViewModel>();
                SimpleIoc.Default.Register<CustomerTelbDtlViewModel>();
                SimpleIoc.Default.Register<CustomerTelbLstViewModel>();
                SimpleIoc.Default.Register<PropsChipTranDtlViewModel>();
                SimpleIoc.Default.Register<PropsChipTranLstViewModel>();
                SimpleIoc.Default.Register<TelebetRollingRequestLstViewModel>();
                SimpleIoc.Default.Register<TelbOneTimeViewModel>();
                SimpleIoc.Default.Register<CapitalDepositViewModel>();
                SimpleIoc.Default.Register<TelbApprovalDtlViewModel>();
                SimpleIoc.Default.Register<TelbEmptyPageViewModel>();
                SimpleIoc.Default.Register<CustomerChipTranBLstViewModel>();
                SimpleIoc.Default.Register<CustomerChipTranBDtlViewModel>();
                SimpleIoc.Default.Register<TelbTranLstViewModel>();
                SimpleIoc.Default.Register<TelbAgentWalletTranDtlViewModel>();
                SimpleIoc.Default.Register<TelbAgentWalletTranLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTelbWalletTranAmountInfoViewModel>();
            } else {
                SimpleIoc.Default.Register<TeleBet.Service.ITelebetRepository, TeleBet.Service.TelebetRepository>();
                SimpleIoc.Default.Register<Popup.PopupTelebetCustLogDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupEasybetGameHistViewModel>();
                SimpleIoc.Default.Register<Popup.PopupEasyBetGameRollingHistViewModel>();
                SimpleIoc.Default.Register<CustChipTranDtlViewModel>();
                SimpleIoc.Default.Register<CustomerTelbDtlViewModel>();
                SimpleIoc.Default.Register<CustomerTelbLstViewModel>();
                SimpleIoc.Default.Register<PropsChipTranDtlViewModel>();
                SimpleIoc.Default.Register<PropsChipTranLstViewModel>();
                SimpleIoc.Default.Register<TelebetRollingRequestLstViewModel>();
                SimpleIoc.Default.Register<TelbOneTimeViewModel>();
                SimpleIoc.Default.Register<CapitalDepositViewModel>();
                SimpleIoc.Default.Register<TelbApprovalDtlViewModel>();
                SimpleIoc.Default.Register<TelbEmptyPageViewModel>();
                SimpleIoc.Default.Register<CustomerChipTranBLstViewModel>();
                SimpleIoc.Default.Register<CustomerChipTranBDtlViewModel>();
                SimpleIoc.Default.Register<TelbTranLstViewModel>();
                SimpleIoc.Default.Register<TelbAgentWalletTranDtlViewModel>();
                SimpleIoc.Default.Register<TelbAgentWalletTranLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTelbWalletTranAmountInfoViewModel>();
            }

        }

        public static CustChipTranDtlViewModel CustChipTranDtl(string pKey) {
            string _key = Func.Get_RealKey<CustChipTranDtlViewModel>(pKey);
            CustChipTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<CustChipTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupTelebetCustLogDtlViewModel PopupTelebetCustLogDtl(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupTelebetCustLogDtlViewModel>(pKey);
            Popup.PopupTelebetCustLogDtlViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupTelebetCustLogDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustomerTelbDtlViewModel CustomerTelbDtl(string pKey) {
            string _key = Func.Get_RealKey<CustomerTelbDtlViewModel>(pKey);
            CustomerTelbDtlViewModel _vm = ServiceLocator.Current.GetInstance<CustomerTelbDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustomerTelbLstViewModel CustomerTelbLst(string pKey) {
            string _key = Func.Get_RealKey<CustomerTelbLstViewModel>(pKey);
            CustomerTelbLstViewModel _vm = ServiceLocator.Current.GetInstance<CustomerTelbLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PropsChipTranDtlViewModel PropsChipTranDtl(string pKey) {
            string _key = Func.Get_RealKey<PropsChipTranDtlViewModel>(pKey);
            PropsChipTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<PropsChipTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PropsChipTranLstViewModel PropsChipTranLst(string pKey) {
            string _key = Func.Get_RealKey<PropsChipTranLstViewModel>(pKey);
            PropsChipTranLstViewModel _vm = ServiceLocator.Current.GetInstance<PropsChipTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelebetRollingRequestLstViewModel TelebetRollingRequestLst(string pKey) {
            string _key = Func.Get_RealKey<TelebetRollingRequestLstViewModel>(pKey);
            TelebetRollingRequestLstViewModel _vm = ServiceLocator.Current.GetInstance<TelebetRollingRequestLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelbOneTimeViewModel TelbOneTime(string pKey) {
            string _key = Func.Get_RealKey<TelbOneTimeViewModel>(pKey);
            TelbOneTimeViewModel _vm = ServiceLocator.Current.GetInstance<TelbOneTimeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CapitalDepositViewModel CapitalDeposit(string pKey) {
            string _key = Func.Get_RealKey<CapitalDepositViewModel>(pKey);
            CapitalDepositViewModel _vm = ServiceLocator.Current.GetInstance<CapitalDepositViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelbApprovalDtlViewModel TelbApprovalDtl(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(TelbApprovalDtlViewModel));
            TelbApprovalDtlViewModel _vm = ServiceLocator.Current.GetInstance<TelbApprovalDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelbEmptyPageViewModel TelbEmptyPage(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(TelbEmptyPageViewModel));
            TelbEmptyPageViewModel _vm = ServiceLocator.Current.GetInstance<TelbEmptyPageViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustomerChipTranBLstViewModel CustomerChipTranBLst(string pKey) {
            string _key = Func.Get_RealKey<CustomerChipTranBLstViewModel>(pKey);
            CustomerChipTranBLstViewModel _vm = ServiceLocator.Current.GetInstance<CustomerChipTranBLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustomerChipTranBDtlViewModel CustomerChipTranBDtl(string pKey) {
            string _key = Func.Get_RealKey<CustomerChipTranBDtlViewModel>(pKey);
            CustomerChipTranBDtlViewModel _vm = ServiceLocator.Current.GetInstance<CustomerChipTranBDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelbTranLstViewModel TelbTranLst(string pKey) {
            string _key = Func.Get_RealKey<TelbTranLstViewModel>(pKey);
            TelbTranLstViewModel _vm = ServiceLocator.Current.GetInstance<TelbTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupEasybetGameHistViewModel PopupEasybetGameHist(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupEasybetGameHistViewModel>(pKey);
            Popup.PopupEasybetGameHistViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupEasybetGameHistViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupEasyBetGameRollingHistViewModel PopupEasyBetGameRollingHist(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupEasyBetGameRollingHistViewModel>(pKey);
            Popup.PopupEasyBetGameRollingHistViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupEasyBetGameRollingHistViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelbAgentWalletTranDtlViewModel TelbAgentWalletTranDtl(string pKey) {
            string _key = Func.Get_RealKey<TelbAgentWalletTranDtlViewModel>(pKey);
            TelbAgentWalletTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<TelbAgentWalletTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelbAgentWalletTranLstViewModel TelbAgentWalletTranLst(string pKey) {
            string _key = Func.Get_RealKey<TelbAgentWalletTranLstViewModel>(pKey);
            TelbAgentWalletTranLstViewModel _vm = ServiceLocator.Current.GetInstance<TelbAgentWalletTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupTelbWalletTranAmountInfoViewModel PopupTelbWalletTranAmountInfo(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupTelbWalletTranAmountInfoViewModel>(pKey);
            Popup.PopupTelbWalletTranAmountInfoViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupTelbWalletTranAmountInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Popup.PopupTelebetCustLogDtlViewModel>();
            SimpleIoc.Default.Unregister<CustChipTranDtlViewModel>();
            SimpleIoc.Default.Unregister<CustomerTelbDtlViewModel>();
            SimpleIoc.Default.Unregister<CustomerTelbLstViewModel>();
            SimpleIoc.Default.Unregister<PropsChipTranDtlViewModel>();
            SimpleIoc.Default.Unregister<PropsChipTranLstViewModel>();
            SimpleIoc.Default.Unregister<TelebetRollingRequestLstViewModel>();
            SimpleIoc.Default.Unregister<TelbOneTimeViewModel>();
            SimpleIoc.Default.Unregister<CapitalDepositViewModel>();
            SimpleIoc.Default.Unregister<TelbApprovalDtlViewModel>();
            SimpleIoc.Default.Unregister<CustomerChipTranBLstViewModel>();
            SimpleIoc.Default.Unregister<CustomerChipTranBDtlViewModel>();
            SimpleIoc.Default.Unregister<TelbTranLstViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupEasybetGameHistViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupEasyBetGameRollingHistViewModel>();
            SimpleIoc.Default.Unregister<TelbAgentWalletTranDtlViewModel>();
            SimpleIoc.Default.Unregister<TelbAgentWalletTranLstViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupTelbWalletTranAmountInfoViewModel>();

        }

    }
}