using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using CRM.Marketing.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {

    /// <summary>
    /// CRM > 市場 > 節目管理 
    /// </summary>
    public class CorpEventAgentDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CorpEventAgentDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMarketingRepository _repository;
        #endregion private properties

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }
        private char _status;
        public char Status {
            get { return this._status; }
            set {
                Set(() => Status, ref _status, value);
            }
        }

        private ObservableCollection<Option> __ResponseLst;
        public ObservableCollection<Option> ResponseLst {
            get { return this.__ResponseLst; }
            set {
                Set(() => ResponseLst, ref __ResponseLst, value);
            }
        }

        private string _ResponseType;
        public string ResponseType {
            get { return this._ResponseType; }
            set {
                Set(() => ResponseType, ref _ResponseType, value);
                if (value == "-1" || value == "ABSENT") {
                    tbCfmGuestAttend = 0;
                } else {
                    if (CorpEventGuestLstData != null && CorpEventGuestLstData.Count() > 0)
                        tbCfmGuestAttend = CorpEventGuestLstData.Select(c => c.wCfmGuestAttend).Sum();
                }

            }
        }

        private int _tbGuestInvited;
        public int tbGuestInvited {
            get { return this._tbGuestInvited; }
            set {
                Set(() => tbGuestInvited, ref _tbGuestInvited, value);
            }
        }

        private int _tbGuestAttend;
        public int tbGuestAttend {
            get { return this._tbGuestAttend; }
            set {
                Set(() => tbGuestAttend, ref _tbGuestAttend, value);
            }
        }
        private int? _tbCfmGuestAttend;
        public int? tbCfmGuestAttend {
            get { return this._tbCfmGuestAttend; }
            set {
                Set(() => tbCfmGuestAttend, ref _tbCfmGuestAttend, value);
            }
        }
        private long _CorpEventRid;
        public long CorpEventRid {
            get { return this._CorpEventRid; }
            set {
                Set(() => CorpEventRid, ref _CorpEventRid, value);

            }
        }

        private Visibility _IsVisGuestLst;
        public Visibility IsVisGuestLst {
            get { return this._IsVisGuestLst; }
            set {
                Set(() => IsVisGuestLst, ref _IsVisGuestLst, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
                RaisePropertyChanged("IsEnable");
            }
        }
        private bool __IsEnable_Agent;
        public bool IsEnable_Agent {
            get { return __IsEnable_Agent; }
            set {
                Set(() => IsEnable_Agent, ref __IsEnable_Agent, value);
                RaisePropertyChanged("IsEnable_Agent");
            }
        }
        private string __CorpEventName;
        public string CorpEventName {
            get { return __CorpEventName; }
            set {
                Set(() => CorpEventName, ref __CorpEventName, value);
                RaisePropertyChanged("CorpEventName");
            }
        }

        private GetCorpEventAgentResult __CorpEventAgentResultData;
        public GetCorpEventAgentResult CorpEventAgentResultData {
            get { return __CorpEventAgentResultData; }
            set {
                Set(() => CorpEventAgentResultData, ref __CorpEventAgentResultData, value);
                RaisePropertyChanged("GetCorpEventAgentResultData");
            }
        }

        private ObservableCollection<GetCorpEventAgentLstResult> __CorpEventAgentLstData;
        public ObservableCollection<GetCorpEventAgentLstResult> CorpEventAgentLstData {
            get { return __CorpEventAgentLstData; }
            set { Set(() => CorpEventAgentLstData, ref __CorpEventAgentLstData, value); }
        }

        private GetCorpEventAgentLstResult _AgentResult;
        public GetCorpEventAgentLstResult AgentResult {
            get {
                return _AgentResult;
            }
            set {
                Set(() => AgentResult, ref _AgentResult, value);
            }
        }

        private GetCorpEventGuestLstResult _GuestResult;
        public GetCorpEventGuestLstResult GuestResult {
            get {
                return _GuestResult;
            }
            set {
                Set(() => GuestResult, ref _GuestResult, value);
            }
        }

        private ObservableCollection<GetCorpEventGuestLstResult> __CorpEventGuestLstData;
        public ObservableCollection<GetCorpEventGuestLstResult> CorpEventGuestLstData {
            get { return __CorpEventGuestLstData; }
            set { Set(() => CorpEventGuestLstData, ref __CorpEventGuestLstData, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                }
                return _UcAgentVM;
            }
        }

        private ICommand __newGuestCmd;
        public ICommand NewGuestCmd {
            get {
                if (__newGuestCmd == null) {
                    __newGuestCmd = new RelayCommand(() => NewGuestDtl());
                }
                return __newGuestCmd;
            }
        }
        private ICommand __editGuestCmd;
        public ICommand EditGuestCmd {
            get {
                if (__editGuestCmd == null) {
                    __editGuestCmd = new RelayCommand<object>((param) => EditGuestDtl(param));
                }
                return __editGuestCmd;
            }
        }



        private void NewGuestDtl() {
            if (CorpEventAgentResultData.wResponseType != ResponseType) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msg_GuestInviteInfoDataFisrtSave));
                return;
            } else {
                ModelBase _param = new ModelBase() { bData = new CorpEventGuestDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "CorpEventAgentDetail";
                _param.bType = CorpEventAgentResultData.wResponseType;
                _param.bData = CorpEventAgentResultData;
                _param.bRowID = CorpEventRid;
                _param.bAgentCodeIn = CorpEventAgentResultData.wAgentCodeIn;
                _param.bRefNo = CorpEventName;
                CreatePopup(typeof(CorpEventGuestDtlView), "", _param, true, ActionType.INSERT);
                LoadGuestData(CorpEventAgentResultData.wCorpEventRid, CorpEventAgentResultData.wAgentCodeIn);
            }
        }
        private void EditGuestDtl(object pRecord) {
            if (CorpEventAgentResultData.wResponseType != ResponseType) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msg_GuestInviteInfoDataFisrtSave));
                return;
            } else {
                ModelBase _param = new ModelBase() { bData = new CorpEventGuestDtlView(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
                _param.bRowID = ((GetCorpEventGuestLstResult)pRecord).RowID;
                _param.bPageActionType = "EditGuestDetail";
                _param.bType = CorpEventAgentResultData.wResponseType;
                _param.bData = (GetCorpEventGuestLstResult)pRecord;
                _param.bRefNo = CorpEventName;
                CreatePopup(typeof(CorpEventGuestDtlView), "", _param, true, ActionType.UPDATE);
                LoadGuestData(CorpEventAgentResultData.wCorpEventRid, CorpEventAgentResultData.wAgentCodeIn);
            }

        }
        public CorpEventAgentDtlViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CORPEVENTAGENTDTL;
            ModuleTitle = "CORPEVENTAGENTDTL";
            TitleName = Lang.typeCORPEVENTAGENTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsEnable = true;
            IsEnable_Agent = false;
            tbGuestInvited = 0;
            tbGuestAttend = 0;
            tbCfmGuestAttend = 0;
            IsVisGuestLst = Visibility.Collapsed;
            UcAgentVM.wAgentCodeText = Lang.txtAgentCode;

            CorpEventAgentResultData = new GetCorpEventAgentResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadCorpEventAgent(ParamIn.bRowID);
                } else {
                    Status = 'A';
                }

            } else {
                if ((ParamIn.bData as GetCorpEventResult) != null) {
                    CorpEventRid = (ParamIn.bData as GetCorpEventResult).RowID;
                } else if ((ParamIn.bData as GetCorpEventAgentLstResult) != null) {
                    CorpEventRid = (ParamIn.bData as GetCorpEventAgentLstResult).wCorpEventRid;
                }
                IsEnable_Agent = true;
                UcAgentVM.wIsEnabled = true;
                Status = 'A';
                ResponseType = "-1";
                //LoadGuestData(-1);
            }
            CorpEventName = ParamIn.bRefNo;

            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            LoadResponse();
            LoadStatus();
            base.Preload();
        }

        private async void LoadCorpEventAgent(long pRowID) {
            try {

                GetCorpEventAgentRt _rt = new GetCorpEventAgentRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetCorpEventAgentRp _u = await _repository.GetCorpEventAgentAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetCorpEventAgentResult[] _lst = _u.wLst;
                        CorpEventAgentResultData = _lst.FirstOrDefault();

                        CorpEventRid = _lst.FirstOrDefault().wCorpEventRid;
                        ResponseType = CorpEventAgentResultData.wResponseType;
                        UcAgentVM.IsShowAgentRemark = false;
                        UcAgentVM.wIsEnabled = false;
                        UcAgentVM.isVisbrdShareInt = Visibility.Collapsed;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = CorpEventAgentResultData.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;

                        Status = CorpEventAgentResultData.wStatus;
                        IsVisGuestLst = Visibility.Visible;
                        LoadGuestData(CorpEventAgentResultData.wCorpEventRid, CorpEventAgentResultData.wAgentCodeIn);
                    } else {
                        if (CorpEventAgentLstData != null)
                            CorpEventAgentLstData.Clear();
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mAgent)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                SaveResults();

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        private bool SaveResults() {
            try {
                CorpEventAgentResultData.wCorpEventRid = CorpEventRid;
                CorpEventAgentResultData.wResponseType = ResponseType;
                CorpEventAgentResultData.wGuestInvited = tbGuestInvited;
                CorpEventAgentResultData.wGuestAttend = tbGuestAttend;
                CorpEventAgentResultData.wCfmGuestAttend = tbCfmGuestAttend;
                CorpEventAgentResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                CorpEventAgentResultData.wStatus = Status;
                CorpEventAgentResultData.wUpdBy = (long)LoginInfo.wUserRid;
                CorpEventAgentResultData.wRemark = CorpEventAgentResultData.wRemark ?? "";

                SetCorpEventAgentRt _rt = new SetCorpEventAgentRt() { bIp = LoginInfo.wCurrentIp };
                GetCorpEventAgentResult[] _lst = new GetCorpEventAgentResult[1];
                _lst[0] = CorpEventAgentResultData;
                _rt.pLst = _lst;
                SetCorpEventAgentRp _rp = _repository.SetCorpEventAgent(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        IsVisGuestLst = Visibility.Visible;
                        CorpEventAgentResultData.RowID = _rp.wLst.First().RowID;
                        LoadGuestData(CorpEventAgentResultData.wCorpEventRid, CorpEventAgentResultData.wAgentCodeIn);
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        private async void LoadGuestData(long pCorpEventRid, string pAgentCodeIn) {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if ((pCorpEventRid > 0) && !string.IsNullOrEmpty(pAgentCodeIn)) {
                        GetCorpEventGuestLstRt _rt = new GetCorpEventGuestLstRt() {
                            pCorpEventRid = pCorpEventRid,
                            pAgentCodeIn = pAgentCodeIn,
                            pLangCd = LoginInfo.wUsrSysLang,
                            pPageSize = 99999,
                            pPageNum = 1,
                            bIp = LoginInfo.wCurrentIp
                        };
                        GetCorpEventGuestLstRp _u = await _repository.GetCorpEventGuestLstAsync(_rt);
                        if (_u.msg == "OK") {
                            if (_u.wRecordCount > 0) {

                                GetCorpEventGuestLstResult[] _lst = _u.wLst;
                                CorpEventGuestLstData = new ObservableCollection<GetCorpEventGuestLstResult>(_lst);

                                tbGuestInvited = CorpEventGuestLstData.Select(c => c.wGuestInvited).Sum();
                                tbGuestAttend = CorpEventGuestLstData.Select(c => c.wGuestAttend).Sum();
                                tbCfmGuestAttend = CorpEventGuestLstData.Select(c => c.wCfmGuestAttend).Sum();

                            } else {
                                if (CorpEventGuestLstData != null)
                                    CorpEventGuestLstData.Clear();
                                //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                        }
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadStatus() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                //statusList.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void LoadResponse() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> responseList = new ObservableCollection<Option>();
                //responseList.Add(new Option { Title = string.Empty, Key = "-1" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "CORP_EVENT_RESP").ToList())
                        responseList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                ResponseLst = responseList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
    }

}
