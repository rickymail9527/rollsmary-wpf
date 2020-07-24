using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;


namespace RollsMary.Base.ViewModel {
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                //will change to design service
                SimpleIoc.Default.Register<Service.IBaseRepository, Service.BaseRepository>();

                SimpleIoc.Default.Register<Popup.PopupMDLeaveFollowReminderViewModel>();
                SimpleIoc.Default.Register<Popup.PopupActionByViewModel>();
                SimpleIoc.Default.Register<Popup.PopupBaseWindowViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIVRStatusViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIVRViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIVRActionVerifyRequestViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIVRDirectCallViewModel>();
                SimpleIoc.Default.Register<Popup.PopupListViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpMDCustomerTargetViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSMSPreviewViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTransferCentreViewModel>();
                SimpleIoc.Default.Register<Popup.PopupUploadFileViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCRMUploadFileViewModel>();
                SimpleIoc.Default.Register<SearchPanelConfigViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentRelateViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRemarkViewModel>();
                SimpleIoc.Default.Register<Popup.PopupFlowWindowViewModel>();
                SimpleIoc.Default.Register<Popup.PopupUserCardReaderViewModel>();
                SimpleIoc.Default.Register<Popup.PrintLayoutViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSMSOperationViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTransferAllTranViewModel>();
                SimpleIoc.Default.Register<Popup.PopupDevGridViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCentroidPersonCheckViewModel>();
                SimpleIoc.Default.Register<Popup.PopupMessageViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAddressViewModel>();
                SimpleIoc.Default.Register<Popup.PopupNameCardViewModel>();
                SimpleIoc.Default.Register<Popup.PopCustomerRemarkViewModel>();
                SimpleIoc.Default.Register<Popup.PopupDeviceSelectorViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCRMPreferenceProfileSettingViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCRMPreferenceProfileNewSettingViewModel>();


                SimpleIoc.Default.Register<CRMDashboard.UCMDAgentListViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDNewAssignListViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDTransferListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupScheduleInfoViewModel>();
                SimpleIoc.Default.Register<UserControls.CRMDashboard.UCMDAgentTripListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTeamMemberListViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDAgentListV2ViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDAgentListV3ViewModel>();
                SimpleIoc.Default.Register<Popup.PopupExpenseSMSPreviewViewModel>();
                SimpleIoc.Default.Register<Popup.PopupModifyBenefitsViewModel>();

                //   SimpleIoc.Default.Register<UserControls.UcAgentViewV2Model>();

