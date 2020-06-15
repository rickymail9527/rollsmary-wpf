using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class ServiceCounterDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            if (__ucAgentVM != null) {
                __ucAgentVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }

        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                return __ucAgentVM ?? (__ucAgentVM = new UcAgentViewModel(FunctionCd) {
                    wAgentCodeText = Lang.txtStoreAgentCodeIn_Display,
                    wAgentCodeMinWidth = 160,
                    IsShowAgentRemark = false
                });
            }
        }

        private GetServiceCounterLstResult __oldServiceCounterResult = new GetServiceCounterLstResult { wStatus = 'A', wSeqNo = 1 };
        private GetServiceCounterLstResult __serviceCounterResult;
        public GetServiceCounterLstResult ServiceCounterResult {
            get { return __serviceCounterResult ?? (__serviceCounterResult = new GetServiceCounterLstResult { wStatus = 'A', wSeqNo = 1 }); }
            set { Set(() => ServiceCounterResult, ref __serviceCounterResult, value); }
        }

        private ObservableCollection<GetServiceCounterContactResult> __serviceCounterContactLst;
        public ObservableCollection<GetServiceCounterContactResult> ServiceCounterContactLst {
            get { return __serviceCounterContactLst; }
            set { Set(() => ServiceCounterContactLst, ref __serviceCounterContactLst, value); }
        }

        private ObservableCollection<Option> __rollexCompNoLst;
        public ObservableCollection<Option> RollexCompNoLst {
            get { return __rollexCompNoLst ?? (__rollexCompNoLst = new ObservableCollection<Option>()); }
            set { Set(() => RollexCompNoLst, ref __rollexCompNoLst, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst ?? (__regionLst = new ObservableCollection<Option>()); }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst ?? (__currencyLst = new ObservableCollection<Option>()); }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst ?? (__statusLst = new ObservableCollection<Option>()); }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedRollexComp;
        public Option SelectedRollexComp {
            get { return __selectedRollexComp; }
            set {
                Set(() => SelectedRollexComp, ref __selectedRollexComp, value);
                ServiceCounterResult.wRollexCompNo = (value?.Key).TryParse<int>();
            }
        }

        private string __rollexCompName;
        public string RollexCompName {
            get { return __rollexCompName; }
            set { Set(() => RollexCompName, ref __rollexCompName, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                ServiceCounterResult.wRegion = (value?.Key).IsNull(string.Empty);
                HotelLst = this.LoadHotelLst(ServiceCounterResult.wRegion);
            }
        }

        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set { Set(() => RegionName, ref __regionName, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                ServiceCounterResult.wDefaultHotelCode = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __hotelName;
        public string HotelName {
            get { return __hotelName; }
            set { Set(() => HotelName, ref __hotelName, value); }
        }

        private string __smsRoomID;
        public string SmsRoomID {
            get { return __smsRoomID; }
            set { Set(() => SmsRoomID, ref __smsRoomID, value); }
        }

        private int? __sequenceNo = 1;
        public int? SequenceNo {
            get { return __sequenceNo; }
            set { Set(() => SequenceNo, ref __sequenceNo, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __addContactCommand;
        public ICommand AddContactCommand {
            get { return __addContactCommand ?? (__addContactCommand = new RelayCommand(AddContact)); }
        }

        private ICommand __editContactCommand;
        public ICommand EditContactCommand {
            get { return __editContactCommand ?? (__editContactCommand = new RelayCommand<GetServiceCounterContactResult>(EditContact)); }
        }

        private ICommand __removeContactCommand;
        public ICommand RemoveContactCommand {
            get { return __removeContactCommand ?? (__removeContactCommand = new RelayCommand<GetServiceCounterContactResult>(RemoveContact)); }
        }
        #endregion

        #region CONSTRUCTOR
        public ServiceCounterDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SERVICECOUNTERDTL;
            ModuleTitle = "SERVICECOUNTERDTL";
            TitleName = Lang.typeSERVICECOUNTERDTDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var _lst = ParamIn.bData as ObservableCollection<GetServiceCounterLstResult>;

                SequenceNo = _lst?.Count > 0 ? _lst.Max(item => item.wSeqNo) + 1 : 1;
                ServiceCounterResult.wSeqNo = SequenceNo.Value;
                __oldServiceCounterResult.wSeqNo = SequenceNo.Value;

                ServiceCounterResult.wCurrCode = SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == LoginInfo.wServiceCounterRid)?.wCurrCode;
                ServiceCounterResult.wCurrCode = ServiceCounterResult.wCurrCode.IsNull("HKD");
                __oldServiceCounterResult.wCurrCode = ServiceCounterResult.wCurrCode;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldServiceCounterResult = ParamIn.bData as GetServiceCounterLstResult;

                if (__oldServiceCounterResult != null) {
                    ServiceCounterResult.RowID = __oldServiceCounterResult.RowID;
                    ServiceCounterResult.wCode = __oldServiceCounterResult.wCode;
                    ServiceCounterResult.wName = __oldServiceCounterResult.wName;
                    ServiceCounterResult.wSmsRoomID = __oldServiceCounterResult.wSmsRoomID;
                    ServiceCounterResult.wRegion = __oldServiceCounterResult.wRegion;
                    ServiceCounterResult.wDefaultHotelCode = __oldServiceCounterResult.wDefaultHotelCode;
                    ServiceCounterResult.wCurrCode = __oldServiceCounterResult.wCurrCode;
                    ServiceCounterResult.wRemark = __oldServiceCounterResult.wRemark;
                    ServiceCounterResult.wStatus = __oldServiceCounterResult.wStatus;
                    ServiceCounterResult.wRollexCompNo = __oldServiceCounterResult.wRollexCompNo;
                    ServiceCounterResult.wSeqNo = __oldServiceCounterResult.wSeqNo;
                    ServiceCounterResult.wAddress = __oldServiceCounterResult.wAddress;
                    ServiceCounterResult.wSMSName = __oldServiceCounterResult.wSMSName;
                    ServiceCounterResult.wTransferSMSName = __oldServiceCounterResult.wTransferSMSName;
                    ServiceCounterResult.wHandlingFee = __oldServiceCounterResult.wHandlingFee;
                    ServiceCounterResult.wStoreAgentCodeIn = __oldServiceCounterResult.wStoreAgentCodeIn;

                    UcAgentVM.IncludeTerminate = "Y";
                    UcAgentVM.wAgentCodeIn = __oldServiceCounterResult.wStoreAgentCodeIn;
                    UcAgentVM.IncludeTerminate = string.Empty;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldServiceCounterResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldServiceCounterResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldServiceCounterResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldServiceCounterResult.wUpdByCName;

                    SmsRoomID = ServiceCounterResult.wSmsRoomID.ToString();
                    SequenceNo = __oldServiceCounterResult.wSeqNo;

                    this.IsActive = __oldServiceCounterResult.wStatus == 'A';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            SelectedRegion = RegionLst.FirstOrDefault(item => item.Key == ServiceCounterResult.wRegion);
            SelectedHotel = HotelLst?.FirstOrDefault(item => item.Key == ServiceCounterResult.wDefaultHotelCode);
            SelectedRollexComp = RollexCompNoLst.FirstOrDefault(item => item.Key == ServiceCounterResult.wRollexCompNo.ToString());

            this.LoadServiceCounterContactLst(ServiceCounterResult.RowID);

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete())
                return false;

            if (string.IsNullOrWhiteSpace(ServiceCounterResult.wCode)) {
                ShowMessage(DialogType.Caution, Lang.wCode);
                return false;
            } else if (string.IsNullOrWhiteSpace(ServiceCounterResult.wName)) {
                ShowMessage(DialogType.Caution, Lang.wName);
                return false;
            } else if (string.IsNullOrWhiteSpace(ServiceCounterResult.wRegion)) {
                ShowMessage(DialogType.Caution, Lang.msgRegionError);
                return false;
            } else if (string.IsNullOrWhiteSpace(ServiceCounterResult.wCurrCode)) {
                ShowMessage(DialogType.Caution, Lang.wCurrCode);
                return false;
            } else if (SequenceNo.GetValueOrDefault() == 0) {
                ShowMessage(DialogType.Caution, Lang.wSeqNo);
                return false;
            } else if (!new[] { 'A', 'T' }.Contains(ServiceCounterResult.wStatus)) {
                ShowMessage(DialogType.Caution, Lang.wStatus);
                return false;
            } else if (ServiceCounterResult.wRollexCompNo <= 0) {
                ShowMessage(DialogType.Caution, Lang.msgRollexCompNoError);
                return false;
            } else if (UcAgentVM.wAgentCodeIn != "0" && !string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && UcAgentVM.AgentData.wType != "STORE") {
                ShowMessage(DialogType.Caution, Lang.msgStoreAgentCodeIn_DisplayError);
                return false;
            } else if (!string.IsNullOrWhiteSpace(SmsRoomID) && SmsRoomID.TryParse<int>() <= 0) {
                ShowMessage(DialogType.Caution, Lang.msgSMSRoomIDtPositiveNumber);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetServiceCounterRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetServiceCounterResult {
                            RowID = ServiceCounterResult.RowID,
                            wCode = ServiceCounterResult.wCode,
                            wName = ServiceCounterResult.wName,
                            wSmsRoomID = string.IsNullOrWhiteSpace(SmsRoomID) ? default(int?) : SmsRoomID.TryParse<int>(),
                            wRegion = ServiceCounterResult.wRegion,
                            wRollexCompNo = ServiceCounterResult.wRollexCompNo,
                            wDefaultHotelCode = ServiceCounterResult.wDefaultHotelCode,
                            wCurrCode = ServiceCounterResult.wCurrCode,
                            wRemark = ServiceCounterResult.wRemark,
                            wSeqNo = SequenceNo.Value,
                            wStoreAgentCodeIn = UcAgentVM.wAgentCodeIn.IsNull("0"),
                            wHandlingFee = ServiceCounterResult.wHandlingFee,
                            wStatus = ServiceCounterResult.wStatus,
                            wAddress = ServiceCounterResult.wAddress,
                            wSMSName = ServiceCounterResult.wSMSName,
                            wTransferSMSName = ServiceCounterResult.wTransferSMSName,
                            wUpdBy = pUpdBy
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetServiceCounter(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ParamIn.bActionType = ActionType.UPDATE;

                        ServiceCounterResult.RowID = _rp.wLst?.FirstOrDefault().RowID ?? 0;

                        __oldServiceCounterResult = RollsMary.Share.Utils.CloneObject(ServiceCounterResult) as GetServiceCounterLstResult;

                        //当服務櫃臺有更新，則要重新Load 服務櫃臺
                        CRM.Share.Global.OptionLst.ServiceCounterLst.Cleanup();

                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                        base.Run_SaveCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter", ParamIn.bActionType.ToString(), _rp.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter ", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareServiceCounterDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteContact(pParam.bData as GetServiceCounterContactResult);
        }
        #endregion

        #region LOAD DATA
        private async Task LoadDropDownData() {
            HotelLst = await Task.Run(() => this.LoadHotelLst(string.Empty));

            RegionLst.AddRange(LookupLst.Get("REGION").OrderBy(item => item.Title));
            CurrencyLst.AddRange(LookupLst.Get("CURRENCY", false));

            RollexCompNoLst.Add(new Option { Title = string.Empty, Key = "0" });
            RollexCompNoLst.AddRange(SysInfo.UcCompany?.Select(item => new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? item.wEName : item.wCName, Key = item.wCompNo.ToString() }));

            StatusLst.AddRange(CRMStatusOptionLst.Options.Select(result => new Option { Title = result.Title, Key = result.Key }));
        }

        private ObservableCollection<Option> LoadHotelLst(string region) {
            var _rp = CRM.Share.Global.OptionLst.HotelLst.Get(true);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wCode + "-" + item.wName, Key = item.wCode, wDescr = item.wRegion, IsEnabled = item.wRegion == region && item.wStatus == 'A' }));

            return _lst;
        }

        private async void LoadServiceCounterContactLst(long pSeriverCounterRID) {
            try {
                var _rt = new GetServiceCounterContactRt {
                    pSeriverCounterRID = pSeriverCounterRID,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => pSeriverCounterRID > 0 ? __repository.GetServiceCounterContact(_rt) : null);
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                    ServiceCounterContactLst = new ObservableCollection<GetServiceCounterContactResult>(_rp.wLst);
                } else {
                    ServiceCounterContactLst = new ObservableCollection<GetServiceCounterContactResult>();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }
        #endregion

        #region PRIVATE FUNCTION
        public void AddContact() {
            if (ServiceCounterResult.RowID > 0) {
                var _param = new ModelBase() {
                    bData = new GetServiceCounterContactResult { wSeriverCounterRid = ServiceCounterResult.RowID },
                    bActionType = ActionType.INSERT,
                    bFunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL
                };
                CreatePopup(typeof(ServiceCounterContactDtlView), string.Empty, _param, true, ActionType.INSERT);

                this.LoadServiceCounterContactLst(ServiceCounterResult.RowID);
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveServiceCounterFirst);
            }
        }

        private void EditContact(GetServiceCounterContactResult result) {
            var _param = new ModelBase() {
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL
            };
            CreatePopup(typeof(ServiceCounterContactDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.LoadServiceCounterContactLst(ServiceCounterResult.RowID);
        }

        private void RemoveContact(GetServiceCounterContactResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "SERVICECOUNTERCONTACTDTL");
            }
        }

        private async void OnDeleteContact(GetServiceCounterContactResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long pUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (pUpdBy <= 0)
                    throw new ArgumentException(Lang.global_msgMissActionCode);

                this.IsBusy = true;

                var _rt = new SetServiceCounterContactRt {
                    bActionType = 'D',
                    bNonceToken = Guid.NewGuid().ToString(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rt.pLst = new[] {
                    new SetServiceCounterContactResult {
                        RowID = result.RowID,
                        wIsUsingApp = 'N',
                        wUpdBy = pUpdBy,
                    }
                };

                var _rp = await Task.Run(() => __repository.SetServiceCounterContact(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Contact", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    this.LoadServiceCounterContactLst(ServiceCounterResult.RowID);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Contact", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private bool ValidateAutoComplete() {
            //RollexCompNo
            if (SelectedRollexComp == null && !string.IsNullOrWhiteSpace(RollexCompName)) {
                SelectedRollexComp = RollexCompNoLst?.FirstOrDefault(item => item.Title == RollexCompName);
                if (SelectedRollexComp == null) {
                    RollexCompName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wRollexCompNo));
                    return false;
                }
            }

            //地區
            if (SelectedRegion == null && !string.IsNullOrWhiteSpace(RegionName)) {
                SelectedRegion = RegionLst?.FirstOrDefault(item => item.Title == RegionName);
                if (SelectedRegion == null) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wRegion));
                    return false;
                }
            }

            //預設酒店編碼
            if (SelectedHotel == null && !string.IsNullOrWhiteSpace(HotelName)) {
                SelectedHotel = HotelLst?.FirstOrDefault(item => item.Title == HotelName);
                if (SelectedHotel == null) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wDefaultHotelCode));
                    return false;
                }
            }

            return true;
        }

        private bool CompareServiceCounterDtl() {
            if (ServiceCounterResult.wCode != __oldServiceCounterResult.wCode)
                return true;
            else if (ServiceCounterResult.wCurrCode != __oldServiceCounterResult.wCurrCode)
                return true;
            else if (ServiceCounterResult.wDefaultHotelCode != __oldServiceCounterResult.wDefaultHotelCode)
                return true;
            else if (ServiceCounterResult.wName != __oldServiceCounterResult.wName)
                return true;
            else if (ServiceCounterResult.wRegion != __oldServiceCounterResult.wRegion)
                return true;
            else if (ServiceCounterResult.wRemark != __oldServiceCounterResult.wRemark)
                return true;
            else if (ServiceCounterResult.wRollexCompNo != __oldServiceCounterResult.wRollexCompNo)
                return true;
            else if (SequenceNo != __oldServiceCounterResult.wSeqNo)
                return true;
            else if (ServiceCounterResult.wSmsRoomID != __oldServiceCounterResult.wSmsRoomID)
                return true;
            else if (ServiceCounterResult.wStatus != __oldServiceCounterResult.wStatus)
                return true;
            else if ((UcAgentVM.wAgentCodeIn.IsNull("0")) != __oldServiceCounterResult.wStoreAgentCodeIn)
                return true;
            else if (ServiceCounterResult.wHandlingFee != __oldServiceCounterResult.wHandlingFee)
                return true;
            else if (ServiceCounterResult.wSMSName != __oldServiceCounterResult.wSMSName)
                return true;
            else if (ServiceCounterResult.wTransferSMSName != __oldServiceCounterResult.wTransferSMSName)
                return true;

            return false;
        }
        #endregion
    }
}