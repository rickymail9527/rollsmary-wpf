/*
  In App.xaml:
  <Application.Resources>
      <vm:ViewModelLocator xmlns:vm="clr-namespace:RollsMary.Agent.ViewModel"
                                   x:Key="Locator" />
  </Application.Resources>
  
  In the View:
  DataContext="{Binding Source={StaticResource Locator}, Path=ViewModelName}"
*/

using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Agent.ViewModel.CRMDashboard;
using RollsMary.Share.Global;

namespace RollsMary.Agent.ViewModel {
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
                //will change to design service
                SimpleIoc.Default.Register<Service.IAgentRepository, Service.AgentRepository>();
                SimpleIoc.Default.Register<AgentDtlViewModel>();
                SimpleIoc.Default.Register<AgentExtViewModel>();
                SimpleIoc.Default.Register<AgentLstViewModel>();
                SimpleIoc.Default.Register<AgentManagerViewModel>();
                SimpleIoc.Default.Register<AgentRemarkHisDtlViewModel>();
                SimpleIoc.Default.Register<AgentRemarkHisLstViewModel>();
                SimpleIoc.Default.Register<AgentSummarySearchViewModel>();
                SimpleIoc.Default.Register<AgentSummaryViewModel>();
                SimpleIoc.Default.Register<AgentSummaryMainViewModel>();
                SimpleIoc.Default.Register<CRMDashboardViewModel>();
                SimpleIoc.Default.Register<AgentExtMembershipViewModel>();
                SimpleIoc.Default.Register<BlackListLstViewModel>();
                SimpleIoc.Default.Register<BlackListDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentSummaryListV2ViewModel>();
                SimpleIoc.Default.Register<CustomerMergerDtlViewModel>();
                SimpleIoc.Default.Register<NewAgentCodeLstViewModel>();
                SimpleIoc.Default.Register<CustBlackListLstViewModel>();
                SimpleIoc.Default.Register<CustBlackListDtlViewModel>();
                SimpleIoc.Default.Register<BlackListImportLstViewModel>();
                SimpleIoc.Default.Register<BlackListImportDtlViewModel>();

                SimpleIoc.Default.Register<Popup.PreviewEnlargedImageViewModel>();
                SimpleIoc.Default.Register<Popup.PopupByCageItemViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentSummaryListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupStoreCTransferToViewModel>();
                SimpleIoc.Default.Register<Popup.PopupDLAgentExpCreditListViewModel>();

                SimpleIoc.Default.Register<AgentJunketDtlViewModel>();
                SimpleIoc.Default.Register<AgentJunketSalesDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupStoreCTransferToViewModel>();

                SimpleIoc.Default.Register<AgentExpCreditLstViewModel>();
                SimpleIoc.Default.Register<NewMemberCardLstViewModel>();

                SimpleIoc.Default.Register<RoveLstViewModel>();
                SimpleIoc.Default.Register<RoveDtlViewModel>();
                SimpleIoc.Default.Register<RoveTranMergerViewModel>();
                SimpleIoc.Default.Register<AgentFollowViewModel>();
                SimpleIoc.Default.Register<AgentFollowDtlViewModel>();

                SimpleIoc.Default.Register<CustomerDtlViewModel>();
                SimpleIoc.Default.Register<CustomerLstViewModel>();

                SimpleIoc.Default.Register<AgentContactLstViewModel>();
                SimpleIoc.Default.Register<AgentContactDtlViewModel>();

                SimpleIoc.Default.Register<AgentRecentRemarkHisViewModel>();
                SimpleIoc.Default.Register<StaffFollowLstViewModel>();
                SimpleIoc.Default.Register<StaffFollowDtlViewModel>();
                SimpleIoc.Default.Register<GroupMarkerSetLstViewModel>();

                SimpleIoc.Default.Register<AgentIdentityLstViewModel>();

                SimpleIoc.Default.Register<AgentSysIdentifyLstViewModel>();
                SimpleIoc.Default.Register<AgentSysIdentifyDtlViewModel>();





                SimpleIoc.Default.Register<MDAccountDataTrackingViewModel>();

