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
                SimpleIoc.Default.Register<TelebetWalletTranLstViewModel>();
                SimpleIoc.Default.Register<TelebetWalletTranDtlViewModel>();
                SimpleIoc.Default.Register<TelebetRequestAccountLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelbWalletTranViewModel>();
                SimpleIoc.Default.Register<SCMv3TelbTranLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTelebetAccountImgViewModel>();
                SimpleIoc.Default.Register<SCMv3TelbApprovalDtlViewModel>();
                SimpleIoc.Default.Register<SCMv3TelbApprovalInfoViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelbCageBuyChipViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetTranPlayTypeInfoViewModel>();
                SimpleIoc.Default.Register<SCMv3TelebetAdjustRollingViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetAdjustRollingConfirmViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetTranDtlTransferAllTranViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetGameHistViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TeleBetGameRollingHistViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetTranCheckOutViewModel>();
                SimpleIoc.Default.Register<SCMv3TelebetPropsChipTranLstViewModel>();
                SimpleIoc.Default.Register<SCMv3TelebetPropsChipTranDtlViewModel>();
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
                SimpleIoc.Default.Register<TelebetWalletTranLstViewModel>();
                SimpleIoc.Default.Register<TelebetWalletTranDtlViewModel>();
                SimpleIoc.Default.Register<TelebetRequestAccountLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelbWalletTranViewModel>();
                SimpleIoc.Default.Register<SCMv3TelbTranLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTelebetAccountImgViewModel>();
                SimpleIoc.Default.Register<SCMv3TelbApprovalDtlViewModel>();
                SimpleIoc.Default.Register<SCMv3TelbApprovalInfoViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelbCageBuyChipViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetTranPlayTypeInfoViewModel>();
                SimpleIoc.Default.Register<SCMv3TelebetAdjustRollingViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetAdjustRollingConfirmViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetTranDtlTransferAllTranViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetGameHistViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TeleBetGameRollingHistViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSCMv3TelebetTranCheckOutViewModel>();
                SimpleIoc.Default.Register<SCMv3TelebetPropsChipTranLstViewModel>();
                SimpleIoc.Default.Register<SCMv3TelebetPropsChipTranDtlViewModel>();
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

        public static TelebetWalletTranLstViewModel TelebetWalletTranLst(string pKey) {
            string _key = Func.Get_RealKey<TelebetWalletTranLstViewModel>(pKey);
            TelebetWalletTranLstViewModel _vm = ServiceLocator.Current.GetInstance<TelebetWalletTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelebetWalletTranDtlViewModel TelebetWalletTranDtl(string pKey) {
            string _key = Func.Get_RealKey<TelebetWalletTranDtlViewModel>(pKey);
            TelebetWalletTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<TelebetWalletTranDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TelebetRequestAccountLstViewModel TelebetRequestAccountLst(string pKey) {
            string _key = Func.Get_RealKey<TelebetRequestAccountLstViewModel>(pKey);
            TelebetRequestAccountLstViewModel _vm = ServiceLocator.Current.GetInstance<TelebetRequestAccountLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSCMv3TelbWalletTranViewModel PopupSCMv3TelbWalletTran(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSCMv3TelbWalletTranViewModel>(pKey);
            Popup.PopupSCMv3TelbWalletTranViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSCMv3TelbWalletTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SCMv3TelbTranLstViewModel SCMv3TelbTranLst(string pKey) {
            string _key = Func.Get_RealKey<SCMv3TelbTranLstViewModel>(pKey);
            SCMv3TelbTranLstViewModel _vm = ServiceLocator.Current.GetInstance<SCMv3TelbTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupTelebetAccountImgViewModel PopupTelebetAccountImg(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupTelebetAccountImgViewModel>(pKey);
            Popup.PopupTelebetAccountImgViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupTelebetAccountImgViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SCMv3TelbApprovalDtlViewModel SCMv3TelbApprovalDtl(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(TelbApprovalDtlViewModel));
            SCMv3TelbApprovalDtlViewModel _vm = ServiceLocator.Current.GetInstance<SCMv3TelbApprovalDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SCMv3TelbApprovalInfoViewModel SCMv3TelbApprovalInfo(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(SCMv3TelbApprovalInfoViewModel));
            SCMv3TelbApprovalInfoViewModel _vm = ServiceLocator.Current.GetInstance<SCMv3TelbApprovalInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSCMv3TelbCageBuyChipViewModel PopupSCMv3TelbCageBuyChip(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSCMv3TelbCageBuyChipViewModel>(pKey);
            Popup.PopupSCMv3TelbCageBuyChipViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSCMv3TelbCageBuyChipViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSCMv3TelebetTranPlayTypeInfoViewModel PopupSCMv3TelebetTranPlayTypeInfo(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSCMv3TelebetTranPlayTypeInfoViewModel>(pKey);
            Popup.PopupSCMv3TelebetTranPlayTypeInfoViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSCMv3TelebetTranPlayTypeInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SCMv3TelebetAdjustRollingViewModel SCMv3TelebetAdjustRolling(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(SCMv3TelebetAdjustRollingViewModel));
            SCMv3TelebetAdjustRollingViewModel _vm = ServiceLocator.Current.GetInstance<SCMv3TelebetAdjustRollingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSCMv3TelebetAdjustRollingConfirmViewModel PopupSCMv3TelebetAdjustRollingConfirm(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSCMv3TelebetAdjustRollingConfirmViewModel>(pKey);
            Popup.PopupSCMv3TelebetAdjustRollingConfirmViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSCMv3TelebetAdjustRollingConfirmViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSCMv3TelebetTranDtlTransferAllTranViewModel PopupSCMv3TelebetTranDtlTransferAllTran(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSCMv3TelebetTranDtlTransferAllTranViewModel>(pKey);
            Popup.PopupSCMv3TelebetTranDtlTransferAllTranViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSCMv3TelebetTranDtlTransferAllTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSCMv3TelebetGameHistViewModel PopupSCMv3TelebetGameHist(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSCMv3TelebetGameHistViewModel>(pKey);
            Popup.PopupSCMv3TelebetGameHistViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSCMv3TelebetGameHistViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSCMv3TeleBetGameRollingHistViewModel PopupSCMv3TeleBetGameRollingHist(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSCMv3TeleBetGameRollingHistViewModel>(pKey);
            Popup.PopupSCMv3TeleBetGameRollingHistViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSCMv3TeleBetGameRollingHistViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSCMv3TelebetTranCheckOutViewModel PopupSCMv3TelebetTranCheckOut(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSCMv3TelebetTranCheckOutViewModel>(pKey);
            Popup.PopupSCMv3TelebetTranCheckOutViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSCMv3TelebetTranCheckOutViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SCMv3TelebetPropsChipTranLstViewModel SCMv3TelebetPropsChipTranLst(string pKey) {
            string _key = Func.Get_RealKey<SCMv3TelebetPropsChipTranLstViewModel>(pKey);
            SCMv3TelebetPropsChipTranLstViewModel _vm = ServiceLocator.Current.GetInstance<SCMv3TelebetPropsChipTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

         public static SCMv3TelebetPropsChipTranDtlViewModel SCMv3TelebetPropsChipTranDtl(string pKey) {
            string _key = Func.Get_RealKey<SCMv3TelebetPropsChipTranDtlViewModel>(pKey);
            SCMv3TelebetPropsChipTranDtlViewModel _vm = ServiceLocator.Current.GetInstance<SCMv3TelebetPropsChipTranDtlViewModel>(_key);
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
            SimpleIoc.Default.Unregister<TelebetWalletTranLstViewModel>();
            SimpleIoc.Default.Unregister<TelebetWalletTranDtlViewModel>();
            SimpleIoc.Default.Unregister<TelebetRequestAccountLstViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSCMv3TelbWalletTranViewModel>();
            SimpleIoc.Default.Unregister<SCMv3TelbTranLstViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupTelebetAccountImgViewModel>();
            SimpleIoc.Default.Unregister<SCMv3TelbApprovalDtlViewModel>();
            SimpleIoc.Default.Unregister<SCMv3TelbApprovalInfoViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSCMv3TelbCageBuyChipViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSCMv3TelebetTranPlayTypeInfoViewModel>();
            SimpleIoc.Default.Unregister<SCMv3TelebetAdjustRollingViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSCMv3TelebetAdjustRollingConfirmViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSCMv3TelebetTranDtlTransferAllTranViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSCMv3TelebetGameHistViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSCMv3TeleBetGameRollingHistViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSCMv3TelebetTranCheckOutViewModel>();
            SimpleIoc.Default.Unregister<SCMv3TelebetPropsChipTranLstViewModel>();
            SimpleIoc.Default.Unregister<SCMv3TelebetPropsChipTranDtlViewModel>();
        }

    }
}