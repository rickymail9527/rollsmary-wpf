using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;


namespace RollsMary.Rolling.ViewModel {
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                //will change to design service
                SimpleIoc.Default.Register<Rolling.Service.IRollingRepository, Rolling.Service.RollingRepository>();
                SimpleIoc.Default.Register<BuyChipCurrMthViewModel>();
                SimpleIoc.Default.Register<BuyChipDtlViewModel>();
                SimpleIoc.Default.Register<ChipTranBShiftViewModel>();
                SimpleIoc.Default.Register<CounterBalAuditDtlViewModel>();
                SimpleIoc.Default.Register<CounterBalSettleViewModel>();
                SimpleIoc.Default.Register<CounterBalViewModel>();
                SimpleIoc.Default.Register<CounterRollingViewModel>();
                SimpleIoc.Default.Register<CounterRollOutSideViewModel>();
                SimpleIoc.Default.Register<CustChipTranTBShiftViewModel>();
                SimpleIoc.Default.Register<ForeignItemViewModel>();
                SimpleIoc.Default.Register<OperationCounterBalViewModel>();
                SimpleIoc.Default.Register<RemoteOperationLstViewModel>();
                SimpleIoc.Default.Register<RollingCapitalLstViewModel>();
                SimpleIoc.Default.Register<RollingEditRefNoViewModel>();
                SimpleIoc.Default.Register<RollingViewModel>();
                SimpleIoc.Default.Register<RollTranMgmLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingConfirmViewMode>();
                SimpleIoc.Default.Register<RollTranTBLstViewModel>();
                SimpleIoc.Default.Register<CounterBalRollingAmtViewModel>();
                SimpleIoc.Default.Register<RollingCenterListViewModel>();
                SimpleIoc.Default.Register<RollingCenterDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreExchangeViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCenterChipIViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCenterRtnRollingViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCenterICRViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreExchangeDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingTransferCentreViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRequestRemarkViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreExchangeCurrViewModel>();
                SimpleIoc.Default.Register<PitRequestLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreTipsViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCenterPokerViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreFundProcessingViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreFundProcessingDtlViewModel>();
                SimpleIoc.Default.Register<ProgramManagementCefViewModel>();
                SimpleIoc.Default.Register<ProgramSettingCefViewModel>();
                SimpleIoc.Default.Register<ReferrerCefViewModel>();
                SimpleIoc.Default.Register<ReferrerCommSetCefViewModel>();
                SimpleIoc.Default.Register<ReferrerSettleCefViewModel>();
            } else {
                SimpleIoc.Default.Register<Rolling.Service.IRollingRepository, Rolling.Service.RollingRepository>();
                SimpleIoc.Default.Register<BuyChipCurrMthViewModel>();
                SimpleIoc.Default.Register<BuyChipDtlViewModel>();
                SimpleIoc.Default.Register<ChipTranBShiftViewModel>();
                SimpleIoc.Default.Register<CounterBalAuditDtlViewModel>();
                SimpleIoc.Default.Register<CounterBalSettleViewModel>();
                SimpleIoc.Default.Register<CounterBalViewModel>();
                SimpleIoc.Default.Register<CounterRollingViewModel>();
                SimpleIoc.Default.Register<CounterRollOutSideViewModel>();
                SimpleIoc.Default.Register<CustChipTranTBShiftViewModel>();
                SimpleIoc.Default.Register<ForeignItemViewModel>();
                SimpleIoc.Default.Register<OperationCounterBalViewModel>();
                SimpleIoc.Default.Register<RemoteOperationLstViewModel>();
                SimpleIoc.Default.Register<RollingCapitalLstViewModel>();
                SimpleIoc.Default.Register<RollingEditRefNoViewModel>();
                SimpleIoc.Default.Register<RollingViewModel>();
                SimpleIoc.Default.Register<RollTranMgmLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingConfirmViewMode>();
                SimpleIoc.Default.Register<RollTranTBLstViewModel>();
                SimpleIoc.Default.Register<CounterBalRollingAmtViewModel>();
                SimpleIoc.Default.Register<RollingCenterListViewModel>();
                SimpleIoc.Default.Register<RollingCenterDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreExchangeViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCenterChipIViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCenterRtnRollingViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCenterICRViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreExchangeDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingTransferCentreViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRequestRemarkViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreExchangeCurrViewModel>();
                SimpleIoc.Default.Register<PitRequestLstViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreTipsViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCenterPokerViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreFundProcessingViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRollingCentreFundProcessingDtlViewModel>();
                SimpleIoc.Default.Register<ProgramManagementCefViewModel>();
                SimpleIoc.Default.Register<ProgramSettingCefViewModel>();
                SimpleIoc.Default.Register<ReferrerCefViewModel>();
                SimpleIoc.Default.Register<ReferrerCommSetCefViewModel>();
                SimpleIoc.Default.Register<ReferrerSettleCefViewModel>();
            }


        }

        public static BuyChipCurrMthViewModel BuyChipCurrMth(string pKey) {
            string _key = Func.Get_RealKey<BuyChipCurrMthViewModel>(pKey);
            BuyChipCurrMthViewModel _vm = ServiceLocator.Current.GetInstance<BuyChipCurrMthViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static BuyChipDtlViewModel BuyChipDtl(string pKey) {
            string _key = Func.Get_RealKey<BuyChipDtlViewModel>(pKey);
            BuyChipDtlViewModel _vm = ServiceLocator.Current.GetInstance<BuyChipDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ChipTranBShiftViewModel ChipTranBShift(string pKey) {
            string _key = Func.Get_RealKey<ChipTranBShiftViewModel>(pKey);
            ChipTranBShiftViewModel _vm = ServiceLocator.Current.GetInstance<ChipTranBShiftViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CounterBalAuditDtlViewModel CounterBalAuditDtl(string pKey) {
            string _key = Func.Get_RealKey<CounterBalAuditDtlViewModel>(pKey);
            CounterBalAuditDtlViewModel _vm = ServiceLocator.Current.GetInstance<CounterBalAuditDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CounterBalSettleViewModel CounterBalSettle(string pKey) {
            string _key = Func.Get_RealKey<CounterBalSettleViewModel>(pKey);
            CounterBalSettleViewModel _vm = ServiceLocator.Current.GetInstance<CounterBalSettleViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CounterBalViewModel CounterBal(string pKey) {
            string _key = Func.Get_RealKey<CounterBalViewModel>(pKey);
            CounterBalViewModel _vm = ServiceLocator.Current.GetInstance<CounterBalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CounterRollingViewModel CounterRolling(string pKey) {
            //string _key = Func.Get_RealKey<CounterRollingViewModel>(pKey);
            string _key = Func.Get_OrgTypeKey(typeof(CounterRollingViewModel));
            CounterRollingViewModel _vm = ServiceLocator.Current.GetInstance<CounterRollingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CounterRollOutSideViewModel CounterRollOutSide(string pKey) {
            string _key = Func.Get_RealKey<CounterRollOutSideViewModel>(pKey);
            CounterRollOutSideViewModel _vm = ServiceLocator.Current.GetInstance<CounterRollOutSideViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupRollingCentreExchangeViewModel PopupRollingCentreExchangeView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCentreExchangeViewModel>(pKey);
            Popup.PopupRollingCentreExchangeViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCentreExchangeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRollingCentreExchangeDtlViewModel PopupRollingCentreExchangeDtlView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCentreExchangeDtlViewModel>(pKey);
            Popup.PopupRollingCentreExchangeDtlViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCentreExchangeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        public static Popup.PopupRollingCenterChipIViewModel PopupRollingCenterChipIView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCenterChipIViewModel>(pKey);
            Popup.PopupRollingCenterChipIViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCenterChipIViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRollingCenterRtnRollingViewModel PopupRollingCenterRtnRollingView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCenterRtnRollingViewModel>(pKey);
            Popup.PopupRollingCenterRtnRollingViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCenterRtnRollingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRollingCenterICRViewModel PopupRollingCenterICRView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCenterICRViewModel>(pKey);
            Popup.PopupRollingCenterICRViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCenterICRViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRollingCentreFundProcessingViewModel PopupRollingCentreFundProcessingView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCentreFundProcessingViewModel>(pKey);
            Popup.PopupRollingCentreFundProcessingViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCentreFundProcessingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static Popup.PopupRollingCentreFundProcessingDtlViewModel PopupRollingCentreFundProcessingDtlView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCentreFundProcessingDtlViewModel>(pKey);
            Popup.PopupRollingCentreFundProcessingDtlViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCentreFundProcessingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustChipTranTBShiftViewModel CustChipTranTBShift(string pKey) {
            string _key = Func.Get_RealKey<CustChipTranTBShiftViewModel>(pKey);
            CustChipTranTBShiftViewModel _vm = ServiceLocator.Current.GetInstance<CustChipTranTBShiftViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ForeignItemViewModel ForeignItem(string pKey) {
            string _key = Func.Get_RealKey<ForeignItemViewModel>(pKey);
            ForeignItemViewModel _vm = ServiceLocator.Current.GetInstance<ForeignItemViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static OperationCounterBalViewModel OperationCounterBal(string pKey) {
            string _key = Func.Get_RealKey<OperationCounterBalViewModel>(pKey);
            OperationCounterBalViewModel _vm = ServiceLocator.Current.GetInstance<OperationCounterBalViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RemoteOperationLstViewModel RemoteOperationLst(string pKey) {
            string _key = Func.Get_RealKey<RemoteOperationLstViewModel>(pKey);
            RemoteOperationLstViewModel _vm = ServiceLocator.Current.GetInstance<RemoteOperationLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RollingCapitalLstViewModel RollingCapitalLst(string pKey) {
            string _key = Func.Get_RealKey<RollingCapitalLstViewModel>(pKey);
            RollingCapitalLstViewModel _vm = ServiceLocator.Current.GetInstance<RollingCapitalLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RollingEditRefNoViewModel RollingEditRefNo(string pKey) {
            string _key = Func.Get_RealKey<RollingEditRefNoViewModel>(pKey);
            RollingEditRefNoViewModel _vm = ServiceLocator.Current.GetInstance<RollingEditRefNoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RollingViewModel Rolling(string pKey) {
            string _key = Func.Get_RealKey<RollingViewModel>(pKey);
            RollingViewModel _vm = ServiceLocator.Current.GetInstance<RollingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RollTranMgmLstViewModel RollTranMgmLst(string pKey) {
            string _key = Func.Get_RealKey<RollTranMgmLstViewModel>(pKey);
            RollTranMgmLstViewModel _vm = ServiceLocator.Current.GetInstance<RollTranMgmLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupRollingConfirmViewMode PopupRollingConfirm(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingConfirmViewMode>(pKey);
            Popup.PopupRollingConfirmViewMode _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingConfirmViewMode>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RollTranTBLstViewModel RollTranTBLst(string pKey) {
            string _key = Func.Get_RealKey<RollTranTBLstViewModel>(pKey);
            RollTranTBLstViewModel _vm = ServiceLocator.Current.GetInstance<RollTranTBLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CounterBalRollingAmtViewModel CounterBalRollingAmt(string pKey) {
            string _key = Func.Get_RealKey<CounterBalRollingAmtViewModel>(pKey);
            CounterBalRollingAmtViewModel _vm = ServiceLocator.Current.GetInstance<CounterBalRollingAmtViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RollingCenterListViewModel RollingCenterList(string pKey) {
            string _key = Func.Get_RealKey<RollingCenterListViewModel>(pKey);
            RollingCenterListViewModel _vm = ServiceLocator.Current.GetInstance<RollingCenterListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static RollingCenterDtlViewModel RollingCenterDtl(string pKey) {
            string _key = Func.Get_RealKey<RollingCenterDtlViewModel>(pKey);
            RollingCenterDtlViewModel _vm = ServiceLocator.Current.GetInstance<RollingCenterDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRollingTransferCentreViewModel PopupRollingTransferCentre(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingTransferCentreViewModel>(pKey);
            Popup.PopupRollingTransferCentreViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingTransferCentreViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PitRequestLstViewModel PitRequestLst(string pKey) {
            string _key = Func.Get_RealKey<PitRequestLstViewModel>(pKey);
            PitRequestLstViewModel _vm = ServiceLocator.Current.GetInstance<PitRequestLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRequestRemarkViewModel PopupRequestRemark(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRequestRemarkViewModel>(pKey);
            Popup.PopupRequestRemarkViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRequestRemarkViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRollingCentreTipsViewModel PopupRollingCentreTips(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCentreTipsViewModel>(pKey);
            Popup.PopupRollingCentreTipsViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCentreTipsViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRollingCentreExchangeCurrViewModel PopupRollingCentreExchangeCurr(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCentreExchangeCurrViewModel>(pKey);
            Popup.PopupRollingCentreExchangeCurrViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCentreExchangeCurrViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRollingCenterPokerViewModel PopupRollingCenterPokerView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRollingCenterPokerViewModel>(pKey);
            Popup.PopupRollingCenterPokerViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRollingCenterPokerViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ProgramManagementCefViewModel ProgramManagementCef(string pKey) {
            string _key = Func.Get_RealKey<ProgramManagementCefViewModel>(pKey);
            ProgramManagementCefViewModel _vm = ServiceLocator.Current.GetInstance<ProgramManagementCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ProgramSettingCefViewModel ProgramSettingCef(string pKey) {
            string _key = Func.Get_RealKey<ProgramManagementCefViewModel>(pKey);
            ProgramSettingCefViewModel _vm = ServiceLocator.Current.GetInstance<ProgramSettingCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ReferrerCefViewModel ReferrerCef(string pKey) {
            string _key = Func.Get_RealKey<ReferrerCefViewModel>(pKey);
            ReferrerCefViewModel _vm = ServiceLocator.Current.GetInstance<ReferrerCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ReferrerCommSetCefViewModel ReferrerCommSetCef(string pKey) {
            string _key = Func.Get_RealKey<ReferrerCommSetCefViewModel>(pKey);
            ReferrerCommSetCefViewModel _vm = ServiceLocator.Current.GetInstance<ReferrerCommSetCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ReferrerSettleCefViewModel ReferrerSettleCef(string pKey) {
            string _key = Func.Get_RealKey<ReferrerSettleCefViewModel>(pKey);
            ReferrerSettleCefViewModel _vm = ServiceLocator.Current.GetInstance<ReferrerSettleCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Rolling.Service.IRollingRepository>();
            SimpleIoc.Default.Unregister<BuyChipCurrMthViewModel>();
            SimpleIoc.Default.Unregister<BuyChipDtlViewModel>();
            SimpleIoc.Default.Unregister<ChipTranBShiftViewModel>();
            SimpleIoc.Default.Unregister<CounterBalAuditDtlViewModel>();
            SimpleIoc.Default.Unregister<CounterBalSettleViewModel>();
            SimpleIoc.Default.Unregister<CounterBalViewModel>();
            SimpleIoc.Default.Unregister<CounterRollingViewModel>();
            SimpleIoc.Default.Unregister<CounterRollOutSideViewModel>();
            SimpleIoc.Default.Unregister<CustChipTranTBShiftViewModel>();
            SimpleIoc.Default.Unregister<ForeignItemViewModel>();
            SimpleIoc.Default.Unregister<OperationCounterBalViewModel>();
            SimpleIoc.Default.Unregister<RemoteOperationLstViewModel>();
            SimpleIoc.Default.Unregister<RollingCapitalLstViewModel>();
            SimpleIoc.Default.Unregister<RollingEditRefNoViewModel>();
            SimpleIoc.Default.Unregister<RollingViewModel>();
            SimpleIoc.Default.Unregister<RollTranMgmLstViewModel>();
            SimpleIoc.Default.Unregister<PitRequestLstViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingConfirmViewMode>();
            SimpleIoc.Default.Unregister<RollTranTBLstViewModel>();
            SimpleIoc.Default.Unregister<CounterBalRollingAmtViewModel>();
            SimpleIoc.Default.Unregister<RollingCenterListViewModel>();
            SimpleIoc.Default.Unregister<RollingCenterDtlViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCentreExchangeViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCenterChipIViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCenterRtnRollingViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCenterICRViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCentreExchangeDtlViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingTransferCentreViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRequestRemarkViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCentreExchangeCurrViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCentreTipsViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCenterPokerViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCentreFundProcessingViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRollingCentreFundProcessingDtlViewModel>();
            SimpleIoc.Default.Unregister<ProgramManagementCefViewModel>();
            SimpleIoc.Default.Unregister<ProgramSettingCefViewModel>();
            SimpleIoc.Default.Unregister<ReferrerCefViewModel>();
            SimpleIoc.Default.Unregister<ReferrerCommSetCefViewModel>();
            SimpleIoc.Default.Unregister<ReferrerSettleCefViewModel>();
        }
    }
}