                SimpleIoc.Default.Register<Popup.PopupMessageQRCodeViewModel>();
                SimpleIoc.Default.Register<Popup.PopupMessageQRCodeV2ViewModel>();

            } else {
                SimpleIoc.Default.Register<Service.IBaseRepository, Service.BaseRepository>();

                SimpleIoc.Default.Register<Popup.PopupMDLeaveFollowReminderViewModel>();
                SimpleIoc.Default.Register<Popup.PopupActionByViewModel>();
                SimpleIoc.Default.Register<Popup.PopupBaseWindowViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIVRStatusViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIVRViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIVRActionVerifyRequestViewModel>();
                SimpleIoc.Default.Register<Popup.PopupListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupIVRDirectCallViewModel>();
                SimpleIoc.Default.Register<Popup.PopUpMDCustomerTargetViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSMSPreviewViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTransferCentreViewModel>();
                SimpleIoc.Default.Register<Popup.PopupUploadFileViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCRMUploadFileViewModel>();
                SimpleIoc.Default.Register<SearchPanelConfigViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAgentRelateViewModel>();
                SimpleIoc.Default.Register<Popup.PopupRemarkViewModel>();
                SimpleIoc.Default.Register<Popup.PopupFlowWindowViewModel>();
                SimpleIoc.Default.Register<Popup.PopupUserCardReaderViewModel>();
                SimpleIoc.Default.Register<Popup.PrintLayoutViewModel>();
                SimpleIoc.Default.Register<Popup.PopupSMSOperationViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTransferAllTranViewModel>();
                SimpleIoc.Default.Register<Popup.PopupDevGridViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCentroidPersonCheckViewModel>();
                SimpleIoc.Default.Register<Popup.PopupMessageViewModel>();
                SimpleIoc.Default.Register<Popup.PopupAddressViewModel>();
                SimpleIoc.Default.Register<Popup.PopupNameCardViewModel>();
                SimpleIoc.Default.Register<Popup.PrintLayoutViewModel>();
                SimpleIoc.Default.Register<Popup.PopCustomerRemarkViewModel>();
                SimpleIoc.Default.Register<Popup.PopupDeviceSelectorViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDAgentListViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDNewAssignListViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDTransferListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupScheduleInfoViewModel>();
                SimpleIoc.Default.Register<UserControls.CRMDashboard.UCMDAgentTripListViewModel>();
                SimpleIoc.Default.Register<Popup.PopupTeamMemberListViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDAgentListV2ViewModel>();
                SimpleIoc.Default.Register<CRMDashboard.UCMDAgentListV3ViewModel>();
                SimpleIoc.Default.Register<Popup.PopupExpenseSMSPreviewViewModel>();
                SimpleIoc.Default.Register<Popup.PopupModifyBenefitsViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCRMPreferenceProfileSettingViewModel>();
                SimpleIoc.Default.Register<Popup.PopupCRMPreferenceProfileNewSettingViewModel>();
                //   SimpleIoc.Default.Register<UserControls.UcAgentViewV2Model>();

                SimpleIoc.Default.Register<Popup.PopupMessageQRCodeViewModel>();
                SimpleIoc.Default.Register<Popup.PopupMessageQRCodeV2ViewModel>();

            }
        }


        public static Popup.PopupActionByViewModel PopupActionBy(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupActionByViewModel>(pKey);
            Popup.PopupActionByViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupActionByViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupBaseWindowViewModel PopupBaseWindow(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupBaseWindowViewModel>(pKey);
            Popup.PopupBaseWindowViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupBaseWindowViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupMDLeaveFollowReminderViewModel PopupMDLeaveFollowReminderView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupMDLeaveFollowReminderViewModel>(pKey);
            Popup.PopupMDLeaveFollowReminderViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupMDLeaveFollowReminderViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupIVRStatusViewModel PopupIVRStatus(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupIVRStatusViewModel>(pKey);
            Popup.PopupIVRStatusViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupIVRStatusViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupIVRViewModel PopupIVR(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupIVRViewModel>(pKey);
            Popup.PopupIVRViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupIVRViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupIVRActionVerifyRequestViewModel PopupIVRActionVerifyRequest(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupIVRActionVerifyRequestViewModel>(pKey);
            Popup.PopupIVRActionVerifyRequestViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupIVRActionVerifyRequestViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupIVRDirectCallViewModel PopupIVRDirectCall(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupIVRDirectCallViewModel>(pKey);
            Popup.PopupIVRDirectCallViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupIVRDirectCallViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopUpMDCustomerTargetViewModel PopUpMDCustomerTarget(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupListViewModel>(pKey);
            Popup.PopUpMDCustomerTargetViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopUpMDCustomerTargetViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupListViewModel PopupList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupListViewModel>(pKey);
            Popup.PopupListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupExpenseSMSPreviewViewModel PopupExpenseSMSPreviewView(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupExpenseSMSPreviewViewModel>(pKey);
            Popup.PopupExpenseSMSPreviewViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupExpenseSMSPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSMSPreviewViewModel PopupSMSPreview(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSMSPreviewViewModel>(pKey);
            Popup.PopupSMSPreviewViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSMSPreviewViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupTransferCentreViewModel PopupTransferCentre(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupTransferCentreViewModel>(pKey);
            Popup.PopupTransferCentreViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupTransferCentreViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupUserCardReaderViewModel PopupUserCardReader(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupUserCardReaderViewModel>(pKey);
            Popup.PopupUserCardReaderViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupUserCardReaderViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupUploadFileViewModel PopupUploadFile(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupUploadFileViewModel>(pKey);
            Popup.PopupUploadFileViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupUploadFileViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupCRMUploadFileViewModel PopupCRMUploadFile(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupCRMUploadFileViewModel>(pKey);
            Popup.PopupCRMUploadFileViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupCRMUploadFileViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static SearchPanelConfigViewModel SearchPanelConfig(string pKey) {
            string _key = Func.Get_RealKey<SearchPanelConfigViewModel>(pKey);
            SearchPanelConfigViewModel _vm = ServiceLocator.Current.GetInstance<SearchPanelConfigViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupAgentRelateViewModel PopupAgentRelate(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAgentRelateViewModel>(pKey);
            Popup.PopupAgentRelateViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAgentRelateViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupRemarkViewModel PopupRemark(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupRemarkViewModel>(pKey);
            Popup.PopupRemarkViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupRemarkViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupFlowWindowViewModel PopupFlowWindow(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupFlowWindowViewModel>(pKey);
            Popup.PopupFlowWindowViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupFlowWindowViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PrintLayoutViewModel PrintLayout(string pKey) {
            string _key = Func.Get_RealKey<Popup.PrintLayoutViewModel>(pKey);
            Popup.PrintLayoutViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PrintLayoutViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupSMSOperationViewModel PopupSMSOperation(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupSMSOperationViewModel>(pKey);
            Popup.PopupSMSOperationViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupSMSOperationViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupTransferAllTranViewModel PopupTransferAllTran(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupTransferAllTranViewModel>(pKey);
            Popup.PopupTransferAllTranViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupTransferAllTranViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupDevGridViewModel PopupDevGrid(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupDevGridViewModel>(pKey);
            Popup.PopupDevGridViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupDevGridViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupDevGridViewModel PopupDevTreeList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupDevGridViewModel>(pKey);
            Popup.PopupDevGridViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupDevGridViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupCentroidPersonCheckViewModel PopupCentroidPersonCheck(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupCentroidPersonCheckViewModel>(pKey);
            Popup.PopupCentroidPersonCheckViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupCentroidPersonCheckViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupMessageViewModel PopupMessage(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupMessageViewModel>(pKey);
            Popup.PopupMessageViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupMessageViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupAddressViewModel PopupAddress(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupAddressViewModel>(pKey);
            Popup.PopupAddressViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupAddressViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupNameCardViewModel PopupNameCard(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupNameCardViewModel>(pKey);
            Popup.PopupNameCardViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupNameCardViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopCustomerRemarkViewModel PopupCustomerRemark(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopCustomerRemarkViewModel>(pKey);
            Popup.PopCustomerRemarkViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopCustomerRemarkViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupDeviceSelectorViewModel PopupDeviceSelector(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupDeviceSelectorViewModel>(pKey);
            Popup.PopupDeviceSelectorViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupDeviceSelectorViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;

        }

        public static Popup.PopupScheduleInfoViewModel PopupScheduleInfo(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupScheduleInfoViewModel>(pKey);
            Popup.PopupScheduleInfoViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupScheduleInfoViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }


        public static CRMDashboard.UCMDAgentListViewModel UCMDAgentList(string pKey) {
            string _key = Func.Get_RealKey<CRMDashboard.UCMDAgentListViewModel>(pKey);
            CRMDashboard.UCMDAgentListViewModel _vm = ServiceLocator.Current.GetInstance<CRMDashboard.UCMDAgentListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CRMDashboard.UCMDNewAssignListViewModel UCMDNewAssignList(string pKey) {
            string _key = Func.Get_RealKey<CRMDashboard.UCMDNewAssignListViewModel>(pKey);
            CRMDashboard.UCMDNewAssignListViewModel _vm = ServiceLocator.Current.GetInstance<CRMDashboard.UCMDNewAssignListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CRMDashboard.UCMDTransferListViewModel UCMDTransferList(string pKey) {
            string _key = Func.Get_RealKey<CRMDashboard.UCMDTransferListViewModel>(pKey);
            CRMDashboard.UCMDTransferListViewModel _vm = ServiceLocator.Current.GetInstance<CRMDashboard.UCMDTransferListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupTeamMemberListViewModel PopupTeamMemberList(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupTeamMemberListViewModel>(pKey);
            Popup.PopupTeamMemberListViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupTeamMemberListViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CRMDashboard.UCMDAgentListV2ViewModel UCMDAgentListV2(string pKey) {
            string _key = Func.Get_RealKey<CRMDashboard.UCMDAgentListV2ViewModel>(pKey);
            CRMDashboard.UCMDAgentListV2ViewModel _vm = ServiceLocator.Current.GetInstance<CRMDashboard.UCMDAgentListV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static CRMDashboard.UCMDAgentListV3ViewModel UCMDAgentListV3(string pKey) {
            string _key = Func.Get_RealKey<CRMDashboard.UCMDAgentListV2ViewModel>(pKey);
            CRMDashboard.UCMDAgentListV3ViewModel _vm = ServiceLocator.Current.GetInstance<CRMDashboard.UCMDAgentListV3ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupModifyBenefitsViewModel PopupModifyBenefits(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupModifyBenefitsViewModel>(pKey);
            Popup.PopupModifyBenefitsViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupModifyBenefitsViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        //public static UserControls.UcAgentViewV2Model UcAgentViewV2(string pKey) {
        //    string _key = Func.Get_RealKey<UserControls.UcAgentViewV2Model>(pKey);
        //    UserControls.UcAgentViewV2Model _vm = ServiceLocator.Current.GetInstance<UserControls.UcAgentViewV2Model>(_key);
        //    _vm.TypeKey = _key;
        //    return _vm;
        //}


        public static Popup.PopupMessageQRCodeViewModel PopupMessageQRCode(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupMessageQRCodeViewModel>(pKey);
            Popup.PopupMessageQRCodeViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupMessageQRCodeViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupCRMPreferenceProfileSettingViewModel PopupCRMPreferenceProfileSettingView(string pKey)
        {
            string _key = Func.Get_RealKey<Popup.PopupCRMPreferenceProfileSettingViewModel>(pKey);
            Popup.PopupCRMPreferenceProfileSettingViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupCRMPreferenceProfileSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        public static Popup.PopupCRMPreferenceProfileNewSettingViewModel PopupCRMPreferenceProfileNewSettingView(string pKey)
        {
            string _key = Func.Get_RealKey<Popup.PopupCRMPreferenceProfileNewSettingViewModel>(pKey);
            Popup.PopupCRMPreferenceProfileNewSettingViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupCRMPreferenceProfileNewSettingViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static Popup.PopupMessageQRCodeV2ViewModel PopupMessageQRCodeV2(string pKey) {
            string _key = Func.Get_RealKey<Popup.PopupMessageQRCodeV2ViewModel>(pKey);
            Popup.PopupMessageQRCodeV2ViewModel _vm = ServiceLocator.Current.GetInstance<Popup.PopupMessageQRCodeV2ViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        public static void Cleanup() {
            SimpleIoc.Default.Unregister<Service.BaseRepository>();

            SimpleIoc.Default.Unregister<Popup.PopupMDLeaveFollowReminderViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupActionByViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupBaseWindowViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupIVRStatusViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupIVRViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupIVRActionVerifyRequestViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupIVRDirectCallViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupListViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopUpMDCustomerTargetViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSMSPreviewViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupTransferCentreViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupUploadFileViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupCRMUploadFileViewModel>();
            SimpleIoc.Default.Unregister<SearchPanelConfigViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAgentRelateViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupRemarkViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupFlowWindowViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupUserCardReaderViewModel>();
            SimpleIoc.Default.Unregister<Popup.PrintLayoutViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupSMSOperationViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupTransferAllTranViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupDevGridViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupCentroidPersonCheckViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupMessageViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupAddressViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupNameCardViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopCustomerRemarkViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupDeviceSelectorViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupScheduleInfoViewModel>();
            SimpleIoc.Default.Unregister<CRMDashboard.UCMDAgentListViewModel>();
            SimpleIoc.Default.Unregister<CRMDashboard.UCMDNewAssignListViewModel>();
            SimpleIoc.Default.Unregister<CRMDashboard.UCMDTransferListViewModel>();
            SimpleIoc.Default.Unregister<UserControls.CRMDashboard.UCMDAgentTripListViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupTeamMemberListViewModel>();
            SimpleIoc.Default.Unregister<CRMDashboard.UCMDAgentListV2ViewModel>();
            SimpleIoc.Default.Unregister<CRMDashboard.UCMDAgentListV3ViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupExpenseSMSPreviewViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupModifyBenefitsViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupCRMPreferenceProfileSettingViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupCRMPreferenceProfileNewSettingViewModel>();
            //     SimpleIoc.Default.Unregister<UserControls.UcAgentViewV2Model>();


            SimpleIoc.Default.Unregister<Popup.PopupMessageQRCodeViewModel>();
            SimpleIoc.Default.Unregister<Popup.PopupMessageQRCodeV2ViewModel>();

        }
    }
}