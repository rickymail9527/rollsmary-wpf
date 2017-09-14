using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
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
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository __repository;
        private GetServiceCounterResult _oldServiceCounterResult;
        #endregion private properties

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
                RaisePropertyChanged("RegionLst");
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
                RaisePropertyChanged("CurrencyLst");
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

        private Int32? __sequenceNo;
        public Int32? SequenceNo {
            get { return __sequenceNo; }
            set {
                Set(() => SequenceNo, ref __sequenceNo, value);
                RaisePropertyChanged("SequenceNo");
            }
        }
        private ObservableCollection<Option> __roomsIDLst;
        public ObservableCollection<Option> RoomsIDLst {
            get { return this.__roomsIDLst; }
            set {
                Set(() => RoomsIDLst, ref __roomsIDLst, value);
                RaisePropertyChanged("RoomsIDLst");
            }
        }

        private ObservableCollection<Option> __rollexCompNoLst;
        public ObservableCollection<Option> RollexCompNoLst {
            get { return this.__rollexCompNoLst; }
            set {
                Set(() => RollexCompNoLst, ref __rollexCompNoLst, value);
                RaisePropertyChanged("RollexCompNoLst");
            }
        }

        private ObservableCollection<Option> __hotelCodeLst;
        public ObservableCollection<Option> HotelCodeLst {
            get { return this.__hotelCodeLst; }
            set {
                Set(() => HotelCodeLst, ref __hotelCodeLst, value);
                RaisePropertyChanged("HotelCodeLst");
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private GetServiceCounterResult __ServiceCounterResultData;
        public GetServiceCounterResult ServiceCounterResultData {
            get { return __ServiceCounterResultData; }
            set {
                Set(() => ServiceCounterResultData, ref __ServiceCounterResultData, value);
                RaisePropertyChanged("ServiceCounterResultData");
            }
        }

        private ObservableCollection<GetServiceCounterContactResult> __ServiceCounterContactData;
        public ObservableCollection<GetServiceCounterContactResult> ServiceCounterContactData {
            get { return __ServiceCounterContactData; }
            set { Set(() => ServiceCounterContactData, ref __ServiceCounterContactData, value); }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
                RaisePropertyChanged("IsActive");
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
        private Option __selectedHotelCode;
        public Option SelectedHotelCode {
            get { return this.__selectedHotelCode; }
            set {
                Set(() => SelectedHotelCode, ref __selectedHotelCode, value);
                if (ServiceCounterResultData != null) { ServiceCounterResultData.wDefaultHotelCode = value != null ? value.Key : string.Empty; }
            }
        }

        public ServiceCounterDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            // _coreRepository = cRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SERVICECOUNTERDTL;
            ModuleTitle = "SERVICECOUNTERDTL";
            TitleName = Lang.typeSERVICECOUNTERDTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);

            ServiceCounterResultData = new GetServiceCounterResult();
            _oldServiceCounterResult = new GetServiceCounterResult();
            IsActive = true;
            ServiceCounterResultData.wStatus = (char)Status.Active;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetServiceCounterResult _serviceCounterResult = ParamIn.bData as GetServiceCounterResult;
                _oldServiceCounterResult = ParamIn.bData as GetServiceCounterResult;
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
                    SequenceNo = _serviceCounterResult.wSeqNo;

                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                ObservableCollection<GetServiceCounterResult> record = ParamIn.bData as ObservableCollection<GetServiceCounterResult>;
                if (record != null && record.Count > 0) {
                    ServiceCounterResultData.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                    SequenceNo = record.Max(obj => obj.wSeqNo) + 1;
                    _oldServiceCounterResult.wSeqNo = ServiceCounterResultData.wSeqNo;
                } else {
                    ServiceCounterResultData.wSeqNo = 1;
                    SequenceNo = 1;
                    _oldServiceCounterResult.wSeqNo = 1;
                }
                ServiceCounterResultData.RowID = 0;

                ServiceCounterResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                if (ServiceCounterResultData.wCurrCode == null) {
                    ServiceCounterResultData.wCurrCode = "HKD";
                }
                _oldServiceCounterResult.wCurrCode = ServiceCounterResultData.wCurrCode;
                _oldServiceCounterResult.wStatus = ServiceCounterResultData.wStatus;
            }

            LoadData();
            if (RegionLst != null && RegionLst.Count > 0 && ServiceCounterResultData.wRegion != null) {
                SelectedRegion = RegionLst.Where(obj => obj.Key == ServiceCounterResultData.wRegion).FirstOrDefault();
            }
            if (RollexCompNoLst != null && RollexCompNoLst.Count > 0 && ServiceCounterResultData.wRollexCompNo > 0) {
                SelectedRollexComp = RollexCompNoLst.Where(obj => obj.Key == ServiceCounterResultData.wRollexCompNo.ToString()).FirstOrDefault();
            }
            if (HotelCodeLst != null && HotelCodeLst.Count > 0 && !string.IsNullOrEmpty(ServiceCounterResultData.wDefaultHotelCode)) {
                SelectedHotelCode = HotelCodeLst.Where(obj => obj.Key == ServiceCounterResultData.wDefaultHotelCode).FirstOrDefault();
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(ServiceCounterResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(ServiceCounterResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            ServiceCounterResultData = new GetServiceCounterResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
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
            } else if (ServiceCounterResultData.wRollexCompNo == null || ServiceCounterResultData.wRollexCompNo <= 0) {
                ShowMessage(DialogType.Caution, string.Format(string.Concat(Lang.wServiceCounter, " " + Lang.msgRollexCompNoError)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                //if (ServiceCounterResultData.wRemark == null)
                //    ServiceCounterResultData.wRemark = "";

                ActionStrCounterResult actionResult = new ActionStrCounterResult();
                actionResult.pServiceCounterResult = new SetServiceCounterResult {
                    RowID = ServiceCounterResultData.RowID,
                    wCode = ServiceCounterResultData.wCode,
                    wName = ServiceCounterResultData.wName,
                    wSmsRoomID = ServiceCounterResultData.wSmsRoomID,
                    wRegion = ServiceCounterResultData.wRegion,
                    wRollexCompNo = ServiceCounterResultData.wRollexCompNo,
                    wDefaultHotelCode = ServiceCounterResultData.wDefaultHotelCode,
                    wCurrCode = ServiceCounterResultData.wCurrCode,
                    wRemark = ServiceCounterResultData.wRemark,
                    wSeqNo = (int)SequenceNo,
                    wStatus = ServiceCounterResultData.wStatus,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                };

                if (ServiceCounterContactData != null)
                    actionResult.pServiceCounterContacts = SetServiceCounterContacts();

                ActionStrCounterRt _rt = new ActionStrCounterRt();
                _rt.pResult = actionResult;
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
                    _oldServiceCounterResult = ServiceCounterResultData;
                    IsError = true;
                    IsDirty = false;
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareServiceCounterDtl();
            }
            return base.Before_CloseCommand();
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetServiceCounterResult result = _oldServiceCounterResult;

                ActionStrCounterResult actionResult = new ActionStrCounterResult();
                actionResult.pServiceCounterResult = new SetServiceCounterResult {
                    RowID = result.RowID,
                    wCode = result.wCode,
                    wName = result.wName,
                    wSmsRoomID = result.wSmsRoomID,
                    wRegion = result.wRegion,
                    wRollexCompNo = result.wRollexCompNo,
                    wDefaultHotelCode = result.wDefaultHotelCode,
                    wCurrCode = result.wCurrCode,
                    wRemark = result.wRemark,
                    wStatus = result.wStatus,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                };

                actionResult.pServiceCounterContacts = SetServiceCounterContacts(result.RowID);

                ParamIn.bActionType = ActionType.DELETE;

                ActionStrCounterRt _rt = new ActionStrCounterRt();
                _rt.pResult = actionResult;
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
        private SetServiceCounterContactResult[] SetServiceCounterContacts(long pStrCounterId) {

            GetServiceCounterContactRp _u = __repository.GetServiceCounterContact(new GetServiceCounterContactRt {
                wSeriverCounterRid = pStrCounterId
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
        #endregion

        #region AddServiceCounterContact


        private ICommand __addContactDetailCmd;
        public ICommand AddContactDetailCmd {
            get {
                if (__addContactDetailCmd == null) {
                    __addContactDetailCmd = new RelayCommand(() => AddContactDetail());
                }
                return __addContactDetailCmd;
            }
        }


        public void AddContactDetail() {

            if (ServiceCounterResultData.RowID > 0) {
                GetServiceCounterContactResult result = new GetServiceCounterContactResult();
                ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL };

                bool isNewAdd = CreatePopup(typeof(ServiceCounterContactDtlView), "", _param, true, ActionType.INSERT);
                if (isNewAdd != null && isNewAdd)
                    IsDirty = true;
            } else {
                ShowMessage(DialogType.Information, Lang.msg_saveServiceCounterFirst);
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null) {

                if (string.Equals(pFunctionCd, "SERVICECOUNTERCONTACTDTL")) {
                    LoadStrCounterContactRecord(pRtn);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #endregion

        #region EditServiceCounterContactCommand
        private ICommand _editServiceCounterContact;
        public ICommand editServiceCounterContact {
            get {
                if (_editServiceCounterContact == null) {
                    _editServiceCounterContact = new RelayCommand<object>((param) => EditServiceCounterContact(param));
                }
                return _editServiceCounterContact;
            }
        }
        private void EditServiceCounterContact(object pRecord) {

            GetServiceCounterContactResult result = pRecord as GetServiceCounterContactResult;

            ModelBase _param = new ModelBase() { bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SERVICECOUNTERCONTACTDTL };

            CreatePopup(typeof(ServiceCounterContactDtlView), "", _param, true, ActionType.UPDATE);

            // LoadServiceCounterContactData();

        }
        #endregion

        #region RemoveServiceCounterConact
        private ICommand _removeServiceCounterContact;
        public ICommand removeServiceCounterContact {
            get {
                if (_removeServiceCounterContact == null)
                    _removeServiceCounterContact = new RelayCommand<object>((param) => RemoveServiceCounterContact(param));
                return _removeServiceCounterContact;
            }
        }

        private void RemoveServiceCounterContact(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "SERVICECOUNTERCONTACTDTL");
            }
            // LoadServiceCounterContactData();
        }

        private void OnDeleteData(GetServiceCounterContactResult pRecord) {
            IsBusy = true;
            try {
                GetServiceCounterContactResult result = pRecord;
                bool isDeleted = ServiceCounterContactData.Remove(result);
                IsDirty = true;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Contact Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetServiceCounterContactResult);
        }
        #endregion

        #endregion

        private bool CompareServiceCounterDtl() {
            if (ServiceCounterResultData.wCode != _oldServiceCounterResult.wCode)
                return true;
            else if (ServiceCounterResultData.wCurrCode != _oldServiceCounterResult.wCurrCode)
                return true;
            else if (ServiceCounterResultData.wDefaultHotelCode != _oldServiceCounterResult.wDefaultHotelCode)
                return true;
            else if (ServiceCounterResultData.wName != _oldServiceCounterResult.wName)
                return true;
            else if (ServiceCounterResultData.wRegion != _oldServiceCounterResult.wRegion)
                return true;
            else if (ServiceCounterResultData.wRemark != _oldServiceCounterResult.wRemark)
                return true;
            else if (ServiceCounterResultData.wRollexCompNo != _oldServiceCounterResult.wRollexCompNo)
                return true;
            else if (SequenceNo != _oldServiceCounterResult.wSeqNo)
                return true;
            else if (ServiceCounterResultData.wSmsRoomID != _oldServiceCounterResult.wSmsRoomID)
                return true;
            else if (ServiceCounterResultData.wStatus != _oldServiceCounterResult.wStatus)
                return true;

            return false;
        }


        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadData() {
            IsBusy = true;
            try {
                RegionLst = new ObservableCollection<Option>(Helper.Utils.GetLookupList("REGION").OrderBy(i => i.Title));
                CurrencyLst = Helper.Utils.GetLookupList("CURRENCY", false);

                ObservableCollection<Option> roomIDList = new ObservableCollection<Option>();
                roomIDList.Add(new Option { Title = "1", Key = "1" });
                roomIDList.Add(new Option { Title = "2", Key = "2" });
                RoomsIDLst = roomIDList;

                ObservableCollection<Option> rollexCompNoList = new ObservableCollection<Option>();
                rollexCompNoList.Add(new Option { Title = string.Empty, Key = "0" });
                if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                    foreach (UcCompanyModel result in SysInfo.UcCompany.ToList())
                        if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                            rollexCompNoList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                        } else {
                            rollexCompNoList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                        }
                }
                RollexCompNoLst = rollexCompNoList;

                ObservableCollection<Option> hotelCodeList = new ObservableCollection<Option>();
                hotelCodeList.Add(new Option { Title = string.Empty, Key = "0" });
                if (SysInfo.Hotel != null && SysInfo.Hotel.Count > 0) {
                    foreach (HotelModel result in SysInfo.Hotel.ToList())
                        if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                            hotelCodeList.Add(new Option { Title = result.wEName, Key = result.wCName.ToString() });
                        } else {
                            hotelCodeList.Add(new Option { Title = result.wCName, Key = result.wCName.ToString() });
                        }
                }
                HotelCodeLst = hotelCodeList;
                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                StatusLst = statusList;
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
                    wSeriverCounterRid = ServiceCounterResultData.RowID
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


    }

}