                SimpleIoc.Default.Register<Popup.PopupAgentContactListViewModel>();

                SimpleIoc.Default.Register<Popup.PopUpAgent_eCommunicationViewModel>();

                SimpleIoc.Default.Register<Popup.PopupMarkerCalculatorViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpAgent_AgentFollowHistoryViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpIOURejectLogViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIOURejectSMSPreviewViewModel>();

                SimpleIoc.Default.Register<AgentSummary_DICJViewModel>();
                SimpleIoc.Default.Register<AgentProfileViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentAccountTypeDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentAccountTypeConfirmPreviewViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpAgentAccTypeImportPreviewViewModel>();

                SimpleIoc.Default.Register<AgentSMSMessageViewModel>();
                SimpleIoc.Default.Register<AgentSMSMessageWithTelViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentDtlLogChangeViewModel>();
                SimpleIoc.Default.Register<CustomerManagementCefViewModel>();

            } else {
                SimpleIoc.Default.Register<Service.IAgentRepository, Service.AgentRepository>();
                SimpleIoc.Default.Register<AgentDtlViewModel>();
                SimpleIoc.Default.Register<AgentExtViewModel>();
                SimpleIoc.Default.Register<AgentLstViewModel>();
                SimpleIoc.Default.Register<AgentManagerViewModel>();
                SimpleIoc.Default.Register<AgentRemarkHisDtlViewModel>();
                SimpleIoc.Default.Register<AgentRemarkHisLstViewModel>();
                SimpleIoc.Default.Register<AgentSummarySearchViewModel>();
                SimpleIoc.Default.Register<AgentSummaryViewModel>();
                SimpleIoc.Default.Register<AgentSummaryMainViewModel>();
                SimpleIoc.Default.Register<CRMDashboardViewModel>();
                SimpleIoc.Default.Register<AgentExtMembershipViewModel>();
                SimpleIoc.Default.Register<BlackListLstViewModel>();
                SimpleIoc.Default.Register<BlackListDtlViewModel>();

                SimpleIoc.Default.Register<CustomerMergerDtlViewModel>();
                SimpleIoc.Default.Register<NewAgentCodeLstViewModel>();
                SimpleIoc.Default.Register<CustBlackListLstViewModel>();
                SimpleIoc.Default.Register<CustBlackListDtlViewModel>();
                SimpleIoc.Default.Register<BlackListImportLstViewModel>();
                SimpleIoc.Default.Register<BlackListImportDtlViewModel>();

                SimpleIoc.Default.Register<Popup.PreviewEnlargedImageViewModel>();
                SimpleIoc.Default.Register<Popup.PopupByCageItemViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentSummaryListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupStoreCTransferToViewModel>();
                SimpleIoc.Default.Register<Popup.PopupDLAgentExpCreditListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentSummaryListV2ViewModel>();
                SimpleIoc.Default.Register<AgentJunketDtlViewModel>();
                SimpleIoc.Default.Register<AgentJunketSalesDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupStoreCTransferToViewModel>();

                SimpleIoc.Default.Register<AgentExpCreditLstViewModel>();

                SimpleIoc.Default.Register<NewMemberCardLstViewModel>();

                SimpleIoc.Default.Register<RoveLstViewModel>();
                SimpleIoc.Default.Register<RoveDtlViewModel>();
                SimpleIoc.Default.Register<RoveTranMergerViewModel>();
                SimpleIoc.Default.Register<AgentFollowViewModel>();
                SimpleIoc.Default.Register<AgentFollowDtlViewModel>();

                SimpleIoc.Default.Register<CustomerDtlViewModel>();
                SimpleIoc.Default.Register<CustomerLstViewModel>();

                SimpleIoc.Default.Register<AgentContactLstViewModel>();
                SimpleIoc.Default.Register<AgentContactDtlViewModel>();

                SimpleIoc.Default.Register<AgentRecentRemarkHisViewModel>();
                SimpleIoc.Default.Register<StaffFollowLstViewModel>();
                SimpleIoc.Default.Register<StaffFollowDtlViewModel>();
                SimpleIoc.Default.Register<GroupMarkerSetLstViewModel>();

                SimpleIoc.Default.Register<AgentIdentityLstViewModel>();

                SimpleIoc.Default.Register<MDAccountDataTrackingViewModel>();

                SimpleIoc.Default.Register<AgentSysIdentifyLstViewModel>();

                SimpleIoc.Default.Register<AgentSysIdentifyDtlViewModel>();

                SimpleIoc.Default.Register<Popup.PopupAgentContactListViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpAgent_eCommunicationViewModel>();
                SimpleIoc.Default.Register<Popup.PopupMarkerCalculatorViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpAgent_AgentFollowHistoryViewModel>();

                SimpleIoc.Default.Register<AgentSummary_DICJViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpIOURejectLogViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIOURejectSMSPreviewViewModel>();
                SimpleIoc.Default.Register<AgentProfileViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentAccountTypeDtlViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentAccountTypeConfirmPreviewViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpAgentAccTypeImportPreviewViewModel>();

                SimpleIoc.Default.Register<AgentSMSMessageViewModel>();
                SimpleIoc.Default.Register<AgentSMSMessageWithTelViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentDtlLogChangeViewModel>();
                SimpleIoc.Default.Register<CustomerManagementCefViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentPrintCardViewModel>();
            }


        }

        public static AgentDtlViewModel AgentDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentDtlViewModel>(pKey);
            AgentDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentExtViewModel AgentExt(string pKey) {
            string _key = Func.Get_RealKey<AgentExtViewModel>(pKey);
            AgentExtViewModel _vm = ServiceLocator.Current.GetInstance<AgentExtViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentLstViewModel AgentLst(string pKey) {
            string _key = Func.Get_RealKey<AgentLstViewModel>(pKey);
            AgentLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentManagerViewModel AgentManager(string pKey) {
            string _key = Func.Get_RealKey<AgentManagerViewModel>(pKey);
            AgentManagerViewModel _vm = ServiceLocator.Current.GetInstance<AgentManagerViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentRemarkHisDtlViewModel AgentRemarkHisDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentRemarkHisDtlViewModel>(pKey);
            AgentRemarkHisDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentRemarkHisDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentRemarkHisLstViewModel AgentRemarkHisLst(string pKey) {
            string _key = Func.Get_RealKey<AgentRemarkHisLstViewModel>(pKey);
            AgentRemarkHisLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentRemarkHisLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }



        public static AgentSummarySearchViewModel AgentSummarySearch(string pKey) {
            string _key = Func.Get_RealKey<AgentSummarySearchViewModel>(pKey);
            AgentSummarySearchViewModel _vm = ServiceLocator.Current.GetInstance<AgentSummarySearchViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static AgentSummaryViewModel AgentSummary(string pKey) {
            string _key = Func.Get_RealKey<AgentSummaryViewModel>(pKey);
            AgentSummaryViewModel _vm = ServiceLocator.Current.GetInstance<AgentSummaryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentSummaryMainViewModel AgentSummaryMain(string pKey) {
            string _key = Func.Get_RealKey<AgentSummaryMainViewModel>(pKey);
            AgentSummaryMainViewModel _vm = ServiceLocator.Current.GetInstance<AgentSummaryMainViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static CRMDashboardViewModel AgentDashboard(string pKey) {
            string _key = Func.Get_RealKey<CRMDashboardViewModel>(pKey);
            CRMDashboardViewModel _vm = ServiceLocator.Current.GetInstance<CRMDashboardViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static AgentExtMembershipViewModel AgentExtMembership(string pKey) {
            string _key = Func.Get_RealKey<AgentExtMembershipViewModel>(pKey);
            AgentExtMembershipViewModel _vm = ServiceLocator.Current.GetInstance<AgentExtMembershipViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static CustomerMergerDtlViewModel CustomerMergerDtl(string pKey) {
            string _key = Func.Get_RealKey<CustomerMergerDtlViewModel>(pKey);
            CustomerMergerDtlViewModel _vm = ServiceLocator.Current.GetInstance<CustomerMergerDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static NewAgentCodeLstViewModel NewAgentCodeLst(string pKey) {
            string _key = Func.Get_RealKey<NewAgentCodeLstViewModel>(pKey);
            NewAgentCodeLstViewModel _vm = ServiceLocator.Current.GetInstance<NewAgentCodeLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SettleInstantViewModel SettleInstant(string pKey) {
            string _key = Func.Get_RealKey<SettleInstantViewModel>(pKey);
            SettleInstantViewModel _vm = ServiceLocator.Current.GetInstance<SettleInstantViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentJunketDtlViewModel AgentJunketDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentJunketDtlViewModel>(pKey);
            AgentJunketDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentJunketDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentJunketSalesDtlViewModel AgentJunketSalesDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentJunketSalesDtlViewModel>(pKey);
            AgentJunketSalesDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentJunketSalesDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PreviewEnlargedImageViewModel PreviewEnlargedImage(string pKey) {
            string _key = Func.Get_RealKey<Popup.PreviewEnlargedImageViewModel>(pKey);
            Popup.PreviewEnlargedImageViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PreviewEnlargedImageViewModel>(_key);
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
        public static Popup.PopupAgentSummaryListV2ViewModel PopupAgentSummaryListV2(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentSummaryListV2ViewModel>(pKey);
            Popup.PopupAgentSummaryListV2ViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentSummaryListV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupAgentListViewModel PopupAgentList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentListViewModel>(pKey);
            Popup.PopupAgentListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupDLAgentExpCreditListViewModel PopupDLAgentExpCreditList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupDLAgentExpCreditListViewModel>(pKey);
            Popup.PopupDLAgentExpCreditListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupDLAgentExpCreditListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupStoreCTransferToViewModel PopupStoreCTransferTo(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupStoreCTransferToViewModel>(pKey);
            Popup.PopupStoreCTransferToViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupStoreCTransferToViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentExpCreditLstViewModel AgentExpCreditLst(string pKey) {
            string _key = Func.Get_RealKey<AgentJunketSalesDtlViewModel>(pKey);
            AgentExpCreditLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentExpCreditLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BlackListLstViewModel BlackListLst(string pKey) {
            string _key = Func.Get_RealKey<BlackListLstViewModel>(pKey);
            BlackListLstViewModel _vm = ServiceLocator.Current.GetInstance<BlackListLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BlackListDtlViewModel BlackListDtl(string pKey) {
            string _key = Func.Get_RealKey<BlackListDtlViewModel>(pKey);
            BlackListDtlViewModel _vm = ServiceLocator.Current.GetInstance<BlackListDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static NewMemberCardLstViewModel NewMemberCardLst(string pKey) {
            string _key = Func.Get_RealKey<NewMemberCardLstViewModel>(pKey);
            NewMemberCardLstViewModel _vm = ServiceLocator.Current.GetInstance<NewMemberCardLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CustBlackListLstViewModel CustBlackListLst(string pKey) {
            string _key = Func.Get_RealKey<CustBlackListLstViewModel>(pKey);
            CustBlackListLstViewModel _vm = ServiceLocator.Current.GetInstance<CustBlackListLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static CustBlackListDtlViewModel CustBlackListDtl(string pKey) {
            string _key = Func.Get_RealKey<CustBlackListDtlViewModel>(pKey);
            CustBlackListDtlViewModel _vm = ServiceLocator.Current.GetInstance<CustBlackListDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BlackListImportLstViewModel BlackListImportLst(string pKey) {
            string _key = Func.Get_RealKey<BlackListImportLstViewModel>(pKey);
            BlackListImportLstViewModel _vm = ServiceLocator.Current.GetInstance<BlackListImportLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static BlackListImportDtlViewModel BlackListImportDtl(string pKey) {
            string _key = Func.Get_RealKey<BlackListImportDtlViewModel>(pKey);
            BlackListImportDtlViewModel _vm = ServiceLocator.Current.GetInstance<BlackListImportDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static RoveLstViewModel RoveLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoveLstViewModel>(pKey);
            RoveLstViewModel _vm = ServiceLocator.Current.GetInstance<RoveLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RoveDtlViewModel RoveDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<RoveDtlViewModel>(pKey);
            RoveDtlViewModel _vm = ServiceLocator.Current.GetInstance<RoveDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static RoveTranMergerViewModel RoveTranMerger(string pKey) {
            string _key = Func.Get_RealKey<RoveTranMergerViewModel>(pKey);
            RoveTranMergerViewModel _vm = ServiceLocator.Current.GetInstance<RoveTranMergerViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentFollowViewModel AgentFollow(string pKey) {
            string _key = Func.Get_RealKey<AgentFollowViewModel>(pKey);
            AgentFollowViewModel _vm = ServiceLocator.Current.GetInstance<AgentFollowViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentFollowDtlViewModel AgentFollowDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentFollowDtlViewModel>(pKey);
            AgentFollowDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentFollowDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustomerDtlViewModel CustomerDtl(string pKey) {
            string _key = Func.Get_RealKey<CustomerDtlViewModel>(pKey);
            CustomerDtlViewModel _vm = ServiceLocator.Current.GetInstance<CustomerDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustomerLstViewModel CustomerLst(string pKey) {
            string _key = Func.Get_RealKey<CustomerLstViewModel>(pKey);
            CustomerLstViewModel _vm = ServiceLocator.Current.GetInstance<CustomerLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentContactLstViewModel AgentContactLst(string pKey) {
            string _key = Func.Get_RealKey<AgentContactLstViewModel>(pKey);
            AgentContactLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentContactLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentContactDtlViewModel AgentContactDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentContactDtlViewModel>(pKey);
            AgentContactDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentContactDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentRecentRemarkHisViewModel AgentRecentRemarkHis(string pKey) {
            string _key = Func.Get_RealKey<AgentRecentRemarkHisViewModel>(pKey);
            AgentRecentRemarkHisViewModel _vm = ServiceLocator.Current.GetInstance<AgentRecentRemarkHisViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static StaffFollowLstViewModel StaffFollowLst(string pKey) {
            string _key = Func.Get_RealKey<StaffFollowLstViewModel>(pKey);
            StaffFollowLstViewModel _vm = ServiceLocator.Current.GetInstance<StaffFollowLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static StaffFollowDtlViewModel StaffFollowDtl(string pKey) {
            string _key = Func.Get_RealKey<StaffFollowDtlViewModel>(pKey);
            StaffFollowDtlViewModel _vm = ServiceLocator.Current.GetInstance<StaffFollowDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static GroupMarkerSetLstViewModel GroupMarkerSet(string pKey) {
            string _key = Func.Get_RealKey<GroupMarkerSetLstViewModel>(pKey);
            GroupMarkerSetLstViewModel _vm = ServiceLocator.Current.GetInstance<GroupMarkerSetLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentIdentityLstViewModel AgentIdentityLst(string pKey) {
            string _key = Func.Get_RealKey<AgentIdentityLstViewModel>(pKey);
            AgentIdentityLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentIdentityLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static MDAccountDataTrackingViewModel MDAccountDataTracking(string pKey) {
            string _key = Func.Get_RealKey<MDAccountDataTrackingViewModel>(pKey);
            MDAccountDataTrackingViewModel _vm = ServiceLocator.Current.GetInstance<MDAccountDataTrackingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentSysIdentifyLstViewModel AgentSysIdentifyLst(string pKey) {
            string _key = Func.Get_RealKey<AgentSysIdentifyLstViewModel>(pKey);
            AgentSysIdentifyLstViewModel _vm = ServiceLocator.Current.GetInstance<AgentSysIdentifyLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentSysIdentifyDtlViewModel AgentSysIdentifyDtl(string pKey) {
            string _key = Func.Get_RealKey<AgentSysIdentifyDtlViewModel>(pKey);
            AgentSysIdentifyDtlViewModel _vm = ServiceLocator.Current.GetInstance<AgentSysIdentifyDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static Popup.PopupAgentContactListViewModel PopupAgentContactList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentContactListViewModel>(pKey);
            Popup.PopupAgentContactListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentContactListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopUpAgent_eCommunicationViewModel PopUpAgent_eCommunicationView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopUpAgent_eCommunicationViewModel>(pKey);
            Popup.PopUpAgent_eCommunicationViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopUpAgent_eCommunicationViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupMarkerCalculatorViewModel PopupMarkerCalculator(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupMarkerCalculatorViewModel>(pKey);
            Popup.PopupMarkerCalculatorViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupMarkerCalculatorViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopUpAgent_AgentFollowHistoryViewModel PopUpAgent_AgentFollowHistoryView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopUpAgent_AgentFollowHistoryViewModel>(pKey);
            Popup.PopUpAgent_AgentFollowHistoryViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopUpAgent_AgentFollowHistoryViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentSummary_DICJViewModel AgentSummary_DICJ(string pKey) {
            string _key = Func.Get_RealKey<AgentSummary_DICJViewModel>(pKey);
            AgentSummary_DICJViewModel _vm = ServiceLocator.Current.GetInstance<AgentSummary_DICJViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopUpIOURejectLogViewModel PopUpIOURejectLogView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopUpIOURejectLogViewModel>(pKey);
            Popup.PopUpIOURejectLogViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopUpIOURejectLogViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupIOURejectSMSPreviewViewModel PopupIOURejectSMSPreviewView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupIOURejectSMSPreviewViewModel>(pKey);
            Popup.PopupIOURejectSMSPreviewViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupIOURejectSMSPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentProfileViewModel AgentProfile(string pKey) {
            string _key = Func.Get_RealKey<AgentProfileViewModel>(pKey);
            AgentProfileViewModel _vm = ServiceLocator.Current.GetInstance<AgentProfileViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupAgentAccountTypeDtlViewModel PopupAgentAccountTypeDtl(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentAccountTypeDtlViewModel>(pKey);
            Popup.PopupAgentAccountTypeDtlViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentAccountTypeDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupAgentAccountTypeConfirmPreviewViewModel PopupAgentAccountTypeConfirmPreview(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentAccountTypeConfirmPreviewViewModel>(pKey);
            Popup.PopupAgentAccountTypeConfirmPreviewViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentAccountTypeConfirmPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopUpAgentAccTypeImportPreviewViewModel PopUpAgentAccTypeImportPreview(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopUpAgentAccTypeImportPreviewViewModel>(pKey);
            Popup.PopUpAgentAccTypeImportPreviewViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopUpAgentAccTypeImportPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentSMSMessageViewModel AgentSMSMessage(string pKey) {
            string _key = Func.Get_RealKey<AgentSMSMessageViewModel>(pKey);
            AgentSMSMessageViewModel _vm = ServiceLocator.Current.GetInstance<AgentSMSMessageViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static AgentSMSMessageWithTelViewModel AgentSMSMessageWithTel(string pKey) {
            string _key = Func.Get_RealKey<AgentSMSMessageWithTelViewModel>(pKey);
            AgentSMSMessageWithTelViewModel _vm = ServiceLocator.Current.GetInstance<AgentSMSMessageWithTelViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupAgentDtlLogChangeViewModel PopupAgentDtlLogChangeView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentDtlLogChangeViewModel>(pKey);
            Popup.PopupAgentDtlLogChangeViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentDtlLogChangeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CustomerManagementCefViewModel CustomerManagementCef(string pKey) {
            string _key = Func.Get_OrgTypeKey(typeof(CustomerManagementCefViewModel));
            CustomerManagementCefViewModel _vm = ServiceLocator.Current.GetInstance<CustomerManagementCefViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupAgentPrintCardViewModel PopupAgentPrintCard(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentPrintCardViewModel>(pKey);
            Popup.PopupAgentPrintCardViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentPrintCardViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.IAgentRepository>();
            SimpleIoc.Default.Unregister<AgentDtlViewModel>();
            SimpleIoc.Default.Unregister<AgentExtViewModel>();
            SimpleIoc.Default.Unregister<AgentLstViewModel>();
            SimpleIoc.Default.Unregister<AgentManagerViewModel>();
            SimpleIoc.Default.Unregister<AgentRemarkHisDtlViewModel>();
            SimpleIoc.Default.Unregister<AgentRemarkHisLstViewModel>();
            SimpleIoc.Default.Unregister<AgentSummarySearchViewModel>();
            SimpleIoc.Default.Unregister<AgentSummaryViewModel>();
            SimpleIoc.Default.Unregister<AgentSummaryMainViewModel>();
            SimpleIoc.Default.Unregister<CRMDashboardViewModel>();
            SimpleIoc.Default.Unregister<AgentExtMembershipViewModel>();
            SimpleIoc.Default.Unregister<BlackListLstViewModel>();
            SimpleIoc.Default.Unregister<BlackListDtlViewModel>();

            SimpleIoc.Default.Unregister<CustomerMergerDtlViewModel>();
            SimpleIoc.Default.Unregister<NewAgentCodeLstViewModel>();
            SimpleIoc.Default.Unregister<CustBlackListLstViewModel>();
            SimpleIoc.Default.Unregister<CustBlackListDtlViewModel>();
            SimpleIoc.Default.Unregister<BlackListImportLstViewModel>();
            SimpleIoc.Default.Unregister<BlackListImportDtlViewModel>();

            SimpleIoc.Default.Unregister<Popup.PreviewEnlargedImageViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupByCageItemViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAgentSummaryListViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAgentListViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupStoreCTransferToViewModel>();

            SimpleIoc.Default.Unregister<Popup.PopupDLAgentExpCreditListViewModel>();
            SimpleIoc.Default.Unregister<AgentJunketDtlViewModel>();
            SimpleIoc.Default.Unregister<AgentJunketSalesDtlViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupStoreCTransferToViewModel>();

            SimpleIoc.Default.Unregister<AgentExpCreditLstViewModel>();
            SimpleIoc.Default.Unregister<NewMemberCardLstViewModel>();

            SimpleIoc.Default.Unregister<RoveLstViewModel>();
            SimpleIoc.Default.Unregister<RoveDtlViewModel>();
            SimpleIoc.Default.Unregister<RoveTranMergerViewModel>();

            SimpleIoc.Default.Unregister<AgentFollowViewModel>();
            SimpleIoc.Default.Unregister<AgentFollowDtlViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAgentSummaryListV2ViewModel>();
            SimpleIoc.Default.Unregister<CustomerDtlViewModel>();
            SimpleIoc.Default.Unregister<CustomerLstViewModel>();

            SimpleIoc.Default.Unregister<AgentContactLstViewModel>();
            SimpleIoc.Default.Unregister<AgentContactDtlViewModel>();

            SimpleIoc.Default.Register<AgentRecentRemarkHisViewModel>();

            SimpleIoc.Default.Unregister<StaffFollowLstViewModel>();
            SimpleIoc.Default.Unregister<StaffFollowDtlViewModel>();
            SimpleIoc.Default.Unregister<GroupMarkerSetLstViewModel>();

            SimpleIoc.Default.Unregister<AgentIdentityLstViewModel>();

            SimpleIoc.Default.Unregister<MDAccountDataTrackingViewModel>();

            SimpleIoc.Default.Unregister<AgentSysIdentifyLstViewModel>();

            SimpleIoc.Default.Unregister<AgentSysIdentifyDtlViewModel>();



            SimpleIoc.Default.Unregister<Popup.PopupAgentContactListViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupMarkerCalculatorViewModel>();

            SimpleIoc.Default.Unregister<Popup.PopUpAgent_eCommunicationViewModel>();

            SimpleIoc.Default.Unregister<AgentSummary_DICJViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopUpIOURejectLogViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupIOURejectSMSPreviewViewModel>();
            SimpleIoc.Default.Unregister<AgentProfileViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAgentAccountTypeDtlViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAgentAccountTypeConfirmPreviewViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopUpAgentAccTypeImportPreviewViewModel>();
            SimpleIoc.Default.Unregister<AgentSMSMessageViewModel>();
            SimpleIoc.Default.Unregister<AgentSMSMessageWithTelViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAgentDtlLogChangeViewModel>();
            SimpleIoc.Default.Unregister<CustomerManagementCefViewModel>();
            SimpleIoc.Default.Unregister<View.Popup.PopupAgentPrintCardView>();
        }
    }
}
