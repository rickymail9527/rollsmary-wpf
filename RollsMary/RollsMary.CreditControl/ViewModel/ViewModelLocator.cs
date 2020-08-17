/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocatorTemplate xmlns:vm="clr-namespace:RollsMary.BPlay.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace RollsMary.CreditControl.ViewModel {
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
                SimpleIoc.Default.Register<Service.ICreditControlRepository, Service.CreditControlRepository>();
                SimpleIoc.Default.Register<CCAgentAssetsRecordViewModel>();
                SimpleIoc.Default.Register<CCAgentContactHistoryViewModel>();
                SimpleIoc.Default.Register<CCAgentCreditViewModel>();
                SimpleIoc.Default.Register<CCAgentChipAmountByCurrCodeViewModel>();
                SimpleIoc.Default.Register<CCAgentIOUOsViewModel>();
                SimpleIoc.Default.Register<CCAgentIOUReturnViewModel>();
                SimpleIoc.Default.Register<CCAgentStoreViewModel>();
                SimpleIoc.Default.Register<AgentProfileCefCCViewModel>();
                SimpleIoc.Default.Register<CreditControlContactViewModel>();
                SimpleIoc.Default.Register<CreditControlLstViewModel>();
                SimpleIoc.Default.Register<CreditControlLstV2ViewModel>();
                SimpleIoc.Default.Register<CreditControlLstV3ViewModel>();
                SimpleIoc.Default.Register<CCAgentFreezeViewModel>();
                SimpleIoc.Default.Register<CreditControlAssessViewModel>();
                SimpleIoc.Default.Register<CCAgentAccessHistoryViewModel>();
                SimpleIoc.Default.Register<CCAgentAccessHistoryV2ViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCreditControlListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCreditControlListV3ViewModel>();
                SimpleIoc.Default.Register<CreditControlContactV2ViewModel>();
                SimpleIoc.Default.Register<CreditControlPenaltyProblemViewModel>();
                SimpleIoc.Default.Register<CreditControlNoticeViewModel>();
                SimpleIoc.Default.Register<CreditControlTmpCreditViewModel>();
                SimpleIoc.Default.Register<SUNERPCefCreditControlV4ViewModel>();
                SimpleIoc.Default.Register<SUNERPCefCreditTeamViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCreditControlStoreListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupByCageItemViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentSummaryListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupDocPreviewViewModel>();
                SimpleIoc.Default.Register<CreditControlAppointmentViewModel>();
                SimpleIoc.Default.Register<LyncsonCreditRptDtlViewModel>();
                SimpleIoc.Default.Register<LyncsonCreditRptLstViewModel>();
                SimpleIoc.Default.Register<CCAgentIOUArViewModel>();
                SimpleIoc.Default.Register<CreditControlV3FollowerManagementViewModel>();
                SimpleIoc.Default.Register<CreditAssetsManagementCefViewModel>();
                SimpleIoc.Default.Register<CashLoanControlCefViewModel>();
                SimpleIoc.Default.Register<SUNERPCefCreditControlIOUExcludeViewModel>();

            } else {
                SimpleIoc.Default.Register<RollsMary.CreditControl.Service.ICreditControlRepository, RollsMary.CreditControl.Service.CreditControlRepository>();
                SimpleIoc.Default.Register<CCAgentAssetsRecordViewModel>();
                SimpleIoc.Default.Register<CCAgentContactHistoryViewModel>();
                SimpleIoc.Default.Register<CCAgentCreditViewModel>();
                SimpleIoc.Default.Register<CCAgentChipAmountByCurrCodeViewModel>();
                SimpleIoc.Default.Register<CCAgentIOUOsViewModel>();
                SimpleIoc.Default.Register<CCAgentIOUReturnViewModel>();
                SimpleIoc.Default.Register<CCAgentStoreViewModel>();
                SimpleIoc.Default.Register<AgentProfileCefCCViewModel>();
                SimpleIoc.Default.Register<CreditControlContactViewModel>();
                SimpleIoc.Default.Register<CreditControlLstViewModel>();
                SimpleIoc.Default.Register<CreditControlLstV2ViewModel>();
                SimpleIoc.Default.Register<CreditControlLstV3ViewModel>();
                SimpleIoc.Default.Register<SUNERPCefCreditControlV4ViewModel>();
                SimpleIoc.Default.Register<SUNERPCefCreditTeamViewModel>();
                SimpleIoc.Default.Register<CCAgentFreezeViewModel>();
                SimpleIoc.Default.Register<CreditControlAssessViewModel>();
                SimpleIoc.Default.Register<CCAgentAccessHistoryViewModel>();
                SimpleIoc.Default.Register<CCAgentAccessHistoryV2ViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCreditControlListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCreditControlListV3ViewModel>();
                SimpleIoc.Default.Register<CreditControlContactV2ViewModel>();
                SimpleIoc.Default.Register<CreditControlPenaltyProblemViewModel>();
                SimpleIoc.Default.Register<CreditControlNoticeViewModel>();
                SimpleIoc.Default.Register<CreditControlTmpCreditViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCreditControlStoreListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupByCageItemViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentSummaryListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupDocPreviewViewModel>();
                SimpleIoc.Default.Register<CreditControlAppointmentViewModel>();
                SimpleIoc.Default.Register<LyncsonCreditRptDtlViewModel>();
                SimpleIoc.Default.Register<LyncsonCreditRptLstViewModel>();
                SimpleIoc.Default.Register<CCAgentIOUArViewModel>();
                SimpleIoc.Default.Register<CreditControlV3FollowerManagementViewModel>();
                SimpleIoc.Default.Register<CreditAssetsManagementCefViewModel>();
                SimpleIoc.Default.Register<CashLoanControlCefViewModel>();
                SimpleIoc.Default.Register<SUNERPCefCreditControlIOUExcludeViewModel>();
            }

        }


        public static CCAgentAssetsRecordViewModel CCAgentAssetsRecord(string pKey) {
            string _key = Func.Get_RealKey<CCAgentAssetsRecordViewModel>(pKey);
            CCAgentAssetsRecordViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentAssetsRecordViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CCAgentContactHistoryViewModel CCAgentContactHistory(string pKey) {
            string _key = Func.Get_RealKey<CCAgentContactHistoryViewModel>(pKey);
            CCAgentContactHistoryViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentContactHistoryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CCAgentCreditViewModel CCAgentCredit(string pKey) {
            string _key = Func.Get_RealKey<CCAgentCreditViewModel>(pKey);
            CCAgentCreditViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentCreditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static SUNERPCefCreditTeamViewModel SUNERPCefCreditTeam(string pKey) {
            string _key = Func.Get_RealKey<SUNERPCefCreditTeamViewModel>(pKey);
            SUNERPCefCreditTeamViewModel _vm = ServiceLocator.Current.GetInstance<SUNERPCefCreditTeamViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static SUNERPCefCreditControlV4ViewModel SUNERPCefCreditControlV4(string pKey) {
            string _key = Func.Get_RealKey<SUNERPCefCreditControlV4ViewModel>(pKey);
            SUNERPCefCreditControlV4ViewModel _vm = ServiceLocator.Current.GetInstance<SUNERPCefCreditControlV4ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static SUNERPCefCreditControlIOUExcludeViewModel SUNERPCefCreditControlIOUExclude(string pKey)
        {
            string _key = Func.Get_RealKey<SUNERPCefCreditControlIOUExcludeViewModel>(pKey);
            SUNERPCefCreditControlIOUExcludeViewModel _vm = ServiceLocator.Current.GetInstance<SUNERPCefCreditControlIOUExcludeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CCAgentIOUOsViewModel CCAgentIOUOs(string pKey) {
            string _key = Func.Get_RealKey<CCAgentIOUOsViewModel>(pKey);
            CCAgentIOUOsViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentIOUOsViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CCAgentIOUReturnViewModel CCAgentIOUReturn(string pKey) {
            string _key = Func.Get_RealKey<CCAgentIOUReturnViewModel>(pKey);
            CCAgentIOUReturnViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentIOUReturnViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CCAgentStoreViewModel CCAgentStore(string pKey) {
            string _key = Func.Get_RealKey<CCAgentStoreViewModel>(pKey);
            CCAgentStoreViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentStoreViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static AgentProfileCefCCViewModel AgentProfileCefCC(string pKey) {
            string _key = Func.Get_RealKey<AgentProfileCefCCViewModel>(pKey);
            AgentProfileCefCCViewModel _vm = ServiceLocator.Current.GetInstance<AgentProfileCefCCViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CreditControlContactViewModel CreditControlContact(string pKey) {
            string _key = Func.Get_RealKey<CreditControlContactViewModel>(pKey);
            CreditControlContactViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlContactViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CreditControlLstViewModel CreditControlLst(string pKey) {
            string _key = Func.Get_RealKey<CreditControlLstViewModel>(pKey);
            CreditControlLstViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CreditControlLstV2ViewModel CreditControlLstV2(string pKey) {
            string _key = Func.Get_RealKey<CreditControlLstV2ViewModel>(pKey);
            CreditControlLstV2ViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlLstV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditControlLstV3ViewModel CreditControlLstV3(string pKey) {
            string _key = Func.Get_RealKey<CreditControlLstV3ViewModel>(pKey);
            CreditControlLstV3ViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlLstV3ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupCreditControlListViewModel PopupCreditControlList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupCreditControlListViewModel>(pKey);
            Popup.PopupCreditControlListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupCreditControlListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupCreditControlListV3ViewModel PopupCreditControlListV3(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupCreditControlListV3ViewModel>(pKey);
            Popup.PopupCreditControlListV3ViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupCreditControlListV3ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CCAgentFreezeViewModel CCAgentFreeze(string pKey) {
            string _key = Func.Get_RealKey<CCAgentFreezeViewModel>(pKey);
            CCAgentFreezeViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentFreezeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditControlAssessViewModel CCAssess(string pKey) {
            string _key = Func.Get_RealKey<CreditControlAssessViewModel>(pKey);
            CreditControlAssessViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlAssessViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CCAgentAccessHistoryViewModel CCAgentAssessHistory(string pKey) {
            string _key = Func.Get_RealKey<CCAgentAccessHistoryViewModel>(pKey);
            CCAgentAccessHistoryViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentAccessHistoryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CCAgentAccessHistoryV2ViewModel CCAgentAssessHistoryV2(string pKey) {
            string _key = Func.Get_RealKey<CCAgentAccessHistoryV2ViewModel>(pKey);
            CCAgentAccessHistoryV2ViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentAccessHistoryV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditControlContactV2ViewModel CreditControlContactV2(string pKey) {
            string _key = Func.Get_RealKey<CreditControlContactV2ViewModel>(pKey);
            CreditControlContactV2ViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlContactV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditControlNoticeViewModel CreditControlNotice(string pKey) {
            string _key = Func.Get_RealKey<CreditControlNoticeViewModel>(pKey);
            CreditControlNoticeViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlNoticeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditControlPenaltyProblemViewModel CreditControlPenaltyProblem(string pKey) {
            string _key = Func.Get_RealKey<CreditControlPenaltyProblemViewModel>(pKey);
            CreditControlPenaltyProblemViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlPenaltyProblemViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditControlTmpCreditViewModel CreditControlTmpCredit(string pKey) {
            string _key = Func.Get_RealKey<CreditControlTmpCreditViewModel>(pKey);
            CreditControlTmpCreditViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlTmpCreditViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CCAgentChipAmountByCurrCodeViewModel CCAgentChipAmountByCurrCode(string pKey) {
            string _key = Func.Get_RealKey<CCAgentChipAmountByCurrCodeViewModel>(pKey);
            CCAgentChipAmountByCurrCodeViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentChipAmountByCurrCodeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupCreditControlStoreListViewModel PopupCreditControlStoreList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupCreditControlStoreListViewModel>(pKey);
            Popup.PopupCreditControlStoreListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupCreditControlStoreListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupByCageItemViewModel PopupByCageItem(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupByCageItemViewModel>(pKey);
            Popup.PopupByCageItemViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupByCageItemViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupAgentSummaryListViewModel PopupAgentSummaryList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentSummaryListViewModel>(pKey);
            Popup.PopupAgentSummaryListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentSummaryListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupDocPreviewViewModel PopupDocPreview(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupDocPreviewViewModel>(pKey);
            Popup.PopupDocPreviewViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupDocPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditControlAppointmentViewModel CreditControlAppointment(string pKey) {
            string _key = Func.Get_RealKey<CreditControlAppointmentViewModel>(pKey);
            CreditControlAppointmentViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlAppointmentViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static LyncsonCreditRptDtlViewModel LyncsonCreditRptDtl(string pKey) {
            string _key = Func.Get_RealKey<LyncsonCreditRptDtlViewModel>(pKey);
            LyncsonCreditRptDtlViewModel _vm = ServiceLocator.Current.GetInstance<LyncsonCreditRptDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static LyncsonCreditRptLstViewModel LyncsonCreditRptLst(string pKey) {
            string _key = Func.Get_RealKey<LyncsonCreditRptLstViewModel>(pKey);
            LyncsonCreditRptLstViewModel _vm = ServiceLocator.Current.GetInstance<LyncsonCreditRptLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CCAgentIOUArViewModel CCAgentIOUAr(string pKey) {
            string _key = Func.Get_RealKey<CCAgentIOUArViewModel>(pKey);
            CCAgentIOUArViewModel _vm = ServiceLocator.Current.GetInstance<CCAgentIOUArViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static CreditControlV3FollowerManagementViewModel CreditControlV3FollowerManagement(string pKey) {
            string _key = Func.Get_RealKey<CreditControlV3FollowerManagementViewModel>(pKey);
            CreditControlV3FollowerManagementViewModel _vm = ServiceLocator.Current.GetInstance<CreditControlV3FollowerManagementViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CreditAssetsManagementCefViewModel CreditAssetsManagement(string pKey) {
            string _key = Func.Get_RealKey<CreditAssetsManagementCefViewModel>(pKey);
            CreditAssetsManagementCefViewModel _vm = ServiceLocator.Current.GetInstance<CreditAssetsManagementCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CashLoanControlCefViewModel CashLoanControl(string pKey) {
            string _key = Func.Get_RealKey<CashLoanControlCefViewModel>(pKey);
            CashLoanControlCefViewModel _vm = ServiceLocator.Current.GetInstance<CashLoanControlCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.ICreditControlRepository>();
            SimpleIoc.Default.Unregister<CCAgentAssetsRecordViewModel>();
            SimpleIoc.Default.Unregister<CCAgentContactHistoryViewModel>();
            SimpleIoc.Default.Unregister<CCAgentCreditViewModel>();
            SimpleIoc.Default.Unregister<CCAgentChipAmountByCurrCodeViewModel>();
            SimpleIoc.Default.Unregister<CCAgentIOUOsViewModel>();
            SimpleIoc.Default.Unregister<CCAgentIOUReturnViewModel>();
            SimpleIoc.Default.Unregister<CCAgentStoreViewModel>();
            SimpleIoc.Default.Unregister<AgentProfileCefCCViewModel>();
            SimpleIoc.Default.Unregister<CreditControlContactViewModel>();
            SimpleIoc.Default.Unregister<CreditControlLstViewModel>();
            SimpleIoc.Default.Unregister<CreditControlLstV2ViewModel>();
            SimpleIoc.Default.Unregister<CreditControlLstV3ViewModel>();
            SimpleIoc.Default.Unregister<CCAgentFreezeViewModel>();
            SimpleIoc.Default.Unregister<CreditControlAssessViewModel>();
            SimpleIoc.Default.Unregister<CCAgentAccessHistoryViewModel>();
            SimpleIoc.Default.Unregister<CreditControlContactV2ViewModel>();
            SimpleIoc.Default.Unregister<CreditControlPenaltyProblemViewModel>();
            SimpleIoc.Default.Unregister<CreditControlNoticeViewModel>();
            SimpleIoc.Default.Unregister<CreditControlTmpCreditViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupCreditControlStoreListViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupCreditControlListViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupCreditControlListV3ViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupByCageItemViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAgentSummaryListViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupDocPreviewViewModel>();
            SimpleIoc.Default.Unregister<CreditControlAppointmentViewModel>();
            SimpleIoc.Default.Unregister<LyncsonCreditRptDtlViewModel>();
            SimpleIoc.Default.Unregister<LyncsonCreditRptLstViewModel>();
            SimpleIoc.Default.Unregister<CCAgentIOUArViewModel>();
            SimpleIoc.Default.Unregister<CreditControlV3FollowerManagementViewModel>();
            SimpleIoc.Default.Unregister<CreditAssetsManagementCefViewModel>();
            SimpleIoc.Default.Unregister<CashLoanControlCefViewModel>();
            SimpleIoc.Default.Unregister<SUNERPCefCreditControlIOUExcludeViewModel>();
        }
    }
}