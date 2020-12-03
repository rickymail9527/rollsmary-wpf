using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Marketing.ViewModel.Popup;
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
                SimpleIoc.Default.Register<TripLstViewModel>();
                SimpleIoc.Default.Register<TripDtlViewModel>();
                SimpleIoc.Default.Register<TripDtlRelateViewModel>();
                SimpleIoc.Default.Register<AccountDataAnalysisViewModel>();
                SimpleIoc.Default.Register<AccountDataAnalysisV2ViewModel>();
                SimpleIoc.Default.Register<MDAgentFollowMovementViewModel>();
                SimpleIoc.Default.Register<MDAgentFollowMovementDtlViewModel>();
                SimpleIoc.Default.Register<MDAgentFollowPreviewViewModel>();
                SimpleIoc.Default.Register<TeamAnalysisViewModel>();
                SimpleIoc.Default.Register<RoleTargetLstViewModel>();
                SimpleIoc.Default.Register<RoleTargetDtlViewModel>();
                SimpleIoc.Default.Register<CRMContactTranLstViewModel>();
                SimpleIoc.Default.Register<MDAgentInfoViewModel>();
                SimpleIoc.Default.Register<MDAgentInfoDtlViewModel>();
                SimpleIoc.Default.Register<ReturnMCommisionSettingViewModel>();
                SimpleIoc.Default.Register<KPIReturnMCommisionSettingViewModel>();
                SimpleIoc.Default.Register<ReturnMCommisionSettingUsrViewModel>();
                SimpleIoc.Default.Register<AgentAppointDinnerViewModel>();
                SimpleIoc.Default.Register<MDVIPAgentFollowActionViewModel>();
                SimpleIoc.Default.Register<MDVIPAgentFollowActionDtlViewModel>();
                SimpleIoc.Default.Register<MemAgentFollowMovementViewModel>();
                SimpleIoc.Default.Register<MemAgentFollowMovementDtlViewModel>();
                SimpleIoc.Default.Register<KPICommSetLstViewModel>();
                SimpleIoc.Default.Register<KPICommSetDtlViewModel>();
                SimpleIoc.Default.Register<KPIRoleCommissionSettingViewModel>();
                SimpleIoc.Default.Register<KPITeamTargetSettingViewModel>();
                SimpleIoc.Default.Register<KPITeamTargetSettingDtlViewModel>();
                SimpleIoc.Default.Register<GiftLstViewModel>();
                SimpleIoc.Default.Register<MDPeriodFollowViewModel>();
                SimpleIoc.Default.Register<PopUpMDAgentCompInfoViewModel>();
                SimpleIoc.Default.Register<PopUpMDAgentOtherInfoViewModel>();
                SimpleIoc.Default.Register<PopUpMDAgentInfoDtlCefViewModel>();
                SimpleIoc.Default.Register<MDAgentTypeApproveViewModel>();
                SimpleIoc.Default.Register<PreferenceProfileViewModel>();
                SimpleIoc.Default.Register<PreferenceChangeLogViewModel>();
                SimpleIoc.Default.Register<MemGiftTranLstViewModel>();
                SimpleIoc.Default.Register<MemGiftTicketLstViewModel>();
                SimpleIoc.Default.Register<MemGiftTicketSetViewModel>();
                SimpleIoc.Default.Register<MemGiftTicketUserRoleLstViewModel>();
                SimpleIoc.Default.Register<MemGiftDepTranLstViewModel>();
                SimpleIoc.Default.Register<MemGiftFreezeTranLstViewModel>();
            } else {
                //SimpleIoc.Default.Register<MarketingDtlV2ViewModel>();
                SimpleIoc.Default.Register<Service.IMarketingRepository, Service.MarketingRepository>();

                SimpleIoc.Default.Register<MonthlyReportViewModel>();
                SimpleIoc.Default.Register<MDWinLossViewModel>();
                SimpleIoc.Default.Register<AgentMDLstViewModel>();
                SimpleIoc.Default.Register<TripLstViewModel>();
                SimpleIoc.Default.Register<TripDtlViewModel>();
                SimpleIoc.Default.Register<TripDtlRelateViewModel>();
                SimpleIoc.Default.Register<AccountDataAnalysisViewModel>();
                SimpleIoc.Default.Register<AccountDataAnalysisV2ViewModel>();
                SimpleIoc.Default.Register<MDAgentFollowMovementViewModel>();
                SimpleIoc.Default.Register<MDAgentFollowMovementDtlViewModel>();
                SimpleIoc.Default.Register<MDAgentFollowPreviewViewModel>();
                SimpleIoc.Default.Register<TeamAnalysisViewModel>();
                SimpleIoc.Default.Register<RoleTargetLstViewModel>();
                SimpleIoc.Default.Register<RoleTargetDtlViewModel>();
                SimpleIoc.Default.Register<CRMContactTranLstViewModel>();
                SimpleIoc.Default.Register<MDAgentInfoViewModel>();
                SimpleIoc.Default.Register<MDAgentInfoDtlViewModel>();
                SimpleIoc.Default.Register<ReturnMCommisionSettingViewModel>();
                SimpleIoc.Default.Register<KPIReturnMCommisionSettingViewModel>();
                SimpleIoc.Default.Register<ReturnMCommisionSettingUsrViewModel>();
                SimpleIoc.Default.Register<AgentAppointDinnerViewModel>();
                SimpleIoc.Default.Register<MDVIPAgentFollowActionViewModel>();
                SimpleIoc.Default.Register<MDVIPAgentFollowActionDtlViewModel>();
                SimpleIoc.Default.Register<MemAgentFollowMovementViewModel>();
                SimpleIoc.Default.Register<MemAgentFollowMovementDtlViewModel>();
                SimpleIoc.Default.Register<KPICommSetLstViewModel>();
                SimpleIoc.Default.Register<KPICommSetDtlViewModel>();
                SimpleIoc.Default.Register<KPIRoleCommissionSettingViewModel>();
                SimpleIoc.Default.Register<KPITeamTargetSettingViewModel>();
                SimpleIoc.Default.Register<KPITeamTargetSettingDtlViewModel>();
                SimpleIoc.Default.Register<GiftLstViewModel>();
                SimpleIoc.Default.Register<MDPeriodFollowViewModel>();
                SimpleIoc.Default.Register<PopUpMDAgentCompInfoViewModel>();
                SimpleIoc.Default.Register<PopUpMDAgentOtherInfoViewModel>();
                SimpleIoc.Default.Register<PopUpMDAgentInfoDtlCefViewModel>();
                SimpleIoc.Default.Register<MDAgentTypeApproveViewModel>();
                SimpleIoc.Default.Register<PreferenceProfileViewModel>();
                SimpleIoc.Default.Register<PreferenceChangeLogViewModel>();
                SimpleIoc.Default.Register<MemGiftTranLstViewModel>();
                SimpleIoc.Default.Register<MemGiftTicketLstViewModel>();
                SimpleIoc.Default.Register<MemGiftTicketSetViewModel>();
                SimpleIoc.Default.Register<MemGiftTicketUserRoleLstViewModel>();
                SimpleIoc.Default.Register<MemGiftDepTranLstViewModel>();
                SimpleIoc.Default.Register<MemGiftFreezeTranLstViewModel>();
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

        public static TripLstViewModel TripLstView(string pKey) {
            string _key = Func.Get_RealKey<TripLstViewModel>(pKey);
            TripLstViewModel _vm = ServiceLocator.Current.GetInstance<TripLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TripDtlViewModel TripDtlView(string pKey) {
            string _key = Func.Get_RealKey<TripDtlViewModel>(pKey);
            TripDtlViewModel _vm = ServiceLocator.Current.GetInstance<TripDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static TripDtlRelateViewModel TripDtlRelateView(string pKey) {
            string _key = Func.Get_RealKey<TripDtlRelateViewModel>(pKey);
            TripDtlRelateViewModel _vm = ServiceLocator.Current.GetInstance<TripDtlRelateViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AccountDataAnalysisViewModel AccountDataAnalysisView(string pKey) {
            string _key = Func.Get_RealKey<AccountDataAnalysisViewModel>(pKey);
            AccountDataAnalysisViewModel _vm = ServiceLocator.Current.GetInstance<AccountDataAnalysisViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AccountDataAnalysisV2ViewModel AccountDataAnalysisV2View(string pKey) {
            string _key = Func.Get_RealKey<AccountDataAnalysisV2ViewModel>(pKey);
            AccountDataAnalysisV2ViewModel _vm = ServiceLocator.Current.GetInstance<AccountDataAnalysisV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MDAgentFollowMovementViewModel MDAgentFollowMovementView(string pKey) {
            string _key = Func.Get_RealKey<MDAgentFollowMovementViewModel>(pKey);
            MDAgentFollowMovementViewModel _vm = ServiceLocator.Current.GetInstance<MDAgentFollowMovementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MDAgentFollowMovementDtlViewModel MDAgentFollowMovementDtlView(string pKey) {
            string _key = Func.Get_RealKey<MDAgentFollowMovementDtlViewModel>(pKey);
            MDAgentFollowMovementDtlViewModel _vm = ServiceLocator.Current.GetInstance<MDAgentFollowMovementDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MDVIPAgentFollowActionViewModel MDVIPAgentFollowActionView(string pKey) {
            string _key = Func.Get_RealKey<MDVIPAgentFollowActionViewModel>(pKey);
            MDVIPAgentFollowActionViewModel _vm = ServiceLocator.Current.GetInstance<MDVIPAgentFollowActionViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static MDVIPAgentFollowActionDtlViewModel MDVIPAgentFollowActionDtlView(string pKey) {
            string _key = Func.Get_RealKey<MDVIPAgentFollowActionDtlViewModel>(pKey);
            MDVIPAgentFollowActionDtlViewModel _vm = ServiceLocator.Current.GetInstance<MDVIPAgentFollowActionDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static MemAgentFollowMovementViewModel MemAgentFollowMovementView(string pKey) {
            string _key = Func.Get_RealKey<MemAgentFollowMovementViewModel>(pKey);
            MemAgentFollowMovementViewModel _vm = ServiceLocator.Current.GetInstance<MemAgentFollowMovementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static MemAgentFollowMovementDtlViewModel MemAgentFollowMovementDtlView(string pKey) {
            string _key = Func.Get_RealKey<MemAgentFollowMovementDtlViewModel>(pKey);
            MemAgentFollowMovementDtlViewModel _vm = ServiceLocator.Current.GetInstance<MemAgentFollowMovementDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MDAgentInfoViewModel MDAgentInfoView(string pKey) {
            string _key = Func.Get_RealKey<MDAgentInfoViewModel>(pKey);
            MDAgentInfoViewModel _vm = ServiceLocator.Current.GetInstance<MDAgentInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MDAgentInfoDtlViewModel MDAgentInfoDtlView(string pKey) {
            string _key = Func.Get_RealKey<MDAgentInfoDtlViewModel>(pKey);
            MDAgentInfoDtlViewModel _vm = ServiceLocator.Current.GetInstance<MDAgentInfoDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }




        public static MDAgentFollowPreviewViewModel MDAgentFollowPreviewView(string pKey) {
            string _key = Func.Get_RealKey<MDAgentFollowPreviewViewModel>(pKey);
            MDAgentFollowPreviewViewModel _vm = ServiceLocator.Current.GetInstance<MDAgentFollowPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TeamAnalysisViewModel TeamAnalysisView(string pKey) {
            string _key = Func.Get_RealKey<TeamAnalysisViewModel>(pKey);
            TeamAnalysisViewModel _vm = ServiceLocator.Current.GetInstance<TeamAnalysisViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RoleTargetLstViewModel RoleTargetLstView(string pKey) {
            string _key = Func.Get_RealKey<RoleTargetLstViewModel>(pKey);
            RoleTargetLstViewModel _vm = ServiceLocator.Current.GetInstance<RoleTargetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RoleTargetDtlViewModel RoleTargetDtlView(string pKey) {
            string _key = Func.Get_RealKey<RoleTargetDtlViewModel>(pKey);
            RoleTargetDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoleTargetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CRMContactTranLstViewModel CRMContactTranLstView(string pKey) {
            string _key = Func.Get_RealKey<CRMContactTranLstViewModel>(pKey);
            CRMContactTranLstViewModel _vm = ServiceLocator.Current.GetInstance<CRMContactTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ReturnMCommisionSettingViewModel ReturnMCommisionSettingView(string pKey) {
            string _key = Func.Get_RealKey<ReturnMCommisionSettingViewModel>(pKey);
            ReturnMCommisionSettingViewModel _vm = ServiceLocator.Current.GetInstance<ReturnMCommisionSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static KPIReturnMCommisionSettingViewModel KPIReturnMCommisionSettingView(string pKey) {
            string _key = Func.Get_RealKey<KPIReturnMCommisionSettingViewModel>(pKey);
            KPIReturnMCommisionSettingViewModel _vm = ServiceLocator.Current.GetInstance<KPIReturnMCommisionSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ReturnMCommisionSettingUsrViewModel ReturnMCommisionSettingUsrView(string pKey) {
            string _key = Func.Get_RealKey<ReturnMCommisionSettingUsrViewModel>(pKey);
            ReturnMCommisionSettingUsrViewModel _vm = ServiceLocator.Current.GetInstance<ReturnMCommisionSettingUsrViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentAppointDinnerViewModel AgentAppointDinnerView(string pKey) {
            string _key = Func.Get_RealKey<AgentAppointDinnerViewModel>(pKey);
            AgentAppointDinnerViewModel _vm = ServiceLocator.Current.GetInstance<AgentAppointDinnerViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static KPICommSetLstViewModel KPICommSetLstView(string pKey) {
            string _key = Func.Get_RealKey<KPICommSetLstViewModel>(pKey);
            KPICommSetLstViewModel _vm = ServiceLocator.Current.GetInstance<KPICommSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static KPICommSetDtlViewModel KPICommSetDtlView(string pKey) {
            string _key = Func.Get_RealKey<KPICommSetDtlViewModel>(pKey);
            KPICommSetDtlViewModel _vm = ServiceLocator.Current.GetInstance<KPICommSetDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static KPIRoleCommissionSettingViewModel KPIRoleCommissionSettingView(string pKey) {
            string _key = Func.Get_RealKey<KPIRoleCommissionSettingViewModel>(pKey);
            KPIRoleCommissionSettingViewModel _vm = ServiceLocator.Current.GetInstance<KPIRoleCommissionSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static KPITeamTargetSettingDtlViewModel KPITeamTargetSettingDtlView(string pKey) {
            string _key = Func.Get_RealKey<KPITeamTargetSettingDtlViewModel>(pKey);
            KPITeamTargetSettingDtlViewModel _vm = ServiceLocator.Current.GetInstance<KPITeamTargetSettingDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static KPITeamTargetSettingViewModel KPITeamTargetSettingView(string pKey) {
            string _key = Func.Get_RealKey<KPITeamTargetSettingViewModel>(pKey);
            KPITeamTargetSettingViewModel _vm = ServiceLocator.Current.GetInstance<KPITeamTargetSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static GiftLstViewModel GiftLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<GiftLstViewModel>(pKey);
            GiftLstViewModel _vm = ServiceLocator.Current.GetInstance<GiftLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MDPeriodFollowViewModel MDPeriodFollowView(string pKey) {
            string _key = Func.Get_RealKey<MDPeriodFollowViewModel>(pKey);
            MDPeriodFollowViewModel _vm = ServiceLocator.Current.GetInstance<MDPeriodFollowViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopUpMDAgentCompInfoViewModel PopUpMDAgentCompInfoView(string pKey) {
            string _key = Func.Get_RealKey<PopUpMDAgentCompInfoViewModel>(pKey);
            PopUpMDAgentCompInfoViewModel _vm = ServiceLocator.Current.GetInstance<PopUpMDAgentCompInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopUpMDAgentOtherInfoViewModel PopUpMDAgentOtherInfoView(string pKey) {
            string _key = Func.Get_RealKey<PopUpMDAgentOtherInfoViewModel>(pKey);
            PopUpMDAgentOtherInfoViewModel _vm = ServiceLocator.Current.GetInstance<PopUpMDAgentOtherInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PopUpMDAgentInfoDtlCefViewModel PopUpMDAgentInfoDtlCefView(string pKey) {
            string _key = Func.Get_RealKey<PopUpMDAgentInfoDtlCefViewModel>(pKey);
            PopUpMDAgentInfoDtlCefViewModel _vm = ServiceLocator.Current.GetInstance<PopUpMDAgentInfoDtlCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MDAgentTypeApproveViewModel MDAgentTypeApproveView(string pKey) {
            string _key = Func.Get_RealKey<MDAgentTypeApproveViewModel>(pKey);
            MDAgentTypeApproveViewModel _vm = ServiceLocator.Current.GetInstance<MDAgentTypeApproveViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PreferenceProfileViewModel PreferenceProfileView(string pKey) {
            string _key = Func.Get_RealKey<PreferenceProfileViewModel>(pKey);
            PreferenceProfileViewModel _vm = ServiceLocator.Current.GetInstance<PreferenceProfileViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PreferenceChangeLogViewModel PreferenceChangeLogView(string pKey) {
            string _key = Func.Get_RealKey<PreferenceChangeLogViewModel>(pKey);
            PreferenceChangeLogViewModel _vm = ServiceLocator.Current.GetInstance<PreferenceChangeLogViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MemGiftTranLstViewModel MemGiftTranLstView(string pKey) {
            string _key = Func.Get_RealKey<MemGiftTranLstViewModel>(pKey);
            MemGiftTranLstViewModel _vm = ServiceLocator.Current.GetInstance<MemGiftTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MemGiftTicketLstViewModel MemGiftTicketLstView(string pKey) {
            string _key = Func.Get_RealKey<MemGiftTranLstViewModel>(pKey);
            MemGiftTicketLstViewModel _vm = ServiceLocator.Current.GetInstance<MemGiftTicketLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MemGiftTicketSetViewModel MemGiftTicketSetView(string pKey) {
            string _key = Func.Get_RealKey<MemGiftTicketSetViewModel>(pKey);
            MemGiftTicketSetViewModel _vm = ServiceLocator.Current.GetInstance<MemGiftTicketSetViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MemGiftTicketUserRoleLstViewModel MemGiftTicketUserRoleLstView(string pKey) {
            string _key = Func.Get_RealKey<MemGiftTicketUserRoleLstViewModel>(pKey);
            MemGiftTicketUserRoleLstViewModel _vm = ServiceLocator.Current.GetInstance<MemGiftTicketUserRoleLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MemGiftDepTranLstViewModel MemGiftDepTranLstView(string pKey) {
            string _key = Func.Get_RealKey<MemGiftDepTranLstViewModel>(pKey);
            MemGiftDepTranLstViewModel _vm = ServiceLocator.Current.GetInstance<MemGiftDepTranLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static MemGiftFreezeTranLstViewModel MemGiftFreezeTranLstView(string pKey) {
            string _key = Func.Get_RealKey<MemGiftFreezeTranLstViewModel>(pKey);
            MemGiftFreezeTranLstViewModel _vm = ServiceLocator.Current.GetInstance<MemGiftFreezeTranLstViewModel>(_key);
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
            SimpleIoc.Default.Unregister<TripLstViewModel>();
            SimpleIoc.Default.Unregister<TripDtlViewModel>();
            SimpleIoc.Default.Unregister<TripDtlRelateViewModel>();
            SimpleIoc.Default.Unregister<AccountDataAnalysisViewModel>();
            SimpleIoc.Default.Unregister<AccountDataAnalysisV2ViewModel>();
            SimpleIoc.Default.Unregister<MDAgentFollowMovementViewModel>();
            SimpleIoc.Default.Unregister<MDAgentFollowMovementDtlViewModel>();
            SimpleIoc.Default.Unregister<MDAgentFollowPreviewViewModel>();
            SimpleIoc.Default.Unregister<TeamAnalysisViewModel>();
            SimpleIoc.Default.Unregister<RoleTargetLstViewModel>();
            SimpleIoc.Default.Unregister<RoleTargetDtlViewModel>();
            SimpleIoc.Default.Unregister<CRMContactTranLstViewModel>();
            SimpleIoc.Default.Unregister<MDAgentInfoViewModel>();
            SimpleIoc.Default.Unregister<MDAgentInfoDtlViewModel>();
            SimpleIoc.Default.Unregister<ReturnMCommisionSettingViewModel>();
            SimpleIoc.Default.Unregister<KPIReturnMCommisionSettingViewModel>();
            SimpleIoc.Default.Unregister<AgentAppointDinnerViewModel>();
            SimpleIoc.Default.Unregister<MDVIPAgentFollowActionViewModel>();
            SimpleIoc.Default.Unregister<MDVIPAgentFollowActionDtlViewModel>();
            SimpleIoc.Default.Unregister<MemAgentFollowMovementViewModel>();
            SimpleIoc.Default.Unregister<MemAgentFollowMovementDtlViewModel>();
            SimpleIoc.Default.Unregister<KPICommSetLstViewModel>();
            SimpleIoc.Default.Unregister<KPICommSetDtlViewModel>();
            SimpleIoc.Default.Unregister<KPIRoleCommissionSettingViewModel>();
            SimpleIoc.Default.Unregister<KPITeamTargetSettingViewModel>();
            SimpleIoc.Default.Unregister<KPITeamTargetSettingDtlViewModel>();
            SimpleIoc.Default.Unregister<GiftLstViewModel>();
            SimpleIoc.Default.Unregister<MDPeriodFollowViewModel>();
            SimpleIoc.Default.Unregister<PopUpMDAgentCompInfoViewModel>();
            SimpleIoc.Default.Unregister<PopUpMDAgentOtherInfoViewModel>();
            SimpleIoc.Default.Unregister<PopUpMDAgentInfoDtlCefViewModel>();
            SimpleIoc.Default.Unregister<MDAgentTypeApproveViewModel>();
            SimpleIoc.Default.Unregister<PreferenceProfileViewModel>();
            SimpleIoc.Default.Unregister<PreferenceChangeLogViewModel>();
            SimpleIoc.Default.Unregister<MemGiftTranLstViewModel>();
            SimpleIoc.Default.Unregister<MemGiftTicketLstViewModel>();
            SimpleIoc.Default.Unregister<MemGiftTicketSetViewModel>();
            SimpleIoc.Default.Unregister<MemGiftTicketUserRoleLstViewModel>();
            SimpleIoc.Default.Unregister<MemGiftDepTranLstViewModel>();
            SimpleIoc.Default.Unregister<MemGiftFreezeTranLstViewModel>();
        }
    }
}
