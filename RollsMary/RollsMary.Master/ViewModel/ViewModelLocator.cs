using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.Master.ViewModel {
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                //will change to design service
                SimpleIoc.Default.Register<Master.Service.IMasterRepository, Master.Service.MasterRepository>();
                SimpleIoc.Default.Register<AgentCategoryDtlViewModel>();
                SimpleIoc.Default.Register<AgentCategoryLstViewModel>();
                SimpleIoc.Default.Register<CompanyDtlViewModel>();
                SimpleIoc.Default.Register<CompanyLstViewModel>();
                SimpleIoc.Default.Register<CurrencyRateDtlViewModel>();
                SimpleIoc.Default.Register<CurrencyRateLstViewModel>();
                SimpleIoc.Default.Register<DeviceDtlViewModel>();
                SimpleIoc.Default.Register<DeviceLstViewModel>();
                SimpleIoc.Default.Register<InterestRateDtlViewModel>();
                SimpleIoc.Default.Register<InterestRateLstViewModel>();
                SimpleIoc.Default.Register<RoleDtlViewModel>();
                SimpleIoc.Default.Register<RoleLstViewModel>();
                SimpleIoc.Default.Register<ShiftAuthDtlViewModel>();
                SimpleIoc.Default.Register<ShiftAuthLstViewModel>();
                SimpleIoc.Default.Register<UsrDtlViewModel>();
                SimpleIoc.Default.Register<UsrLstViewModel>();
                SimpleIoc.Default.Register<RoleFunctionItemViewModel>();
                SimpleIoc.Default.Register<RoleActionItemViewModel>();
                SimpleIoc.Default.Register<AuthorSourceViewModel>();
                SimpleIoc.Default.Register<MonitorPhotoLstViewModel>();
                SimpleIoc.Default.Register<MonitorPhotoDtlViewModel>();
                SimpleIoc.Default.Register<SysTableLstViewModel>();
                SimpleIoc.Default.Register<SysSMSLstViewModel>();
                SimpleIoc.Default.Register<SysSMSEditViewModel>();
                SimpleIoc.Default.Register<DepartmentDtlViewModel>();
                SimpleIoc.Default.Register<DepartmentLstViewModel>();
                SimpleIoc.Default.Register<ShiftUserDtlViewModel>();
                SimpleIoc.Default.Register<ShiftUserLstViewModel>();
                SimpleIoc.Default.Register<CompWinLossCompDtlViewModel>();
                SimpleIoc.Default.Register<CompWinLossCompLstViewModel>();
                SimpleIoc.Default.Register<TeamMemberDtlViewModel>();
                SimpleIoc.Default.Register<TeamMemberLstViewModel>();
                SimpleIoc.Default.Register<GiftLstViewModel>();
                SimpleIoc.Default.Register<TeamTargetSettingViewModel>();
                SimpleIoc.Default.Register<SpecialSMSLstViewModel>();
                SimpleIoc.Default.Register<SpecialSMSEditViewModel>();
                SimpleIoc.Default.Register<SpecialSMSWorkLstViewModel>();
                SimpleIoc.Default.Register<CompanyPublicIPViewModel>();
                SimpleIoc.Default.Register<TeamMemberByUsrDtlViewModel>();
                SimpleIoc.Default.Register<TeamMemberByUsrLstViewModel>();
                SimpleIoc.Default.Register<SpecialAgentCategoryLstViewModel>();
                SimpleIoc.Default.Register<SpecialAgentCategoryDtlViewModel>();
                SimpleIoc.Default.Register<SpecialDiscountAgentCategoryLstViewModel>();
                SimpleIoc.Default.Register<SpecialDiscountAgentCategoryDtlViewModel>();

                SimpleIoc.Default.Register<CompanyDtlCompanyCoverageViewModel>();

                SimpleIoc.Default.Register<CurrencyRateLstBatchViewModel>();
                SimpleIoc.Default.Register<CompanyGPSViewModel>();

                SimpleIoc.Default.Register<SMSRecoveryLstViewModel>();
                SimpleIoc.Default.Register<RollingCentreSpecialSetLstViewModel>();
                SimpleIoc.Default.Register<SysSupportToolsViewModel>();
                SimpleIoc.Default.Register<InActiveAgentWhiteListDtlViewModel>();
                SimpleIoc.Default.Register<InActiveAgentWhiteListLstViewModel>();

                SimpleIoc.Default.Register<EditableLookUpItemLstViewModel>();
                SimpleIoc.Default.Register<EditableLookUpItemDtlViewModel>();
                SimpleIoc.Default.Register<PreferenceSettingViewModel>();
				SimpleIoc.Default.Register<EditableLookUpItemLstCefViewModel>();
            } else {
                SimpleIoc.Default.Register<Master.Service.IMasterRepository, Master.Service.MasterRepository>();
                SimpleIoc.Default.Register<AgentCategoryDtlViewModel>();
                SimpleIoc.Default.Register<AgentCategoryLstViewModel>();
                SimpleIoc.Default.Register<CompanyDtlViewModel>();
                SimpleIoc.Default.Register<CompanyLstViewModel>();
                SimpleIoc.Default.Register<CurrencyRateDtlViewModel>();
                SimpleIoc.Default.Register<CurrencyRateLstViewModel>();
                SimpleIoc.Default.Register<DeviceDtlViewModel>();
                SimpleIoc.Default.Register<DeviceLstViewModel>();
                SimpleIoc.Default.Register<InterestRateDtlViewModel>();
                SimpleIoc.Default.Register<InterestRateLstViewModel>();
                SimpleIoc.Default.Register<RoleDtlViewModel>();
                SimpleIoc.Default.Register<RoleLstViewModel>();
                SimpleIoc.Default.Register<ShiftAuthDtlViewModel>();
                SimpleIoc.Default.Register<ShiftAuthLstViewModel>();
                SimpleIoc.Default.Register<UsrDtlViewModel>();
                SimpleIoc.Default.Register<UsrLstViewModel>();
                SimpleIoc.Default.Register<RoleFunctionItemViewModel>();
                SimpleIoc.Default.Register<RoleActionItemViewModel>();
                SimpleIoc.Default.Register<AuthorSourceViewModel>();
                SimpleIoc.Default.Register<MonitorPhotoLstViewModel>();
                SimpleIoc.Default.Register<MonitorPhotoDtlViewModel>();
                SimpleIoc.Default.Register<SysTableLstViewModel>();
                SimpleIoc.Default.Register<SysSMSLstViewModel>();
                SimpleIoc.Default.Register<SysSMSEditViewModel>();
                SimpleIoc.Default.Register<DepartmentDtlViewModel>();
                SimpleIoc.Default.Register<DepartmentLstViewModel>();
                SimpleIoc.Default.Register<ShiftUserDtlViewModel>();
                SimpleIoc.Default.Register<ShiftUserLstViewModel>();
                SimpleIoc.Default.Register<CompWinLossCompDtlViewModel>();
                SimpleIoc.Default.Register<CompWinLossCompLstViewModel>();
                SimpleIoc.Default.Register<TeamMemberDtlViewModel>();
                SimpleIoc.Default.Register<TeamMemberLstViewModel>();
                SimpleIoc.Default.Register<GiftLstViewModel>();
                SimpleIoc.Default.Register<TeamTargetSettingViewModel>();
                SimpleIoc.Default.Register<SpecialSMSLstViewModel>();
                SimpleIoc.Default.Register<SpecialSMSEditViewModel>();
                SimpleIoc.Default.Register<SpecialSMSWorkLstViewModel>();
                SimpleIoc.Default.Register<CompanyPublicIPViewModel>();
                SimpleIoc.Default.Register<TeamMemberByUsrDtlViewModel>();
                SimpleIoc.Default.Register<TeamMemberByUsrLstViewModel>();
                SimpleIoc.Default.Register<SpecialAgentCategoryLstViewModel>();
                SimpleIoc.Default.Register<SpecialAgentCategoryDtlViewModel>();
                SimpleIoc.Default.Register<SpecialDiscountAgentCategoryLstViewModel>();
                SimpleIoc.Default.Register<SpecialDiscountAgentCategoryDtlViewModel>();

                SimpleIoc.Default.Register<CompanyDtlCompanyCoverageViewModel>();

                SimpleIoc.Default.Register<CurrencyRateLstBatchViewModel>();
                SimpleIoc.Default.Register<CompanyGPSViewModel>();

                SimpleIoc.Default.Register<SMSRecoveryLstViewModel>();
                SimpleIoc.Default.Register<RollingCentreSpecialSetLstViewModel>();
                SimpleIoc.Default.Register<SysSupportToolsViewModel>();
                SimpleIoc.Default.Register<InActiveAgentWhiteListDtlViewModel>();
                SimpleIoc.Default.Register<InActiveAgentWhiteListLstViewModel>();

                SimpleIoc.Default.Register<EditableLookUpItemLstViewModel>();
                SimpleIoc.Default.Register<EditableLookUpItemDtlViewModel>();

                SimpleIoc.Default.Register<PreferenceSettingViewModel>();
                SimpleIoc.Default.Register<EditableLookUpItemLstCefViewModel>();
            }

        }

        public static CompanyDtlViewModel CompanyDtl(string pKey) {
            string _key = Func.Get_RealKey<CompanyDtlViewModel>(pKey);
            CompanyDtlViewModel _vm = ServiceLocator.Current.GetInstance<CompanyDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompanyLstViewModel CompanyLst(string pKey) {
            string _key = Func.Get_RealKey<CompanyLstViewModel>(pKey);
            CompanyLstViewModel _vm = ServiceLocator.Current.GetInstance<CompanyLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CurrencyRateDtlViewModel CurrencyRateDtl(string pKey) {
            string _key = Func.Get_RealKey<CurrencyRateDtlViewModel>(pKey);
            CurrencyRateDtlViewModel _vm = ServiceLocator.Current.GetInstance<CurrencyRateDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CurrencyRateLstViewModel CurrencyRateLst(string pKey) {
            string _key = Func.Get_RealKey<CurrencyRateLstViewModel>(pKey);
            CurrencyRateLstViewModel _vm = ServiceLocator.Current.GetInstance<CurrencyRateLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static DeviceDtlViewModel DeviceDtl(string pKey) {
            string _key = Func.Get_RealKey<DeviceDtlViewModel>(pKey);
            DeviceDtlViewModel _vm = ServiceLocator.Current.GetInstance<DeviceDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static DeviceLstViewModel DeviceLst(string pKey) {
            string _key = Func.Get_RealKey<DeviceLstViewModel>(pKey);
            DeviceLstViewModel _vm = ServiceLocator.Current.GetInstance<DeviceLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompanyPublicIPViewModel CompanyPublicIPLst(string pKey) {
            string _key = Func.Get_RealKey<CompanyPublicIPViewModel>(pKey);
            CompanyPublicIPViewModel _vm = ServiceLocator.Current.GetInstance<CompanyPublicIPViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }




        public static AgentCategoryDtlViewModel AgentCategoryDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentCategoryDtlViewModel>(pKey);
            AgentCategoryDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentCategoryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentCategoryLstViewModel AgentCategoryLst(string pKey) {
            string _key = Func.Get_RealKey<AgentCategoryLstViewModel>(pKey);
            AgentCategoryLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentCategoryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static InterestRateDtlViewModel InterestRateDtl(string pKey) {
            string _key = Func.Get_RealKey<InterestRateDtlViewModel>(pKey);
            InterestRateDtlViewModel _vm = ServiceLocator.Current.GetInstance<InterestRateDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static InterestRateLstViewModel InterestRateLst(string pKey) {
            string _key = Func.Get_RealKey<InterestRateLstViewModel>(pKey);
            InterestRateLstViewModel _vm = ServiceLocator.Current.GetInstance<InterestRateLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RoleDtlViewModel RoleDtl(string pKey) {
            string _key = Func.Get_RealKey<RoleDtlViewModel>(pKey);
            RoleDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoleDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RoleLstViewModel RoleLst(string pKey) {
            string _key = Func.Get_RealKey<RoleLstViewModel>(pKey);
            RoleLstViewModel _vm = ServiceLocator.Current.GetInstance<RoleLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RoleActionItemViewModel RoleActionItem(string pKey) {
            string _key = Func.Get_RealKey<RoleActionItemViewModel>(pKey);
            RoleActionItemViewModel _vm = ServiceLocator.Current.GetInstance<RoleActionItemViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RoleFunctionItemViewModel RoleFunctionItem(string pKey) {
            //string _key = Func.Get_RealKey<RoleActionItemViewModel>(pKey);
            string _key = Func.Get_RealKey<RoleFunctionItemViewModel>(pKey); //fix bug 20180228
            RoleFunctionItemViewModel _vm = ServiceLocator.Current.GetInstance<RoleFunctionItemViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static ShiftAuthDtlViewModel ShiftAuthDtl(string pKey) {
            string _key = Func.Get_RealKey<ShiftAuthDtlViewModel>(pKey);
            ShiftAuthDtlViewModel _vm = ServiceLocator.Current.GetInstance<ShiftAuthDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ShiftAuthLstViewModel ShiftAuthLst(string pKey) {
            string _key = Func.Get_RealKey<ShiftAuthLstViewModel>(pKey);
            ShiftAuthLstViewModel _vm = ServiceLocator.Current.GetInstance<ShiftAuthLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static UsrDtlViewModel UsrDtl(string pKey) {
            string _key = Func.Get_RealKey<UsrDtlViewModel>(pKey);
            UsrDtlViewModel _vm = ServiceLocator.Current.GetInstance<UsrDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static UsrLstViewModel UsrLst(string pKey) {
            string _key = Func.Get_RealKey<UsrLstViewModel>(pKey);
            UsrLstViewModel _vm = ServiceLocator.Current.GetInstance<UsrLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AuthorSourceViewModel AuthorSource(string pKey) {
            string _key = Func.Get_RealKey<AuthorSourceViewModel>(pKey);
            AuthorSourceViewModel _vm = ServiceLocator.Current.GetInstance<AuthorSourceViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MonitorPhotoLstViewModel MonitorPhotoLst(string pKey) {
            string _key = Func.Get_RealKey<MonitorPhotoLstViewModel>(pKey);
            MonitorPhotoLstViewModel _vm = ServiceLocator.Current.GetInstance<MonitorPhotoLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static MonitorPhotoDtlViewModel MonitorPhotoDtl(string pKey) {
            string _key = Func.Get_RealKey<MonitorPhotoDtlViewModel>(pKey);
            MonitorPhotoDtlViewModel _vm = ServiceLocator.Current.GetInstance<MonitorPhotoDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SysTableLstViewModel SysTableLst(string pKey) {
            string _key = Func.Get_RealKey<SysTableLstViewModel>(pKey);
            SysTableLstViewModel _vm = ServiceLocator.Current.GetInstance<SysTableLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SysSMSLstViewModel SysSMSLst(string pKey) {
            string _key = Func.Get_RealKey<SysSMSLstViewModel>(pKey);
            SysSMSLstViewModel _vm = ServiceLocator.Current.GetInstance<SysSMSLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SysSMSEditViewModel SysSMSEdit(string pKey) {
            string _key = Func.Get_RealKey<SysSMSEditViewModel>(pKey);
            SysSMSEditViewModel _vm = ServiceLocator.Current.GetInstance<SysSMSEditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static DepartmentDtlViewModel DepartmentDtl(string pKey) {
            string _key = Func.Get_RealKey<DepartmentDtlViewModel>(pKey);
            DepartmentDtlViewModel _vm = ServiceLocator.Current.GetInstance<DepartmentDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static DepartmentLstViewModel DepartmentLst(string pKey) {
            string _key = Func.Get_RealKey<DepartmentLstViewModel>(pKey);
            DepartmentLstViewModel _vm = ServiceLocator.Current.GetInstance<DepartmentLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static ShiftUserDtlViewModel ShiftUserDtl(string pKey) {
            string _key = Func.Get_RealKey<ShiftUserDtlViewModel>(pKey);
            ShiftUserDtlViewModel _vm = ServiceLocator.Current.GetInstance<ShiftUserDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static ShiftUserLstViewModel ShiftUserLst(string pKey) {
            string _key = Func.Get_RealKey<ShiftUserLstViewModel>(pKey);
            ShiftUserLstViewModel _vm = ServiceLocator.Current.GetInstance<ShiftUserLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompWinLossCompDtlViewModel CompWinLossCompDtl(string pKey) {
            string _key = Func.Get_RealKey<CompWinLossCompDtlViewModel>(pKey);
            CompWinLossCompDtlViewModel _vm = ServiceLocator.Current.GetInstance<CompWinLossCompDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompWinLossCompLstViewModel CompWinLossCompLst(string pKey) {
            string _key = Func.Get_RealKey<CompWinLossCompLstViewModel>(pKey);
            CompWinLossCompLstViewModel _vm = ServiceLocator.Current.GetInstance<CompWinLossCompLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TeamMemberDtlViewModel TeamMemberDtl(string pKey) {
            string _key = Func.Get_RealKey<TeamMemberDtlViewModel>(pKey);
            TeamMemberDtlViewModel _vm = ServiceLocator.Current.GetInstance<TeamMemberDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TeamMemberLstViewModel TeamMemberLst(string pKey) {
            string _key = Func.Get_RealKey<TeamMemberLstViewModel>(pKey);
            TeamMemberLstViewModel _vm = ServiceLocator.Current.GetInstance<TeamMemberLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static GiftLstViewModel GiftLst(string pKey) {
            string _key = Func.Get_RealKey<GiftLstViewModel>(pKey);
            GiftLstViewModel _vm = ServiceLocator.Current.GetInstance<GiftLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static TeamTargetSettingViewModel TeamTargetSetting(string pKey) {
            string _key = Func.Get_RealKey<TeamTargetSettingViewModel>(pKey);
            TeamTargetSettingViewModel _vm = ServiceLocator.Current.GetInstance<TeamTargetSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialSMSLstViewModel SpecialSMSLst(string pKey) {
            string _key = Func.Get_RealKey<SpecialSMSLstViewModel>(pKey);
            SpecialSMSLstViewModel _vm = ServiceLocator.Current.GetInstance<SpecialSMSLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialSMSEditViewModel SpecialSMSEdit(string pKey) {
            string _key = Func.Get_RealKey<SpecialSMSEditViewModel>(pKey);
            SpecialSMSEditViewModel _vm = ServiceLocator.Current.GetInstance<SpecialSMSEditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialSMSWorkLstViewModel SpecialSMSWorkLst(string pKey) {
            string _key = Func.Get_RealKey<SpecialSMSWorkLstViewModel>(pKey);
            SpecialSMSWorkLstViewModel _vm = ServiceLocator.Current.GetInstance<SpecialSMSWorkLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TeamMemberByUsrDtlViewModel TeamMemberByUsrDtl(string pKey) {
            string _key = Func.Get_RealKey<TeamMemberByUsrDtlViewModel>(pKey);
            TeamMemberByUsrDtlViewModel _vm = ServiceLocator.Current.GetInstance<TeamMemberByUsrDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static TeamMemberByUsrLstViewModel TeamMemberByUsrLst(string pKey) {
            string _key = Func.Get_RealKey<TeamMemberByUsrLstViewModel>(pKey);
            TeamMemberByUsrLstViewModel _vm = ServiceLocator.Current.GetInstance<TeamMemberByUsrLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialAgentCategoryLstViewModel SpecialAgentCategoryLst(string pKey) {
            string _key = Func.Get_RealKey<SpecialAgentCategoryLstViewModel>(pKey);
            SpecialAgentCategoryLstViewModel _vm = ServiceLocator.Current.GetInstance<SpecialAgentCategoryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialAgentCategoryDtlViewModel SpecialAgentCategoryDtl(string pKey) {
            string _key = Func.Get_RealKey<SpecialAgentCategoryDtlViewModel>(pKey);
            SpecialAgentCategoryDtlViewModel _vm = ServiceLocator.Current.GetInstance<SpecialAgentCategoryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialDiscountAgentCategoryLstViewModel SpecialDiscountAgentCategoryLst(string pKey) {
            string _key = Func.Get_RealKey<SpecialDiscountAgentCategoryLstViewModel>(pKey);
            SpecialDiscountAgentCategoryLstViewModel _vm = ServiceLocator.Current.GetInstance<SpecialDiscountAgentCategoryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SpecialDiscountAgentCategoryDtlViewModel SpecialDiscountAgentCategoryDtl(string pKey) {
            string _key = Func.Get_RealKey<SpecialDiscountAgentCategoryDtlViewModel>(pKey);
            SpecialDiscountAgentCategoryDtlViewModel _vm = ServiceLocator.Current.GetInstance<SpecialDiscountAgentCategoryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static CompanyDtlCompanyCoverageViewModel CompanyDtlCompanyCoverage(string pKey) {
            string _key = Func.Get_RealKey<CompanyDtlCompanyCoverageViewModel>(pKey);
            CompanyDtlCompanyCoverageViewModel _vm = ServiceLocator.Current.GetInstance<CompanyDtlCompanyCoverageViewModel>(_key);

            return _vm;
        }



        public static CurrencyRateLstBatchViewModel CurrencyRateLstBatch(string pKey) {
            string _key = Func.Get_RealKey<CurrencyRateLstBatchViewModel>(pKey);
            CurrencyRateLstBatchViewModel _vm = ServiceLocator.Current.GetInstance<CurrencyRateLstBatchViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CompanyGPSViewModel CompanyGPS(string pKey) {
            string _key = Func.Get_RealKey<CompanyGPSViewModel>(pKey);
            CompanyGPSViewModel _vm = ServiceLocator.Current.GetInstance<CompanyGPSViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SMSRecoveryLstViewModel SMSRecoveryLst(string pKey) {
            string _key = Func.Get_RealKey<SMSRecoveryLstViewModel>(pKey);
            SMSRecoveryLstViewModel _vm = ServiceLocator.Current.GetInstance<SMSRecoveryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RollingCentreSpecialSetLstViewModel RollingCentreSpecialSetLst(string pKey) {
            string _key = Func.Get_RealKey<RollingCentreSpecialSetLstViewModel>(pKey);
            RollingCentreSpecialSetLstViewModel _vm = ServiceLocator.Current.GetInstance<RollingCentreSpecialSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SysSupportToolsViewModel SysSupportTools(string pKey) {
            string _key = Func.Get_RealKey<SysSupportToolsViewModel>(pKey);
            SysSupportToolsViewModel _vm = ServiceLocator.Current.GetInstance<SysSupportToolsViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;

        }

        public static InActiveAgentWhiteListLstViewModel InActiveAgentWhiteListLst(string pKey) {
            string _key = Func.Get_RealKey<InActiveAgentWhiteListLstViewModel>(pKey);
            InActiveAgentWhiteListLstViewModel _vm = ServiceLocator.Current.GetInstance<InActiveAgentWhiteListLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static InActiveAgentWhiteListDtlViewModel InActiveAgentWhiteListDtl(string pKey) {
            string _key = Func.Get_RealKey<InActiveAgentWhiteListDtlViewModel>(pKey);
            InActiveAgentWhiteListDtlViewModel _vm = ServiceLocator.Current.GetInstance<InActiveAgentWhiteListDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static EditableLookUpItemDtlViewModel EditableLookUpItemDtl(string pKey) {
            string _key = Func.Get_RealKey<EditableLookUpItemDtlViewModel>(pKey);
            EditableLookUpItemDtlViewModel _vm = ServiceLocator.Current.GetInstance<EditableLookUpItemDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static EditableLookUpItemLstViewModel EditableLookUpItemLst(string pKey) {
            string _key = Func.Get_RealKey<EditableLookUpItemLstViewModel>(pKey);
            EditableLookUpItemLstViewModel _vm = ServiceLocator.Current.GetInstance<EditableLookUpItemLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static PreferenceSettingViewModel PreferenceSetting(string pKey)
        {
            string _key = Func.Get_RealKey<PreferenceSettingViewModel>(pKey);
            PreferenceSettingViewModel _vm = ServiceLocator.Current.GetInstance<PreferenceSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static EditableLookUpItemLstCefViewModel EditableLookUpItemLstCefView(string pKey) {
            string _key = Func.Get_RealKey<EditableLookUpItemLstCefViewModel>(pKey);
            EditableLookUpItemLstCefViewModel _vm = ServiceLocator.Current.GetInstance<EditableLookUpItemLstCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Master.Service.IMasterRepository>();
            SimpleIoc.Default.Unregister<AgentCategoryDtlViewModel>();
            SimpleIoc.Default.Unregister<AgentCategoryLstViewModel>();
            SimpleIoc.Default.Unregister<CompanyDtlViewModel>();
            SimpleIoc.Default.Unregister<CompanyLstViewModel>();
            SimpleIoc.Default.Unregister<CurrencyRateDtlViewModel>();
            SimpleIoc.Default.Unregister<CurrencyRateLstViewModel>();
            SimpleIoc.Default.Unregister<DeviceDtlViewModel>();
            SimpleIoc.Default.Unregister<DeviceLstViewModel>();
            SimpleIoc.Default.Unregister<InterestRateDtlViewModel>();
            SimpleIoc.Default.Unregister<InterestRateLstViewModel>();
            SimpleIoc.Default.Unregister<RoleDtlViewModel>();
            SimpleIoc.Default.Unregister<RoleLstViewModel>();
            SimpleIoc.Default.Unregister<ShiftAuthDtlViewModel>();
            SimpleIoc.Default.Unregister<ShiftAuthLstViewModel>();
            SimpleIoc.Default.Unregister<UsrDtlViewModel>();
            SimpleIoc.Default.Unregister<UsrLstViewModel>();
            SimpleIoc.Default.Unregister<RoleFunctionItemViewModel>();
            SimpleIoc.Default.Unregister<RoleActionItemViewModel>();
            SimpleIoc.Default.Unregister<AuthorSourceViewModel>();
            SimpleIoc.Default.Unregister<MonitorPhotoLstViewModel>();
            SimpleIoc.Default.Unregister<MonitorPhotoDtlViewModel>();
            SimpleIoc.Default.Unregister<SysTableLstViewModel>();
            SimpleIoc.Default.Unregister<SysSMSLstViewModel>();
            SimpleIoc.Default.Unregister<SysSMSEditViewModel>();
            SimpleIoc.Default.Unregister<DepartmentDtlViewModel>();
            SimpleIoc.Default.Unregister<DepartmentLstViewModel>();
            SimpleIoc.Default.Unregister<ShiftUserDtlViewModel>();
            SimpleIoc.Default.Unregister<ShiftUserLstViewModel>();
            SimpleIoc.Default.Unregister<CompWinLossCompDtlViewModel>();
            SimpleIoc.Default.Unregister<CompWinLossCompLstViewModel>();
            SimpleIoc.Default.Unregister<TeamMemberDtlViewModel>();
            SimpleIoc.Default.Unregister<TeamMemberLstViewModel>();
            SimpleIoc.Default.Unregister<GiftLstViewModel>();
            SimpleIoc.Default.Unregister<TeamTargetSettingViewModel>();
            SimpleIoc.Default.Unregister<SpecialSMSLstViewModel>();
            SimpleIoc.Default.Unregister<SpecialSMSEditViewModel>();
            SimpleIoc.Default.Unregister<SpecialSMSWorkLstViewModel>();
            SimpleIoc.Default.Unregister<SpecialAgentCategoryDtlViewModel>();
            SimpleIoc.Default.Register<SpecialAgentCategoryLstViewModel>();

            SimpleIoc.Default.Unregister<CompanyDtlCompanyCoverageViewModel>();
            SimpleIoc.Default.Register<CurrencyRateLstBatchViewModel>();
            SimpleIoc.Default.Unregister<CompanyGPSViewModel>();

            SimpleIoc.Default.Unregister<SMSRecoveryLstViewModel>();
            SimpleIoc.Default.Unregister<SysSupportToolsViewModel>();

            SimpleIoc.Default.Unregister<InActiveAgentWhiteListDtlViewModel>();
            SimpleIoc.Default.Unregister<InActiveAgentWhiteListLstViewModel>();

            SimpleIoc.Default.Unregister<EditableLookUpItemLstViewModel>();
            SimpleIoc.Default.Unregister<EditableLookUpItemDtlViewModel>();

            SimpleIoc.Default.Unregister<PreferenceSettingViewModel>();
            SimpleIoc.Default.Register<EditableLookUpItemLstCefViewModel>();
        }
    }
}
