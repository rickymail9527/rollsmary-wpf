using CRM.Master.MasterService;
using CRM.Master.Provider;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {

    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class ServiceCounterDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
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

        private char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private ICommand __addContactDetailCmd;
        public ICommand AddContactDetailCmd {
            get {
                if (__addContactDetailCmd == null) {
                    __addContactDetailCmd = new RelayCommand(() => AddContactDetail());
                }
                return __addContactDetailCmd;
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private ObservableCollection<Option> __hotelCodeLst;
        public ObservableCollection<Option> HotelCodeLst {
            get { return this.__hotelCodeLst; }
            set {
                Set(() => HotelCodeLst, ref __hotelCodeLst, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
            }
        }

        private IMasterRepository __repository;

        private ObservableCollection<Option> __rollexCompNoLst;
        public ObservableCollection<Option> RollexCompNoLst {
            get { return this.__rollexCompNoLst; }
            set {
                Set(() => RollexCompNoLst, ref __rollexCompNoLst, value);
            }
        }

        private ObservableCollection<Option> __roomsIDLst;
        public ObservableCollection<Option> RoomsIDLst {
            get { return this.__roomsIDLst; }
            set {
                Set(() => RoomsIDLst, ref __roomsIDLst, value);
            }
        }

        private Option __selectedHotelCode;
        public Option SelectedHotelCode {
            get { return this.__selectedHotelCode; }
            set {
                Set(() => SelectedHotelCode, ref __selectedHotelCode, value);
                if (ServiceCounterResultData != null) { ServiceCounterResultData.wDefaultHotelCode = value != null ? value.Key : string.Empty; }
            }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get {
                return __selectedRegion;
            }
            set {
                Set(() => SelectedRegion, ref __selectedRegion, value);
                if (ServiceCounterResultData != null) {
                    ServiceCounterResultData.wRegion = value != null ? value.Key : string.Empty;
                }
                HotelLstSuggestionProvider.LoadData(ServiceCounterResultData.wRegion);
            }
        }

        private Option __selectedRollexComp;
        public Option SelectedRollexComp {
            get {
                return __selectedRollexComp;
            }
            set {
                Set(() => SelectedRollexComp, ref __selectedRollexComp, value);
                if (ServiceCounterResultData != null) {
                    ServiceCounterResultData.wRollexCompNo = value != null ? Convert.ToInt32(value.Key) : 0;
                }
            }
        }

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
            }
        }
        private string __rollexCompName;
        public string RollexCompName {
            get { return __rollexCompName; }
            set {
                Set(() => RollexCompName, ref __rollexCompName, value);
            }
        }
        private string __regionName;
        public string RegionName {
            get { return __regionName; }
            set {
                Set(() => RegionName, ref __regionName, value);
            }
        }
        private string __hotelCodeName;
        public string HotelCodeName {
            get { return __hotelCodeName; }
            set {
                Set(() => HotelCodeName, ref __hotelCodeName, value);
            }
        }

        private string _smsRoomID;
        public string SmsRoomID {
            get { return _smsRoomID; }
            set { Set(() => SmsRoomID, ref _smsRoomID, value); }
        }

        private ObservableCollection<GetServiceCounterContactResult> __ServiceCounterContactData;
        public ObservableCollection<GetServiceCounterContactResult> ServiceCounterContactData {
            get { return __ServiceCounterContactData; }
            set { Set(() => ServiceCounterContactData, ref __ServiceCounterContactData, value); }
        }

        private GetServiceCounterResult __ServiceCounterResultData;
        public GetServiceCounterResult ServiceCounterResultData {
            get { return __ServiceCounterResultData; }
            set {
                Set(() => ServiceCounterResultData, ref __ServiceCounterResultData, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(FunctionCd);
                    __ucAgentVM.wAgentCodeText = Lang.txtStoreAgentCodeIn_Display;
                    __ucAgentVM.wAgentCodeMinWidth = 160;
                    __ucAgentVM.IsShowAgentRemark = false;
                }
                return __ucAgentVM;
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private HotelCodeSuggestionProvider _hotelLstSuggestionProvider;
        public HotelCodeSuggestionProvider HotelLstSuggestionProvider {
            get { return _hotelLstSuggestionProvider ?? (_hotelLstSuggestionProvider = new HotelCodeSuggestionProvider()); }
        }


        private ICommand _editServiceCounterContact;
        public ICommand editServiceCounterContact {
            get {
                if (_editServiceCounterContact == null) {
                    _editServiceCounterContact = new RelayCommand<object>((param) => EditServiceCounterContact(param));
                }
                return _editServiceCounterContact;
            }
        }

        private GetServiceCounterResult __oldServiceCounterResult;

        private ICommand __removeServiceCounterContact;
        public ICommand removeServiceCounterContact {
            get {
                if (__removeServiceCounterContact == null)
                    __removeServiceCounterContact = new RelayCommand<object>((param) => RemoveServiceCounterContact(param));
                return __removeServiceCounterContact;
            }
        }

        public ServiceCounterDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            // _coreRepository = cRepository;
        }

        private bool CompareServiceCounterDtl() {
            if (ServiceCounterResultData.wCode != __oldServiceCounterResult.wCode)
                return true;
            else if (ServiceCounterResultData.wCurrCode != __oldServiceCounterResult.wCurrCode)
                return true;
            else if (ServiceCounterResultData.wDefaultHotelCode != __oldServiceCounterResult.wDefaultHotelCode)
                return true;
            else if (ServiceCounterResultData.wName != __oldServiceCounterResult.wName)
                return true;
            else if (ServiceCounterResultData.wRegion != __oldServiceCounterResult.wRegion)
                return true;
            else if (ServiceCounterResultData.wRemark != __oldServiceCounterResult.wRemark)
                return true;
            else if (ServiceCounterResultData.wRollexCompNo != __oldServiceCounterResult.wRollexCompNo)
                return true;
            else if (SequenceNo != __oldServiceCounterResult.wSeqNo)
                return true;
            else if (ServiceCounterResultData.wSmsRoomID != __oldServiceCounterResult.wSmsRoomID)
                return true;
            else if (ServiceCounterResultData.wStatus != __oldServiceCounterResult.wStatus)
                return true;
            else if ((UcAgentVM.wAgentCodeIn ?? "0") != __oldServiceCounterResult.wStoreAgentCodeIn)
                return true;
            else if (ServiceCounterResultData.wHandlingFee != __oldServiceCounterResult.wHandlingFee)
                return true;
            else if (ServiceCounterResultData.wSMSName != __oldServiceCounterResult.wSMSName)
                return true;
            else if (ServiceCounterResultData.wTransferSMSName != __oldServiceCounterResult.wTransferSMSName)
                return true;

            return false;
        }

        private void EditServiceCounterContact(object pRecord) {
            GetServiceCounterContactResult _result = pRecord as GetServiceCounterContactResult;

            ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL };

            IsDirty = CreatePopup(typeof(ServiceCounterContactDtlView), "", _param, true, ActionType.UPDATE);
            // LoadServiceCounterContactData();
        }

        private void LoadData() {
            IsBusy = true;
            try {
                RegionLst = new ObservableCollection<Option>(Helper.Utils.GetLookupList("REGION").OrderBy(i => i.Title));
                CurrencyLst = Helper.Utils.GetLookupList("CURRENCY", false);

                ObservableCollection<Option> _roomIDList = new ObservableCollection<Option>();
                _roomIDList.Add(new Option { Title = "1", Key = "1" });
                _roomIDList.Add(new Option { Title = "2", Key = "2" });
                RoomsIDLst = _roomIDList;

                ObservableCollection<Option> _rollexCompNoList = new ObservableCollection<Option>();
                _rollexCompNoList.Add(new Option { Title = string.Empty, Key = "0" });
                if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                    foreach (UcCompanyModel result in SysInfo.UcCompany.ToList())
                        if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                            _rollexCompNoList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                        } else {
                            _rollexCompNoList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                        }
                }
                RollexCompNoLst = _rollexCompNoList;

                ObservableCollection<Option> _statusList = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    _statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                StatusLst = _statusList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

            if (ServiceCounterResultData.RowID != 0) {
                LoadServiceCounterContactData();
            }
        }

        private async void LoadServiceCounterContactData() {
            IsBusy = true;
            try {
                GetServiceCounterContactRp _u = await __repository.GetServiceCounterContactAsync(new GetServiceCounterContactRt {
                    wSeriverCounterRid = ServiceCounterResultData.RowID,
                    bIp = LoginInfo.wCurrentIp
                });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    ServiceCounterContactData = new ObservableCollection<GetServiceCounterContactResult>(_u.wLst);
                } else {
                    ServiceCounterContactData = new ObservableCollection<GetServiceCounterContactResult>();
                    //ShowMessage(DialogType.Information, string.Format("{1} - {0}", Lang.wServiceCounterContact, Lang.global_msgNoRecord));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStrCounterContactRecord(ModelBase pRtn) {
            if (pRtn.bActionType == ActionType.INSERT) {
                if (ServiceCounterContactData == null)
                    ServiceCounterContactData = new ObservableCollection<GetServiceCounterContactResult>();
                ServiceCounterContactData.Add(pRtn.bData as GetServiceCounterContactResult);
            } else if (pRtn.bActionType == ActionType.UPDATE) {
                GetServiceCounterContactResult _temp = pRtn.bData as GetServiceCounterContactResult;
                if (ServiceCounterContactData != null) {
                    var q = ServiceCounterContactData.ToList().IndexOf(ServiceCounterContactData.Where(obj => obj.RowID == _temp.RowID).FirstOrDefault());
                    if (q > -1) {
                        ServiceCounterContactData.RemoveAt(q);
                        ServiceCounterContactData.Add(_temp);
                    }
                }
            }
        }

        private void OnDeleteData(GetServiceCounterContactResult pRecord) {
            IsBusy = true;
            try {
                GetServiceCounterContactResult _result = pRecord;
                bool isDeleted = ServiceCounterContactData.Remove(_result);
                IsDirty = true;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Contact Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void RemoveServiceCounterContact(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "SERVICECOUNTERCONTACTDTL");
            }
            // LoadServiceCounterContactData();
        }

        private SetServiceCounterContactResult[] SetServiceCounterContacts(long pStrCounterId) {
            GetServiceCounterContactRp _u = __repository.GetServiceCounterContact(new GetServiceCounterContactRt {
                wSeriverCounterRid = pStrCounterId,
                bIp = LoginInfo.wCurrentIp
            });

            List<SetServiceCounterContactResult> _pLst = new List<SetServiceCounterContactResult>();

            foreach (GetServiceCounterContactResult item in _u.wLst) {
                _pLst.Add(new SetServiceCounterContactResult {
                    RowID = item.RowID,
                    wSeriverCounterRid = item.wSeriverCounterRid,
                    wDepartmentCode = item.wDepartmentCode,
                    wContactType = item.wContactType,
                    wTel = item.wTel,
                    wEmail = item.wEmail,
                    wIsUsingApp = item.wIsUsingApp,
                    wSeqNo = item.wSeqNo,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                });
            }
            return _pLst.ToArray();
        }

        private SetServiceCounterContactResult[] SetServiceCounterContacts() {
            List<SetServiceCounterContactResult> _pLst = new List<SetServiceCounterContactResult>();

            foreach (GetServiceCounterContactResult item in ServiceCounterContactData) {
                _pLst.Add(new SetServiceCounterContactResult {
                    RowID = item.RowID,
                    wSeriverCounterRid = item.wSeriverCounterRid,
                    wDepartmentCode = item.wDepartmentCode,
                    wContactType = item.wContactType,
                    wTel = item.wTel,
                    wEmail = item.wEmail,
                    wIsUsingApp = item.wIsUsingApp,
                    wSeqNo = item.wSeqNo,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                });
            }
            return _pLst.ToArray();
        }

        public void AddContactDetail() {
            if (ServiceCounterResultData.RowID > 0) {
                GetServiceCounterContactResult _result = new GetServiceCounterContactResult();
                ModelBase _param = new ModelBase() { bData = _result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL };

                bool isNewAdd = CreatePopup(typeof(ServiceCounterContactDtlView), "", _param, true, ActionType.INSERT);
                if (isNewAdd)
                    IsDirty = true;
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveServiceCounterFirst);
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

        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;

            if (string.IsNullOrEmpty(ServiceCounterResultData.wCode) || ServiceCounterResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounter, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(ServiceCounterResultData.wName) || ServiceCounterResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounter, " " + Lang.wName)));
                return false;
            } else if (string.IsNullOrEmpty(ServiceCounterResultData.wRegion) || ServiceCounterResultData.wRegion.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wServiceCounter, " " + Lang.msgRegionError)));
                return false;
            } else if (string.IsNullOrEmpty(ServiceCounterResultData.wCurrCode) || ServiceCounterResultData.wCurrCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounter, " " + Lang.wCurrCode)));
                return false;
            } else if (SequenceNo == null || SequenceNo.Equals(0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounter, " " + Lang.wSeqNo)));
                return false;
            } else if (string.IsNullOrEmpty(ServiceCounterResultData.wSeqNo.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounter, " " + Lang.wSeqNo)));
                return false;
            } else if (ServiceCounterResultData.wStatus == '\0') {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wServiceCounter, " " + Lang.wStatus)));
                return false;
            } else if (ServiceCounterResultData.wRollexCompNo <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wServiceCounter, " " + Lang.msgRollexCompNoError)));
                return false;
            } else if (UcAgentVM.wAgentCodeIn != "0" && !string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && UcAgentVM.AgentData.wType != "STORE") {
                ShowMessage(DialogType.Caution, Lang.msgStoreAgentCodeIn_DisplayError);
                return false;
            } else if (!string.IsNullOrEmpty(SmsRoomID)) {
                int temSmsRoomID = 0;
                bool _flag = int.TryParse(SmsRoomID, out temSmsRoomID);
                if (!_flag || temSmsRoomID <= 0) {
                    ShowMessage(DialogType.Caution, Lang.msgSMSRoomIDtPositiveNumber);
                    return false;
                }

            }

            return base.Before_SaveCommand();
        }
        private bool ValidateAutoComplete() {
            //RollexCompNo
            if (SelectedRollexComp == null) {
                if (!string.IsNullOrWhiteSpace(RollexCompName) && RollexCompNoLst != null && RollexCompNoLst.Count > 0) {
                    if (RollexCompNoLst.Where(obj => obj.Title == RollexCompName).ToList().Count == 0) {
                        RollexCompName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRollexCompNo)));
                        return false;
                    } else {
                        SelectedRollexComp = RollexCompNoLst.Where(dl => dl.Title == RollexCompName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RollexCompName) && (RollexCompNoLst == null || RollexCompNoLst.Count == 0)) {
                    RollexCompName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRollexCompNo)));
                    return false;
                }
            }
            //地區
            if (SelectedRegion == null) {
                if (!string.IsNullOrWhiteSpace(RegionName) && RegionLst != null && RegionLst.Count > 0) {
                    if (RegionLst.Where(obj => obj.Title == RegionName).ToList().Count == 0) {
                        RegionName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRegion)));
                        return false;
                    } else {
                        SelectedRegion = RegionLst.Where(dl => dl.Title == RegionName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RegionName) && (RegionLst == null || RegionLst.Count == 0)) {
                    RegionName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wRegion)));
                    return false;
                }
            }
            //預設酒店編碼
            if (SelectedHotelCode == null) {
                if (!string.IsNullOrWhiteSpace(HotelCodeName) && HotelCodeLst != null && HotelCodeLst.Count > 0) {
                    if (HotelCodeLst.Where(obj => obj.Title == HotelCodeName).ToList().Count == 0) {
                        HotelCodeName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDefaultHotelCode)));
                        return false;
                    } else {
                        SelectedHotelCode = HotelCodeLst.Where(dl => dl.Title == HotelCodeName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelCodeName) && (HotelCodeLst == null || HotelCodeLst.Count == 0)) {
                    HotelCodeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDefaultHotelCode)));
                    return false;
                }
            }
            return true;
        }
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null) {
                if (string.Equals(pFunctionCd, "SERVICECOUNTERCONTACTDTL")) {
                    LoadStrCounterContactRecord(pRtn);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);

            ServiceCounterResultData = new GetServiceCounterResult();
            __oldServiceCounterResult = new GetServiceCounterResult();
            IsActive = true;
            ServiceCounterResultData.wStatus = (char)Status.Active;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetServiceCounterResult _serviceCounterResult = ParamIn.bData as GetServiceCounterResult;
                __oldServiceCounterResult = ParamIn.bData as GetServiceCounterResult;
                if (_serviceCounterResult != null) {
                    if (_serviceCounterResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    UcUpdatedbyVM.wUpdByCName = _serviceCounterResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _serviceCounterResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _serviceCounterResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _serviceCounterResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    ServiceCounterResultData.RowID = _serviceCounterResult.RowID;
                    ServiceCounterResultData.wCode = _serviceCounterResult.wCode;
                    ServiceCounterResultData.wName = _serviceCounterResult.wName;
                    ServiceCounterResultData.wSmsRoomID = _serviceCounterResult.wSmsRoomID;
                    SmsRoomID = ServiceCounterResultData.wSmsRoomID.ToString();
                    ServiceCounterResultData.wRegion = _serviceCounterResult.wRegion;
                    //if (RegionLst != null && RegionLst.Count > 0 && ServiceCounterResultData.wRegion != null) {
                    //    SelectedRegion = RegionLst.Where(obj => obj.Key == ServiceCounterResultData.wRegion).FirstOrDefault();
                    //}
                    ServiceCounterResultData.wDefaultHotelCode = _serviceCounterResult.wDefaultHotelCode;
                    ServiceCounterResultData.wCurrCode = _serviceCounterResult.wCurrCode;
                    ServiceCounterResultData.wRemark = _serviceCounterResult.wRemark;
                    ServiceCounterResultData.wStatus = _serviceCounterResult.wStatus;
                    ServiceCounterResultData.wRollexCompNo = _serviceCounterResult.wRollexCompNo;
                    //if (RollexCompNoLst != null && RollexCompNoLst.Count > 0 && ServiceCounterResultData.wRollexCompNo > 0) {
                    //    SelectedRollexComp = RollexCompNoLst.Where(obj => obj.Key == ServiceCounterResultData.wRollexCompNo.ToString()).FirstOrDefault();
                    //}
                    ServiceCounterResultData.wSeqNo = _serviceCounterResult.wSeqNo;
                    ServiceCounterResultData.wAddress = _serviceCounterResult.wAddress;
                    ServiceCounterResultData.wSMSName = _serviceCounterResult.wSMSName;
                    ServiceCounterResultData.wTransferSMSName = _serviceCounterResult.wTransferSMSName;
                    SequenceNo = _serviceCounterResult.wSeqNo;

                    UcAgentVM.IncludeTerminate = "Y";
                    UcAgentVM.wAgentCodeIn = ServiceCounterResultData.wStoreAgentCodeIn = _serviceCounterResult.wStoreAgentCodeIn;
                    UcAgentVM.IncludeTerminate = string.Empty;
                    ServiceCounterResultData.wHandlingFee = _serviceCounterResult.wHandlingFee;
                    Set_CommandEnable(CommandLst.ResetCommand, false);

                    HotelLstSuggestionProvider.LoadData(ServiceCounterResultData.wRegion);

                    if (HotelLstSuggestionProvider.HotelCodeLst != null && HotelLstSuggestionProvider.HotelCodeLst.Count() > 0 && !string.IsNullOrEmpty(ServiceCounterResultData.wDefaultHotelCode)) {
                        SelectedHotelCode = HotelLstSuggestionProvider.HotelCodeLst.Where(obj => obj.Key == ServiceCounterResultData.wDefaultHotelCode).FirstOrDefault();
                    }
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetServiceCounterResult> _record = ParamIn.bData as ObservableCollection<GetServiceCounterResult>;
                if (_record != null && _record.Count > 0) {
                    ServiceCounterResultData.wSeqNo = _record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = _record.Max(obj => obj.wSeqNo) + 1;
                    __oldServiceCounterResult.wSeqNo = ServiceCounterResultData.wSeqNo;
                } else {
                    ServiceCounterResultData.wSeqNo = 1;
                    SequenceNo = 1;
                    __oldServiceCounterResult.wSeqNo = 1;
                }
                ServiceCounterResultData.RowID = 0;

                ServiceCounterResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                if (ServiceCounterResultData.wCurrCode == null) {
                    ServiceCounterResultData.wCurrCode = "HKD";
                }
                __oldServiceCounterResult.wCurrCode = ServiceCounterResultData.wCurrCode;
                __oldServiceCounterResult.wStatus = ServiceCounterResultData.wStatus;
            }

            LoadData();

            if (RegionLst != null && RegionLst.Count > 0 && ServiceCounterResultData.wRegion != null) {
                SelectedRegion = RegionLst.Where(obj => obj.Key == ServiceCounterResultData.wRegion).FirstOrDefault();
            }

            if (RollexCompNoLst != null && RollexCompNoLst.Count > 0 && ServiceCounterResultData.wRollexCompNo > 0) {
                SelectedRollexComp = RollexCompNoLst.Where(obj => obj.Key == ServiceCounterResultData.wRollexCompNo.ToString()).FirstOrDefault();
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(ServiceCounterResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(ServiceCounterResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetServiceCounterContactResult);
        }

        public override void Run_DelCommand() {
            try {
                GetServiceCounterResult _result = __oldServiceCounterResult;

                ActionStrCounterSubRt _actionResult = new ActionStrCounterSubRt();
                _actionResult.pServiceCounterResult = new SetServiceCounterResult {
                    RowID = _result.RowID,
                    wCode = _result.wCode,
                    wName = _result.wName,
                    wSmsRoomID = _result.wSmsRoomID,
                    wRegion = _result.wRegion,
                    wRollexCompNo = _result.wRollexCompNo,
                    wDefaultHotelCode = _result.wDefaultHotelCode,
                    wCurrCode = _result.wCurrCode,
                    wRemark = _result.wRemark,
                    wStatus = _result.wStatus,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                };

                _actionResult.pServiceCounterContacts = SetServiceCounterContacts(_result.RowID);

                ParamIn.bActionType = ActionType.DELETE;

                ActionStrCounterRt _rt = new ActionStrCounterRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pResult = _actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionStrCounterRp _rp = __repository.ActionServiceCounter(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Delete", ex.Message));
            }
        }

        public override void Run_ResetCommand() {
            ServiceCounterResultData = new GetServiceCounterResult();
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            try {
                //if (ServiceCounterResultData.wRemark == null)
                //    ServiceCounterResultData.wRemark = "";

                int? tempSmsRoomID;
                if (!string.IsNullOrEmpty(SmsRoomID)) {
                    tempSmsRoomID = int.Parse(SmsRoomID);
                } else {
                    tempSmsRoomID = null;
                }

                ActionStrCounterSubRt _actionResult = new ActionStrCounterSubRt();
                _actionResult.pServiceCounterResult = new SetServiceCounterResult {
                    RowID = ServiceCounterResultData.RowID,
                    wCode = ServiceCounterResultData.wCode,
                    wName = ServiceCounterResultData.wName,
                    wSmsRoomID = tempSmsRoomID,
                    wRegion = ServiceCounterResultData.wRegion,
                    wRollexCompNo = ServiceCounterResultData.wRollexCompNo,
                    wDefaultHotelCode = ServiceCounterResultData.wDefaultHotelCode,
                    wCurrCode = ServiceCounterResultData.wCurrCode,
                    wRemark = ServiceCounterResultData.wRemark,
                    wSeqNo = (int)SequenceNo,
                    wStoreAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "0",
                    wHandlingFee = ServiceCounterResultData.wHandlingFee,
                    wStatus = ServiceCounterResultData.wStatus,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                    wAddress = ServiceCounterResultData.wAddress,
                    wSMSName = ServiceCounterResultData.wSMSName,
                    wTransferSMSName = ServiceCounterResultData.wTransferSMSName

                };

                if (ServiceCounterContactData != null)
                    _actionResult.pServiceCounterContacts = SetServiceCounterContacts();

                ActionStrCounterRt _rt = new ActionStrCounterRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pResult = _actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionStrCounterRp _rp = __repository.ActionServiceCounter(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp.wServiceCounterRowID > 0) {
                        ServiceCounterResultData.RowID = _rp.wServiceCounterRowID;
                    }
                    ParamIn.bActionType = ActionType.UPDATE;
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    __oldServiceCounterResult = ServiceCounterResultData;
                    IsError = true;
                    IsDirty = false;

                    //当服務櫃臺有更新，則要重新Load 服務櫃臺
                    CRM.Share.Global.OptionLst.ServiceCounterLst.ClearServiceCounterLst();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SERVICECOUNTERDTL;
            ModuleTitle = "SERVICECOUNTERDTL";
            TitleName = Lang.typeSERVICECOUNTERDTDTL_Core;
            base.Set_ViewModel();
        }
    }
}