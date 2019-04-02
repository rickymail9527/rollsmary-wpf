using CRM.Master.MasterService;
using CRM.Master.Service;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    class ServiceCounterRelativeToLogDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            this.PropertyChanged -= _TaskTypeList_PropertyChanged;

            if (__ucUserVM != null) {
                __ucUserVM.PropertyChanged -= __ucUserVM_PropertyChanged;
                __ucUserVM.Cleanup();
                __ucUserVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterRelativeToLogDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        public BaseRepository __Repository = new BaseRepository();

        #region private properties
        private IMasterRepository __repository;
        private List<GetPersonAuthByAgentCodeInResult> _personRelationShipsPersons;
        #endregion private properties
        #region Constructor
        public ServiceCounterRelativeToLogDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region Option List
        public ObservableCollection<Option> DepartmentLst {
            get {
                return new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);
            }
        }
        #endregion

        #region Data
        private GetCounterLogLstResult __ServiceCounterLogData = new GetCounterLogLstResult();
        public GetCounterLogLstResult ServiceCounterLogData {
            get { return __ServiceCounterLogData; }
            set {
                __ServiceCounterLogData.PropertyChanged -= ServiceCounterLogData_PropertyChanged;

                if (value != null) {
                    value.PropertyChanged -= ServiceCounterLogData_PropertyChanged;
                    value.PropertyChanged += ServiceCounterLogData_PropertyChanged;
                }

                Set(() => ServiceCounterLogData, ref __ServiceCounterLogData, value);
            }
        }

        private void ServiceCounterLogData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wEventDateTime":
                    if ((ServiceCounterLogData.wEventDateTime == DateTime.MinValue ? default(DateTime?) : ServiceCounterLogData.wEventDateTime) == null)
                        ServiceCounterLogData.wEventDateTime = this.ServiceDate.TryParse<DateTime>(DateTime.Today);
                    break;

                default:
                    break;
            }
        }

        private List<GetPersonAuthByAgentCodeInResult> _relatedClientNameList;
        public List<GetPersonAuthByAgentCodeInResult> RelatedClientNameList {
            get { return this._relatedClientNameList; }
            set {
                Set(() => RelatedClientNameList, ref _relatedClientNameList, value);
                RaisePropertyChanged("RelatedClientNameList");
            }
        }

        private GetPersonRelationshipResult __PersonRelationshipResultData;
        public GetPersonRelationshipResult PersonRelationshipResultData {
            get { return __PersonRelationshipResultData; }
            set {
                Set(() => PersonRelationshipResultData, ref __PersonRelationshipResultData, value);
                RaisePropertyChanged("PersonRelationshipResultData");
            }
        }

        private GetPersonAuthByAgentCodeInResult __selectedRelatedClient;
        public GetPersonAuthByAgentCodeInResult SelectedRelatedClient {
            get { return this.__selectedRelatedClient; }
            set {
                Set(() => SelectedRelatedClient, ref __selectedRelatedClient, value);
                RaisePropertyChanged("SelectedRelatedClient");
                if (__selectedRelatedClient != null) {
                    ServiceCounterLogData.wRelatePersonRid = SelectedRelatedClient.RowID;
                }
            }
        }

        private ObservableCollection<Option> _EventStatus;
        public ObservableCollection<Option> EventStatus {
            get { return this._EventStatus; }
            set {
                Set(() => EventStatus, ref _EventStatus, value);
                RaisePropertyChanged("EventStatus");
            }
        }

        private ObservableCollection<Option> _wLookUpTitles;
        public ObservableCollection<Option> WLookUpTitle {
            get { return this._wLookUpTitles; }
            set {
                Set(() => WLookUpTitle, ref _wLookUpTitles, value);
                RaisePropertyChanged("WLookUpTitle");
            }
        }

        private ObservableCollection<Option> __SubTaskTypeLst;
        public ObservableCollection<Option> SubTaskTypeLst {
            get { return this.__SubTaskTypeLst; }
            set {
                Set(() => SubTaskTypeLst, ref __SubTaskTypeLst, value);
            }
        }

        private ObservableCollection<GetPersonAuthByAgentCodeInResult> __PersonRelationshipByAgentCodeInLstData;
        public ObservableCollection<GetPersonAuthByAgentCodeInResult> PersonRelationshipByAgentCodeInLstData {
            get { return __PersonRelationshipByAgentCodeInLstData; }
            set { Set(() => PersonRelationshipByAgentCodeInLstData, ref __PersonRelationshipByAgentCodeInLstData, value); }
        }

        private string _serviceCounter;
        public string ServiceCounter {
            get { return _serviceCounter; }
            set { Set(() => ServiceCounter, ref _serviceCounter, value); }
        }

        private string _agentCode;
        public string AgentCode {
            get { return _agentCode; }
            set {
                Set(() => AgentCode, ref _agentCode, value);
                if (string.IsNullOrEmpty(AgentCode)) {
                    ServiceCounterLogData.wRelateAgentCodeIn = "";
                }
            }

        }

        private string _isShow;
        public string IsShow {
            get { return _isShow; }
            set { Set(() => IsShow, ref _isShow, value); }
        }
        private bool _isContentEnable;
        public bool IsContentEnable {
            get { return _isContentEnable; }
            set { Set(() => IsContentEnable, ref _isContentEnable, value); }
        }
        private string _serviceCounterNo;
        public string ServiceCounterNo {
            get { return _serviceCounterNo; }
            set { Set(() => ServiceCounterNo, ref _serviceCounterNo, value); }
        }
        private string _serviceDate;
        public string ServiceDate {
            get { return _serviceDate; }
            set { Set(() => ServiceDate, ref _serviceDate, value); }
        }
        private string _wStatusName;
        public string WStatusName {
            get { return _wStatusName; }
            set { Set(() => WStatusName, ref _wStatusName, value); }
        }

        private string _wTime;
        public string wTime {
            get { return _wTime; }
            set { Set(() => wTime, ref _wTime, value); }
        }

        private string __cmbRelatedClientNameText;
        public string cmbRelatedClientNameText {
            get {
                return __cmbRelatedClientNameText;
            }
            set {
                Set(() => cmbRelatedClientNameText, ref __cmbRelatedClientNameText, value);
                if (_personRelationShipsPersons != null) {
                    if (!string.IsNullOrEmpty(value))
                        RelatedClientNameList = _personRelationShipsPersons.Where(obj => !string.IsNullOrEmpty(obj.wCName) && obj.wCName.ToLower().IndexOf(value.ToLower()) >= 0).Take(25).ToList();
                    else
                        RelatedClientNameList = _personRelationShipsPersons.Take(25).ToList();
                }
                if (string.IsNullOrEmpty(cmbRelatedClientNameText)) {
                    ServiceCounterLogData.wRelatePersonRid = 0;
                }

            }
        }
        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
                IsContentEnable = !value;
            }
        }
        #endregion

        #region override functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SERVICE_COUNTER_RELATIVETOLOGDTBOOK;
            ModuleTitle = "SERVICE_COUNTER_RELATIVETOLOGDTBOOK";
            TitleName = Lang.typeSERVICE_COUNTER_RELATIVETOLOGDTBOOK_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn.bActionType == ActionType.UPDATE) {

                GetCounterLogLstResult result = ParamIn.bData as GetCounterLogLstResult;
                ServiceCounter = result.wCounterName;
                ServiceCounterNo = result.wCounterCode;
                WStatusName = result.wLogStatus.ToString();
                ServiceDate = ParamIn.bGuid; //DateTime.Now.ToString("yyyy-MM-dd");
                ServiceCounterNo = result.wCompNo.ToString();
                wTime = result.wEventDateTime.ToString("HH:mm:ss");
                ServiceCounterLogData = new GetCounterLogLstResult {
                    wCompRid = result.wCompRid,
                    wCompNo = result.wCompNo,
                    wCompName = result.wCompName,
                    wCounterRid = result.wCounterRid,
                    wCounterCode = result.wCounterCode,
                    wCounterName = result.wCounterName,
                    RowID = result.RowID,
                    wUserName = result.wUserName,
                    wEventDateTime = result.wEventDateTime,
                    wIsImportantEvent = result.wIsImportantEvent,
                    wEventStatus = result.wEventStatus,
                    wLookUpTitle = result.wLookUpCode,
                    wTitle = result.wTitle,
                    wContent = result.wContent,
                    wRelateAgentCodeIn = result.wRelateAgentCodeIn,
                    wRelatePersonRid = result.wRelatePersonRid
                };
                UcUserVM.SetUsrData(result.wUserRid.HasValue ? result.wUserRid.Value : 0);
                AgentCode = result.wRelateAgentCode;
                cmbRelatedClientNameText = result.wRelatePersonName;
                IsShow = result.wIsClosed == "N" ? "true" : "false";
                if (result.wLogStatus == 'T' || ParamIn.bFlowCd == "T") {
                    IsActive = false;
                }

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                var result = ParamIn.bData as GetCounterLogLstResult;
                ServiceCounter = result.wCounterName;
                ServiceCounterNo = result.wCounterCode;
                WStatusName = ParamIn.bFlowCd;
                ServiceDate = result.wEventDateTime.ToString("yyyy-MM-dd");
                ServiceCounterLogData = new GetCounterLogLstResult {
                    wCompRid = result.wCompRid,
                    wCompNo = result.wCompNo,
                    wCompName = result.wCompName,
                    wCounterRid = result.wCounterRid,
                    wCounterCode = result.wCounterCode,
                    wCounterName = result.wCounterName,
                    wUserName = LoginInfo.wUserId,
                    wEventDateTime = result.wEventDateTime,
                    wIsImportantEvent = 'N',
                    wEventStatus = "N",
                    wLookUpTitle = "01"
                };
                UcUserVM.SetUsrData((long)LoginInfo.wUserRid);
                wTime = "00:00:00";
                IsShow = "true";
            }
            LoadWLookUpTitle();
            LoadEventStatus();
            base.Preload();
        }

        private void LoadEventStatus() {
            IsBusy = true;
            try {
                ObservableCollection<Option> eventStatus = new ObservableCollection<Option>();
                eventStatus.Add(new Option { Title = Lang.typeCreditControl_A, Key = "N" });
                eventStatus.Add(new Option { Title = Lang.txtHandled, Key = "Y" });
                EventStatus = eventStatus;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadWLookUpTitle() {
            IsBusy = true;
            try {

                WLookUpTitle = Helper.Utils.GetLookupList("SERVICE_COUNTER_LOG");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void _TaskTypeList_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            //switch (e.PropertyName) {
            //    case "wTaskType":
            //        LoadSubTaskType(ServiceCounterLogData.wTaskType);
            //        break;
            //}
        }
        private void LoadSubTaskType(string parentCode) {
            if (string.IsNullOrWhiteSpace(parentCode))
                SubTaskTypeLst = new ObservableCollection<Option>();
            else {
            }
        }

        private void EditServiceCounterLog() {
            try {
                var result = __repository.SetCounterLog(new SetCounterLogRt() {
                    bIp = LoginInfo.wCurrentIp,
                    pLst = new[] { new GetCounterLogResult {
                    RowID = ServiceCounterLogData.RowID,
                    wCompNo = ServiceCounterLogData.wCompNo ?? 0,
                    wDeptCd = LoginInfo.wDept,
                    wUserRid = UcUserVM.UsrData?.RowID ?? 0,
                    wType = ServiceCounterLogData.wLookUpTitle,
                    wRelateAgentCodeIn = ServiceCounterLogData.wRelateAgentCodeIn ?? string.Empty,
                    wRelatePersonRid = ServiceCounterLogData.wRelatePersonRid ?? 0,
                    wTitle = ServiceCounterLogData.wTitle,
                    wContent = ServiceCounterLogData.wContent,
                    wDateTime = ServiceCounterLogData.wEventDateTime,
                    wIsImportant = ServiceCounterLogData.wIsImportantEvent,
                    wIsProcessed =ServiceCounterLogData.wEventStatus,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wCounterRid = ServiceCounterLogData.wCounterRid ?? 0
                }},
                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompMainNo
                }, ActionType.UPDATE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Edit Failed", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }

        }
        private void AddServiceCounterLog() {
            try {

                var result = __repository.SetCounterLog(new SetCounterLogRt() {
                    bIp = LoginInfo.wCurrentIp,
                    pLst = new[] { new GetCounterLogResult {
                    wCompNo = ServiceCounterLogData.wCompNo ?? 0,
                    wDeptCd = LoginInfo.wDept,
                    wUserRid = UcUserVM.UsrData?.RowID ?? 0,
                    wType = ServiceCounterLogData.wLookUpTitle,
                    wRelateAgentCodeIn = ServiceCounterLogData.wRelateAgentCodeIn ?? string.Empty,
                    wRelatePersonRid = ServiceCounterLogData.wRelatePersonRid ?? 0,
                    wTitle=ServiceCounterLogData.wTitle,
                    wContent=ServiceCounterLogData.wContent,
                    wDateTime = ServiceCounterLogData.wEventDateTime,
                    wIsImportant=ServiceCounterLogData.wIsImportantEvent,
                    wIsProcessed=ServiceCounterLogData.wEventStatus,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wCrtDt=Convert.ToDateTime(ServiceDate),
                    wCounterRid = ServiceCounterLogData.wCounterRid ?? 0
                }},
                    bActionType = 'I',
                    bMainCompNo = LoginInfo.wCompMainNo
                }, ActionType.INSERT);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log Add Failed", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }

        }

        private async void SearchAgentCode(string wAgentCodeIn) {
            GetPersonAuthByAgentCodeInRt _rt = new GetPersonAuthByAgentCodeInRt() {
                pAgentCodeIn = wAgentCodeIn.ToString(),
                pCName = "",
                bPageSize = 999,
                bPageNum = 1,
                bIp = LoginInfo.wCurrentIp
            };

            GetPersonAuthByAgentCodeInRp _u = await __repository.GetPersonAuthByAgentCodeInAsync(_rt);
            _personRelationShipsPersons = new List<GetPersonAuthByAgentCodeInResult>();
            if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                PersonRelationshipByAgentCodeInLstData = new ObservableCollection<GetPersonAuthByAgentCodeInResult>(_u.wLst);
                foreach (GetPersonAuthByAgentCodeInResult result in _u.wLst) {
                    _personRelationShipsPersons.Add(new GetPersonAuthByAgentCodeInResult { wSeqNo = result.wSeqNo, RowID = result.RowID, wRefRID = result.wRefRID, wCName = result.wCName });
                }
            }
            RelatedClientNameList = _personRelationShipsPersons;
        }


        #endregion
        #region Command
        #region Save Command
        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(ServiceCounterLogData.wTitle)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCounterDiary, " " + Lang.wTitle)));
                return false;
            }
            if (string.IsNullOrWhiteSpace(ServiceCounterLogData.wLookUpTitle)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCounterDiary, " " + Lang.global_txtType)));
                return false;
            }
            //if (string.IsNullOrEmpty(ServiceCounterLogData.wRelatePersonRid.ToString()) || ServiceCounterLogData.wRelatePersonRid.ToString().Trim() == "") {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCounterDiary, " " + Lang.wRelateToName)));
            //    return false;
            //}
            //if (string.IsNullOrEmpty(ServiceCounterLogData.wRelateAgentCodeIn) || ServiceCounterLogData.wRelateAgentCodeIn.Trim() == "") {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCounterDiary, " " + Lang.wRelateToAccounts)));
            //    return false;
            //}
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            //__txt1 = __spvm.wText1;
            //LoadServiceCountData();
            try {
                if (ParamIn.bActionType == ActionType.UPDATE) {
                    EditServiceCounterLog();
                } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    AddServiceCounterLog();
                }
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Log", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion
        #region wRelateAgentCodeIn
        private RelayCommand<object> _searchAgentCodeCommand;
        public RelayCommand<object> SearchAgentCodeCommand {
            get {
                if (_searchAgentCodeCommand == null) { _searchAgentCodeCommand = new RelayCommand<object>((prarm) => GetAgentInfo()); }
                return _searchAgentCodeCommand;
            }
        }
        #endregion
        #endregion
        #region UC
        private UcUserViewModel __ucUserVM;
        public UcUserViewModel UcUserVM {
            get {
                if (__ucUserVM == null) {
                    __ucUserVM = new UcUserViewModel();
                    __ucUserVM.PropertyChanged += __ucUserVM_PropertyChanged;
                }
                return __ucUserVM;
            }
        }
        void __ucUserVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDeptCd") {
                if (DepartmentLst != null) {
                    var _q = DepartmentLst.Where(q => q.Key == __ucUserVM.wDeptCd);
                    if (_q.Any()) {
                        ServiceCounterLogData.wDeptCd = __ucUserVM.wDeptCd;
                    } else {
                        ServiceCounterLogData.wDeptCd = LoginInfo.wDept;
                    }
                }
            }
        }
        #endregion

        //private void UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
        //    if (e.PropertyName == "wAgentCodeIn") {
        //        //LoadPersonAuthByAgentCodeIn();
        //    }
        //}

        public void GetAgentInfo() {
            if (!string.IsNullOrEmpty(AgentCode) && AgentCode != "") {
                GetAgentByAgentCodeUCRt _rt = new GetAgentByAgentCodeUCRt() {
                    pLineGrp = LoginInfo.wLineGrp,
                    pAgentCode = AgentCode ?? "",
                    pAgentCodeIn = "",
                    pAgentType = "",
                    pCompNo = LoginInfo.wCompNo,
                    pLocation = LoginInfo.wLocation,
                    pUserRid = LoginInfo.wUserRid,
                    pIncludeTerminate = "I",
                    bIp = LoginInfo.wCurrentIp
                };
                GetAgentByAgentCodeUCRp _rtn = __Repository.GetAgentByAgentCodeUC(_rt);
                if (_rtn.mAgentData != null) {
                    ServiceCounterLogData.wRelateAgentCodeIn = _rtn.mAgentData.wAgentCodeIn;
                    AgentCode = _rtn.mAgentData.wAgentCode_Display;
                    SearchAgentCode(_rtn.mAgentData.wAgentCodeIn);
                }
            }
        }
    }
}
