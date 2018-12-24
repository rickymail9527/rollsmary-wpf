using CRM.Marketing.MarketingService;
using CRM.Marketing.Model;
using CRM.Marketing.Service;
using CRM.Marketing.View;
using GalaSoft.MvvmLight.Command;
using GemBox.Spreadsheet;
using Microsoft.Win32;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Diagnostics;
using System.Drawing;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {

    /// <summary>
    /// CRM > 市場 > 節目管理 
    /// </summary>
    public class CorpEventDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CorpEventDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMarketingRepository _repository;
        private bool isContinueImport = false;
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

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return this.__categoryLst; }
            set {
                Set(() => CategoryLst, ref __categoryLst, value);
            }
        }
        private string _category;
        public string Category {
            get { return this._category; }
            set {
                Set(() => Category, ref _category, value);
                LoadSubCategory();
            }
        }
        private string _subcategory;
        public string SubCategory {
            get { return this._subcategory; }
            set {
                Set(() => SubCategory, ref _subcategory, value);
            }
        }

        private int? _realGuestAttend;
        public int? RealGuestAttend {
            get { return this._realGuestAttend; }
            set {
                Set(() => RealGuestAttend, ref _realGuestAttend, value);
            }
        }

        private ObservableCollection<Option> __subCategoryLst;
        public ObservableCollection<Option> SubCategoryLst {
            get { return this.__subCategoryLst; }
            set {
                Set(() => SubCategoryLst, ref __subCategoryLst, value);
            }
        }

        private bool __isCharged;
        public bool IsCharged {
            get { return __isCharged; }
            set {
                Set(() => IsCharged, ref __isCharged, value);
            }
        }
        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }
        private bool __isEnable_AddAgent;
        public bool IsEnable_AddAgent {
            get { return __isEnable_AddAgent; }
            set {
                Set(() => IsEnable_AddAgent, ref __isEnable_AddAgent, value);
            }
        }
        private bool __isEnable_AddGuest;
        public bool IsEnable_AddGuest {
            get { return __isEnable_AddGuest; }
            set {
                Set(() => IsEnable_AddGuest, ref __isEnable_AddGuest, value);
            }
        }
        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __IsVisAddMode, value);
            }
        }

        private GetCorpEventResult __corpEventLstResultData;
        public GetCorpEventResult CorpEventLstResultData {
            get { return __corpEventLstResultData; }
            set {
                Set(() => CorpEventLstResultData, ref __corpEventLstResultData, value);
            }
        }
        private GetCorpEventResult __oldCorpEventLstResultData;

        private ObservableCollection<GetCorpEventAgentLstResult> __CorpEventAgentLstData;
        public ObservableCollection<GetCorpEventAgentLstResult> CorpEventAgentLstData {
            get { return __CorpEventAgentLstData; }
            set { Set(() => CorpEventAgentLstData, ref __CorpEventAgentLstData, value); }
        }
        private ObservableCollection<GetCorpEventAgentLstResult> __OriginalCorpEventAgentLstData;

        private GetCorpEventAgentLstResult _AgentResult;
        public GetCorpEventAgentLstResult AgentResult {
            get {
                return _AgentResult;
            }
            set {
                Set(() => AgentResult, ref _AgentResult, value);
                LoadGuestData();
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
        private ObservableCollection<GetCorpEventGuestLstResult> __CorpEventGuestLstImportData;
        private List<CorpEventImportModel> __CorpEventImportLst;
        public List<CorpEventImportModel> CorpEventImportLst {
            get { return __CorpEventImportLst; }
            set { Set(() => CorpEventImportLst, ref __CorpEventImportLst, value); }
        }
        private ICommand __editAgentCmd;
        public ICommand EditAgentCmd {
            get {
                if (__editAgentCmd == null) {
                    __editAgentCmd = new RelayCommand<object>((param) => EditAgentDtl(param));
                }
                return __editAgentCmd;
            }
        }

        private ICommand __addAgentCmd;
        public ICommand AddAgentCmd {
            get {
                if (__addAgentCmd == null) {
                    __addAgentCmd = new RelayCommand(() => AddAgentDtl());
                }
                return __addAgentCmd;
            }
        }

        private ICommand __addGuestCmd;
        public ICommand AddGuestCmd {
            get {
                if (__addGuestCmd == null) {
                    __addGuestCmd = new RelayCommand<object>((param) => AddGuestDtl(param));
                }
                return __addGuestCmd;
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
        private ICommand __downloadAgentTemplateCommand;
        public ICommand DownloadAgentTemplateCommand {
            get { return __downloadAgentTemplateCommand ?? (__downloadAgentTemplateCommand = new RelayCommand(DownloadAgentTemplate)); }
        }
        private ICommand __importAgentCommand;
        public ICommand ImportAgentCommand {
            get { return __importAgentCommand ?? (__importAgentCommand = new RelayCommand(ImportAgent)); }
        }
        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        private void EditAgentDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new CorpEventAgentDtlView(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = ((GetCorpEventAgentLstResult)pRecord).RowID;
            _param.bPageActionType = "EditAgentDetail";
            _param.bData = (GetCorpEventAgentLstResult)pRecord;
            _param.bRefNo = CorpEventLstResultData.wName;
            //如果是導入數據，要提示先保存再能進去查看編輯
            if (isContinueImport) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msg_CorpEventDtlImportDataFisrtSave));
                return;
            }
            CreatePopup(typeof(CorpEventAgentDtlView), "", _param, true, ActionType.UPDATE);
            LoadAgentData(CorpEventLstResultData.RowID);
            LoadCorpEvent(CorpEventLstResultData.RowID);
            LoadGuestData();
        }
        private void AddAgentDtl() {
            ModelBase _param = new ModelBase() { bData = new CorpEventAgentDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "CorpEventAgentDetail";
            _param.bData = CorpEventLstResultData;
            _param.bRefNo = CorpEventLstResultData.wName;
            //如果是導入數據，要提示先保存再能進去查看編輯
            if (isContinueImport) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msg_CorpEventDtlImportDataFisrtSave));
                return;
            }
            CreatePopup(typeof(CorpEventAgentDtlView), "", _param, true, ActionType.INSERT);
            LoadAgentData(CorpEventLstResultData.RowID);
            LoadGuestData();
            LoadCorpEvent(CorpEventLstResultData.RowID);
        }
        private void AddGuestDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new CorpEventGuestDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "CorpEventGuestDetail";
            _param.bData = (GetCorpEventAgentLstResult)pRecord;
            _param.bRowID = CorpEventLstResultData.RowID;
            _param.bAgentCodeIn = ((GetCorpEventAgentLstResult)pRecord).wAgentCodeIn;
            _param.bRefNo = CorpEventLstResultData.wName;
            //如果是導入數據，要提示先保存再能進去查看編輯
            if (isContinueImport) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msg_CorpEventDtlImportDataFisrtSave));
                return;
            }
            CreatePopup(typeof(CorpEventGuestDtlView), "", _param, true, ActionType.INSERT);
            LoadGuestData();
            LoadAgentData(CorpEventLstResultData.RowID);
            LoadCorpEvent(CorpEventLstResultData.RowID);
        }
        private void NewGuestDtl() {
            if (AgentResult != null) {
                ModelBase _param = new ModelBase() { bData = new CorpEventGuestDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
                _param.bPageActionType = "CorpEventGuestDetail";
                _param.bData = AgentResult;
                _param.bRowID = CorpEventLstResultData.RowID;
                _param.bAgentCodeIn = AgentResult.wAgentCodeIn;
                _param.bRefNo = CorpEventLstResultData.wName;
                //如果是導入數據，要提示先保存再能進去查看編輯
                if (isContinueImport) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msg_CorpEventDtlImportDataFisrtSave));
                    return;
                }
                CreatePopup(typeof(CorpEventGuestDtlView), "", _param, true, ActionType.INSERT);
                LoadGuestData();
                LoadAgentData(CorpEventLstResultData.RowID);
                LoadCorpEvent(CorpEventLstResultData.RowID);
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoAgentRequired);
            }

        }
        private void EditGuestDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new CorpEventGuestDtlView(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = ((GetCorpEventGuestLstResult)pRecord).RowID;
            _param.bPageActionType = "EditGuestDetail";
            _param.bData = (GetCorpEventGuestLstResult)pRecord;
            _param.bRefNo = CorpEventLstResultData.wName;
            //如果是導入數據，要提示先保存再能進去查看編輯
            if (isContinueImport) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msg_CorpEventDtlImportDataFisrtSave));
                return;
            }
            CreatePopup(typeof(CorpEventGuestDtlView), "", _param, true, ActionType.UPDATE);
            LoadGuestData();
            LoadAgentData(CorpEventLstResultData.RowID);
            LoadCorpEvent(CorpEventLstResultData.RowID);
        }
        public CorpEventDtlViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;
        }

        #region Constructor
        static CorpEventDtlViewModel() {
            //SpreadsheetInfo.SetLicense("E3JO-RSCT-88B0-LGZ6");3.7
            SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT"); //4.2
        }
        #endregion
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CORPEVENTDTL;
            ModuleTitle = "CORPEVENTDTL";
            TitleName = Lang.typeCORPEVENTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsEnable = true;
            IsCharged = false;

            CorpEventLstResultData = new GetCorpEventResult();
            __oldCorpEventLstResultData = new GetCorpEventResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                IsVisAddMode = Visibility.Visible;
                if ((ParamIn.bData as GetCorpEventLstResult) != null) {
                    LoadCorpEvent((ParamIn.bData as GetCorpEventLstResult).RowID);
                    LoadAgentData((ParamIn.bData as GetCorpEventLstResult).RowID);
                    IsEnable_AddAgent = true;
                    IsEnable_AddGuest = true;
                } else {
                    Status = 'A';
                }

            } else {
                CorpEventLstResultData.wStartDt = DateTime.UtcNow.AddHours(8);
                CorpEventLstResultData.wEndDt = DateTime.UtcNow.AddHours(8);
                LoadAgentData(-1);
                Status = 'A';
                IsVisAddMode = Visibility.Collapsed;
                IsEnable_AddAgent = false;
                IsEnable_AddGuest = false;
                Category = "";
                SubCategory = "";
                CorpEventLstResultData.wRemark = "";
            }


            LoadStatus();
            LoadCategory();
            LoadSubCategory();
            base.Preload();
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if ((string.IsNullOrEmpty(CorpEventLstResultData.wName)) || CorpEventLstResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtCorpEventName)));
                return false;
            } else if (CorpEventLstResultData.wStartDt == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtStartdate)));
                return false;
            } else if (CorpEventLstResultData.wEndDt == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.txtEnddate)));
                return false;
            } else if (CorpEventLstResultData.wStartDt > CorpEventLstResultData.wEndDt) {
                ShowMessage(DialogType.Caution, Lang.global_msgInvalidInputDate);
                return false;
            } else if (Category == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtType)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        IsEnable_AddAgent = true;
                        IsEnable_AddGuest = true;
                        IsVisAddMode = Visibility.Visible;
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand(); ;
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {

                if ((__oldCorpEventLstResultData != null) &&
                    (__oldCorpEventLstResultData.wName != CorpEventLstResultData.wName ||
                    __oldCorpEventLstResultData.wStartDt != CorpEventLstResultData.wStartDt ||
                    __oldCorpEventLstResultData.wEndDt != CorpEventLstResultData.wEndDt ||
                    __oldCorpEventLstResultData.wCategory != Category ||
                    __oldCorpEventLstResultData.wSubCategory != SubCategory ||
                    IsCharged != (__oldCorpEventLstResultData.wIsCharged == 'Y' ? true : false) ||
                    __oldCorpEventLstResultData.wRemark != CorpEventLstResultData.wRemark ||
                    __oldCorpEventLstResultData.wStatus != Status || isContinueImport))
                    IsDirty = true;
            }

            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        private bool SaveResults() {
            try {

                CorpEventLstResultData.wCategory = Category;
                CorpEventLstResultData.wSubCategory = SubCategory;
                CorpEventLstResultData.wIsCharged = IsCharged ? 'Y' : 'N';
                CorpEventLstResultData.wStatus = Status;
                CorpEventLstResultData.wUpdBy = base.UpdateUserRid ?? 0;

                SetCorpEventRt _rt = new SetCorpEventRt() { bIp = LoginInfo.wCurrentIp };
                GetCorpEventResult[] _lst = new GetCorpEventResult[1];
                _lst[0] = CorpEventLstResultData;
                _rt.pLst = _lst;
                SetCorpEventRp _rp = _repository.SetCorpEvent(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {

                        if (ParamIn.bActionType == ActionType.INSERT)
                            CorpEventLstResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                        //保存導入的數據
                        if (isContinueImport) {

                            SetCorpEventImportRt _ImportRt = new SetCorpEventImportRt() { bIp = LoginInfo.wCurrentIp, pCorpEventRid = CorpEventLstResultData.RowID };
                            _ImportRt.pLst = __CorpEventGuestLstImportData.ToArray();
                            SetCorpEventImportRp _ImportRp = _repository.SetCorpEventImport(_ImportRt);
                            if (!_ImportRp.msg.Equals("OK")) {
                                ShowMessage(DialogType.Error, string.Format(_ImportRp.msg));
                                return false;
                            }
                        }

                        LoadCorpEvent(CorpEventLstResultData.RowID);
                        LoadAgentData(CorpEventLstResultData.RowID);
                        isContinueImport = false;

                    }

                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }

        private async void LoadCorpEvent(long pRowID) {
            try {

                GetCorpEventRt _rt = new GetCorpEventRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetCorpEventRp _u = await _repository.GetCorpEventAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetCorpEventResult[] _lst = _u.wLst;
                        CorpEventLstResultData = _lst.FirstOrDefault();

                        GetCorpEventResult temp = new GetCorpEventResult();
                        RollsMary.Share.Utils.CopyClassProperties(CorpEventLstResultData, ref temp);
                        __oldCorpEventLstResultData = temp;

                        Category = CorpEventLstResultData.wCategory;
                        SubCategory = CorpEventLstResultData.wSubCategory;
                        IsCharged = CorpEventLstResultData.wIsCharged == 'Y' ? true : false;
                        Status = CorpEventLstResultData.wStatus;
                        if (Status == 'T') {
                            IsActive = false;
                        }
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
        private async void LoadAgentData(long? pRid) {
            try {

                GetCorpEventAgentLstRt _rt = new GetCorpEventAgentLstRt() {
                    pCorpEventRid = pRid,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pPageSize = 99999,
                    pPageNum = 1,
                    bIp = LoginInfo.wCurrentIp
                };
                GetCorpEventAgentLstRp _u = await _repository.GetCorpEventAgentLstAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        GetCorpEventAgentLstResult[] _lst = _u.wLst;

                        /*
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wStartDt_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStartDt).ToArray();
                            } else if (_sort.IndexOf("|wEndDt_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wEndDt).ToArray();
                            } else if (_sort.IndexOf("|wName_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wCategoryName_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCategoryName).ToArray();
                            } else if (_sort.IndexOf("|wIsCharged_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wIsCharged).ToArray();
                            } else if (_sort.IndexOf("|wGuestInvited_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wGuestInvited).ToArray();
                            } else if (_sort.IndexOf("|wGuestAttend_Desc|") == 0) {
                                _lst = _lst.OrderBy(s => s.wGuestAttend).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }

                        }
                        */
                        CorpEventAgentLstData = new ObservableCollection<GetCorpEventAgentLstResult>(_lst);
                        AgentResult = CorpEventAgentLstData.FirstOrDefault();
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
        private async void LoadGuestData() {
            try {

                if (((ParamIn.bData as GetCorpEventLstResult) != null || (CorpEventLstResultData != null && CorpEventLstResultData.RowID > 0))
                    && AgentResult != null) {
                    GetCorpEventGuestLstRt _rt = new GetCorpEventGuestLstRt() {
                        pCorpEventRid = (ParamIn.bData as GetCorpEventLstResult) == null ? CorpEventLstResultData.RowID : (ParamIn.bData as GetCorpEventLstResult).RowID,
                        pAgentCodeIn = AgentResult.wAgentCodeIn,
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
                            RealGuestAttend = CorpEventGuestLstData.Select(c => c.wGuestAttend).Sum();
                        } else {
                            if (CorpEventGuestLstData != null) {
                                CorpEventGuestLstData.Clear();
                                RealGuestAttend = 0;
                            }

                        }

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                }
                //判斷是否是導入
                if (isContinueImport && AgentResult != null && CorpEventImportLst.FirstOrDefault(c => c.wAgentCodeIn == AgentResult.wAgentCodeIn) != null) {
                    if (CorpEventGuestLstData == null) {
                        CorpEventGuestLstData = new ObservableCollection<MarketingService.GetCorpEventGuestLstResult>();
                    } else {
                        CorpEventGuestLstData.Clear();
                        CorpEventGuestLstData = new ObservableCollection<MarketingService.GetCorpEventGuestLstResult>();
                    }

                    foreach (var item in CorpEventImportLst.Where(c => c.wAgentCodeIn == AgentResult.wAgentCodeIn)) {
                        CorpEventGuestLstData.Add(item.GetCorpEventGuestLst);
                    }
                    RealGuestAttend = CorpEventGuestLstData.Select(c => c.wGuestAttend).Sum();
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
        private void LoadCategory() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> categoryList = new ObservableCollection<Option>();
                //statusList.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PROGRAMME_TYPE" && obj.wParentCode == "").ToList())
                        categoryList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                CategoryLst = categoryList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void LoadSubCategory() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> subCategoryList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0 && !string.IsNullOrEmpty(Category)) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "PROGRAMME_SUB_TYPE" && obj.wParentCode == Category).ToList())
                        subCategoryList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                SubCategoryLst = subCategoryList;
                SubCategory = "";

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void DownloadAgentTemplate() {
            SaveFileDialog sfd = new SaveFileDialog();
            sfd.Title = Lang.txtDownloadTemplate;
            sfd.Filter = "Excel|*.xls;*.xlsx";
            if (sfd.ShowDialog(Application.Current.MainWindow) == true) {
                var excel = new ExcelFile();
                //添加一張excel表單
                var sheet = excel.Worksheets.Add("Sheet1");
                //單元格
                var cell = sheet.Cells[0, 0];
                cell.Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 255));
                cell.Style.Font.Weight = ExcelFont.BoldWeight;
                cell.SetBorders(MultipleBorders.Outside, Color.SkyBlue, LineStyle.Thin);
                cell.Value = $"{Lang.mAgent}/{Lang.mAgentCode} \r\n" + $"(e.g. {Lang.txtAgentCodeTemplateExample})";

                var cell_one = sheet.Cells[0, 1];
                cell_one.Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 255));
                cell_one.Style.Font.Weight = ExcelFont.BoldWeight;
                cell_one.SetBorders(MultipleBorders.Outside, Color.SkyBlue, LineStyle.Thin);
                cell_one.Value = $"{Lang.txtCustomer}";

                var cell_two = sheet.Cells[0, 2];
                cell_two.Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 255));
                cell_two.Style.Font.Weight = ExcelFont.BoldWeight;
                cell_two.SetBorders(MultipleBorders.Outside, Color.SkyBlue, LineStyle.Thin);
                cell_two.Value = $"{Lang.wGuestInvited}";

                var cell_three = sheet.Cells[0, 3];
                cell_three.Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 255));
                cell_three.Style.Font.Weight = ExcelFont.BoldWeight;
                cell_three.SetBorders(MultipleBorders.Outside, Color.SkyBlue, LineStyle.Thin);
                cell_three.Value = $"{Lang.wConfirmGuestAttend}";

                //自適應寬度
                sheet.Columns[0].AutoFit();
                sheet.Columns[1].AutoFit();
                sheet.Columns[2].AutoFit();
                sheet.Columns[3].AutoFit();

                excel.Save(sfd.FileName);
                //自動打開excel文件
                Process.Start(sfd.FileName);
            }
        }

        private void ImportAgent() {
            OpenFileDialog ofd = new OpenFileDialog();
            ofd.Title = Lang.txtImportFromExcel;
            ofd.Filter = "Excel|*.xls;*.xlsx";
            ofd.Multiselect = false;
            if (ofd.ShowDialog() == true) {
                this.IsBusy = true;
                GetAgentLstByAngentCodeLstRp _rtn = null;
                try {
                    var excel = ExcelFile.Load(ofd.FileName);
                    CorpEventImportLst = new List<CorpEventImportModel>();
                    foreach (var ws in excel.Worksheets) {
                        for (int row = 1; row < ws.Rows.Count; row++) {
                            if (!string.IsNullOrEmpty(ws.Cells[row, 0].Value?.ToString().Replace(" ", "")))
                                CorpEventImportLst.Add(new CorpEventImportModel {
                                    wAgentCode = ws.Cells[row, 0].Value?.ToString().Replace(" ", ""),
                                    wCustomerName = ws.Cells[row, 1].Value?.ToString().Replace(" ", ""),
                                    wGuestInvited = Convert.ToInt32(ws.Cells[row, 2].Value?.ToString().Replace(" ", "")),
                                    wCfmGuestAttend = Convert.ToInt32(ws.Cells[row, 3].Value?.ToString().Replace(" ", ""))
                                });
                        }
                    }

                    List<string> agent = new List<string>();
                    agent.AddRange(CorpEventImportLst?.Where(obj => obj.wAgentCode != null).Select(obj => obj.wAgentCode).Distinct());
                    if (agent.Count > 0) {
                        _rtn = this._repository.GetAgentLstByAngentCodeLst(new GetAgentLstByAngentCodeLstRt {
                            pAgentCode = string.Join(",", agent),
                            pLangCd = LoginInfo.wUsrSysLang,
                            bIp = LoginInfo.wCurrentIp
                        });

                        if (_rtn?.msg == "OK") {
                            if (_rtn.wLst?.Any() == true) {
                                isContinueImport = true;

                                var isAgentExist = CorpEventAgentLstData?.Count(item => _rtn.wLst.FirstOrDefault(obj => obj.wAgentCodeIn == item.wAgentCodeIn) != null) > 0;
                                if (isAgentExist) {
                                    //邀請戶口已存在，重覆匯入將取代原來的資料，是否要繼續進行？
                                    if (MessageBox.Show(Lang.Msg_ImportExistsAgentForWaiting, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                                        isContinueImport = false;
                                        this.IsBusy = false;
                                        return;
                                    }
                                }

                                __CorpEventGuestLstImportData = new ObservableCollection<MarketingService.GetCorpEventGuestLstResult>();
                                //為導進來的記錄賦上戶口的wAgentCodeIn 對應的出席賓客
                                foreach (var item in CorpEventImportLst) {
                                    item.wAgentCodeIn = _rtn.wLst.FirstOrDefault(obj => obj.wAgentCode == item.wAgentCode || obj.wAgentCode_Old == item.wAgentCode || obj.wAgentCode_Display == item.wAgentCode)?.wAgentCodeIn;
                                    if (item.wAgentCodeIn != null) {
                                        item.wAgentCode_Display = _rtn.wLst.FirstOrDefault(obj => obj.wAgentCodeIn == item.wAgentCodeIn)?.wAgentCode_Display;
                                        item.wCName = _rtn.wLst.FirstOrDefault(obj => obj.wAgentCodeIn == item.wAgentCodeIn)?.wName;

                                        item.GetCorpEventGuestLst = new GetCorpEventGuestLstResult();
                                        item.GetCorpEventGuestLst.wGuestName = item.wCustomerName;
                                        item.GetCorpEventGuestLst.wGuestInvited = item.wGuestInvited;
                                        item.GetCorpEventGuestLst.wCfmGuestAttend = item.wCfmGuestAttend;
                                        item.GetCorpEventGuestLst.wGuestAttend = 0;
                                        item.GetCorpEventGuestLst.wStatus = 'A';
                                        item.GetCorpEventGuestLst.wAgentCodeIn = item.wAgentCodeIn;
                                        item.GetCorpEventGuestLst.wCorpEventRid = CorpEventLstResultData.RowID;
                                        item.GetCorpEventGuestLst.wUpdDt = DateTime.Now;

                                        __CorpEventGuestLstImportData.Add(item.GetCorpEventGuestLst);
                                    }

                                }

                                //備份原來的代理邀請名單
                                if (CorpEventAgentLstData != null) {
                                    __OriginalCorpEventAgentLstData = new ObservableCollection<GetCorpEventAgentLstResult>();
                                    __OriginalCorpEventAgentLstData = CorpEventAgentLstData;
                                } else {
                                    CorpEventAgentLstData = new ObservableCollection<MarketingService.GetCorpEventAgentLstResult>();
                                }

                                //分組取出每組的第一條數據,移除原先相同戶口的記錄，重新賦值
                                foreach (var __agentLst in CorpEventImportLst.Where(item => !string.IsNullOrWhiteSpace(item.wAgentCodeIn)).GroupBy(a => a.wAgentCodeIn).SelectMany(group => new[] { group.FirstOrDefault() }, (group, value) => value)) {
                                    if (CorpEventAgentLstData != null)
                                        CorpEventAgentLstData.Remove(CorpEventAgentLstData.Where(c => c.wAgentCodeIn == __agentLst.wAgentCodeIn)?.FirstOrDefault());

                                    var CorpEventAgentLstImportData = new MarketingService.GetCorpEventAgentLstResult();
                                    CorpEventAgentLstImportData.RowID = -1;
                                    CorpEventAgentLstImportData.wAgentCodeIn = __agentLst.wAgentCodeIn;
                                    CorpEventAgentLstImportData.wCorpEventRid = CorpEventLstResultData.RowID;
                                    CorpEventAgentLstImportData.wResponseType = "ATTEND";
                                    CorpEventAgentLstImportData.wGuestInvited = (CorpEventImportLst.Where(c => c.wAgentCodeIn == __agentLst.wAgentCodeIn)).Select(c => c.wGuestInvited).Sum();//要根據戶口進行匯總 item.wGuestInvited
                                    CorpEventAgentLstImportData.wGuestAttend = 0;
                                    CorpEventAgentLstImportData.wCfmGuestAttend = (CorpEventImportLst.Where(c => c.wAgentCodeIn == __agentLst.wAgentCodeIn)).Select(c => c.wCfmGuestAttend).Sum(); //要根據戶口進行匯總
                                    CorpEventAgentLstImportData.wStatus = 'A';
                                    CorpEventAgentLstImportData.wAgentCode_Display = __agentLst.wAgentCode_Display;
                                    CorpEventAgentLstImportData.wCName = __agentLst.wCName;
                                    CorpEventAgentLstImportData.wUpdDt = DateTime.Now;

                                    CorpEventAgentLstData.Add(CorpEventAgentLstImportData);
                                }
                                AgentResult = CorpEventAgentLstData.FirstOrDefault();
                                isContinueImport = true;
                            }
                        }
                    }

                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
                } finally {
                    this.IsBusy = false;
                }

            }
        }
    }

}
