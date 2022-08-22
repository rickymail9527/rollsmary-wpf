using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class IOUWarnLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOUWarnLstViewModel>(TypeKey);
        }

        #region private properties

        private OthersRepository _repository = new OthersRepository();
        private string __IOUType = "";
        private List<GetSMSResult> _SMSLst;


        #endregion private properties
        public IOUWarnLstViewModel() {
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }

        #region getters and setters
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = RollsMary.Share.Global.OptionLst.AgentSelectTypeLst.OptionsAll });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtLineGrp, pText_Text_Ext = Lang.txtLineGrp_Ext });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtShareGrp });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowDate = true, pDate_DateText = Lang.txtCutOffDate });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wOverdueDay });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = RollsMary.Share.Global.OptionLst.ReturnedMarkerTypeLst.OptionsAll });

                    InitControl();
                    //config event
                    _spvm.PropertyChanged += _spvm_PropertyChanged;
                    _spvm.UcDateVM.PropertyChanged += _spvm_PropertyChanged;
                    _spvm.UcList1VM.PropertyChanged += _spvm_PropertyChanged;
                    _spvm.UcList2VM.PropertyChanged += _spvm_PropertyChanged;
                }


                return _spvm;
            }
        }


        private string __wAgentInfo;
        public string wAgentInfo { get { return __wAgentInfo; } set { Set(() => wAgentInfo, ref __wAgentInfo, value); } }

        private string __wTestTel;
        public string wTestTel { get { return __wTestTel; } set { Set(() => wTestTel, ref __wTestTel, value); } }

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        private bool __IsSendSMSEnable = true;
        public bool IsSendSMSEnable { get { return __IsSendSMSEnable; } set { Set(() => IsSendSMSEnable, ref __IsSendSMSEnable, value); } }



        private List<GetIOUWarnSMSResult> __IOUWarnSMSWorkingLst = new List<GetIOUWarnSMSResult>();
        private ObservableCollection<GetIOUWarnSMSResult> __IOUWarnSMSLst = new ObservableCollection<GetIOUWarnSMSResult>();
        public ObservableCollection<GetIOUWarnSMSResult> IOUWarnSMSLst { get { return __IOUWarnSMSLst; } set { Set(() => IOUWarnSMSLst, ref __IOUWarnSMSLst, value); } }

        private ObservableCollection<GetIOUWarnSMSResult> __IOULst;
        public ObservableCollection<GetIOUWarnSMSResult> IOULst { get { return __IOULst; } set { Set(() => IOULst, ref __IOULst, value); } }


        private bool __IsChkAll = false;

        public bool IsChkAll {
            get { return __IsChkAll; }
            set { Set(() => IsChkAll, ref __IsChkAll, value); }
        }


        #endregion getters and setters

        #region ICommands
        private ICommand __GenSMSCommnd;
        public ICommand GenSMSCommnd {
            get {
                if (__GenSMSCommnd == null) {
                    __GenSMSCommnd = new RelayCommand(GenSMSWarn);
                }
                return __GenSMSCommnd;
            }
        }

        private ICommand __SendSmsCommand;
        public ICommand SendSmsCommand {
            get {
                if (__SendSmsCommand == null) {
                    __SendSmsCommand = new RelayCommand(SendSMS);
                }
                return __SendSmsCommand;
            }
        }

        private ICommand __ChkAllCommand;
        public ICommand ChkAllCommand {
            get {
                if (__ChkAllCommand == null) {
                    __ChkAllCommand = new RelayCommand<object>((value) => ChkAllRows(value));
                }
                return __ChkAllCommand;
            }
        }


        private RelayCommand<object> __exportCommand;
        public RelayCommand<object> ExportCommand
        {
            get
            {
                if (__exportCommand == null)
                {
                    __exportCommand = new RelayCommand<object>((pListView) => OnExportCommand(pListView));
                }
                return __exportCommand;
            }
        }

        private RelayCommand<object> __exportAllCommand;
        public RelayCommand<object> ExportAllCommand
        {
            get
            {
                if (__exportAllCommand == null)
                {
                    __exportAllCommand = new RelayCommand<object>((pListView) => OnExportAllCommand(pListView));
                }
                return __exportAllCommand;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        #endregion ICommands

        #region public functions
        public override void Preload() {
            _spvm.UcDateVM.wDate = _spvm.UcDateVM.wDate ?? DateTime.Now;

            switch (ParamIn.bFunctionCd) {
                case "IOUWARNLST":
                    FunctionCd = ViewModelCode.IOUWARNLST;
                    TitleName = Lang.txtIOUWarnLst;
                    this.TitleName = Lang.txtIOUWarnLst;
                    __IOUType = "IOU";
                    break;
                case "IOUWARNLST_Y":
                    FunctionCd = ViewModelCode.IOUWARNLST_Y;
                    TitleName = Lang.txtIOUWarnLst + "(" + Lang.global_txtOperate + ")";
                    this.TitleName = Lang.txtIOUWarnLst + "(" + Lang.global_txtOperate + ")";
                    __IOUType = "Y";

                    break;
                case "IOUWARNLST_F":
                    FunctionCd = ViewModelCode.IOUWARNLST_F;
                    TitleName = Lang.txtIOUWarnLst + "(" + Lang.global_txtForeign + ")";
                    this.TitleName = Lang.txtIOUWarnLst + "(" + Lang.global_txtForeign + ")";
                    __IOUType = "F";
                    break;
                case "IOUWARNLST_CH":
                    FunctionCd = ViewModelCode.IOUWARNLST_CH;
                    TitleName = Lang.txtIOUWarnLst + "(" + Lang.txtCashLoan + ")";
                    this.TitleName = Lang.txtIOUWarnLst + "(" + Lang.txtCashLoan + ")";
                    __IOUType = "CH";
                    _spvm.UcList1VM.ItemList = _spvm.UcList1VM.ItemList.Where(w => w.Key != "Y" && w.Key != "D").ToList();
                    _spvm.UcList2VM.ItemList = _spvm.UcList2VM.ItemList.Where(w => w.Key != "N").ToList();
                    //_spvm.UcList1VM.ItemList.Where(w => w.Key == "Y" || w.Key == "D").Foreach(f => f.IsEnabled = false);
                    //_spvm.UcList2VM.ItemList.Where(w => w.Key == "N").Foreach(f => f.IsEnabled = false);
                    _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(e => e.Key == "Y").FirstOrDefault();
                    break;
            }
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SMSCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);


            base.Preload();
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.IOUWARNLST;
            TitleName = Lang.txtIOUWarnLst;
            __IOUType = "IOU";
            ModuleTitle = Lang.txtIOUWarnLst;
            base.Set_ViewModel();
        }
        public override void Run_ExportCommand() {
            OnExportReport();
            base.Run_ExportCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            IsChkAll = false;
            LoadIOUWarnData();
            base.Run_SearchCommand();
        }

        public override void Run_SaveCommand() {
            //var _q = IOUWarnSMSLst.Where(q => q.wIsSelect > 0);
            //__IOUWarnSMSWorkingLst = _q.ToList();
            SaveIOUWarn();
            base.Run_SaveCommand();
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && 
                (pFunctionCd == ViewModelCode.IOUWARNLST || pFunctionCd == ViewModelCode.IOUWARNLST_Y || pFunctionCd == ViewModelCode.IOUWARNLST_CH || pFunctionCd == ViewModelCode.IOUWARNLST_F)) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
            } else {

                ActionType _ActionType = (ActionType)Utils.ParseEnum<ActionType>(pActionType);
                switch (_ActionType) {
                    case ActionType.INSERT:
                        GenSMSWarnData();
                        break;
                    case ActionType.SMS:
                        //SaveIOUWarn();
                        AddSMSRecord();
                        break;
                }
                base.px_ProcessAction(pFunctionCd, pActionType, pParam);
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetIOUWarnSMSResult>(pListView);
        //}

        #endregion

        #region private functions

        private void InitControl() {
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(e => e.Key == "N").FirstOrDefault();
            if (ParamIn != null && ParamIn.bFunctionCd == "IOUWARNLST_CH") {
                _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(e => e.Key == "Y").FirstOrDefault();
            } else {
                _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(e => e.Key == "N").FirstOrDefault();
            }
            _spvm.UcDateVM.wDate = DateTime.UtcNow.AddHours(8).AddDays(-1).Date;
        }

        private void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wText2":
                    return;
                default:
                    LoadAgentInfo();
                    break;
            }
        }

        private void __UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadIOUWarnDataByPage();
                    }
                    break;
            }
        }

        private void LoadAgentInfo() {
            if (_spvm.UcList2VM.SelectedItem.Key == "Y") {
                _spvm.wText3 = "";
            }
            try {
                wAgentInfo = Lang.global_txtAgent + ": " + ((_spvm.UcAgentCodeVM.wAgentCodeText == "") ? Lang.txtAll : _spvm.UcAgentCodeVM.wAgentCodeText) + Environment.NewLine +
                                   " (" + this.GetAgentSelectTypeLstStr(_spvm.UcList1VM.SelectedItem.Key) + ")" + Environment.NewLine +
                                   Lang.txtLineGrp + ": " + ((_spvm.wText1 == "") ? Lang.txtAll : _spvm.wText1) + Environment.NewLine +
                                   Lang.txtCutOffDate + ": " + ((_spvm.UcDateVM.wDate == null) ? "---" :
                                                               ((DateTime)_spvm.UcDateVM.wDate).ToString(ConstantString.STR_DATE)) + Environment.NewLine +
                                   Lang.wOverdueDay + ": " + _spvm.wText3 + Environment.NewLine +
                                   " (" + this.GetReturnedMarkerTypeOptStr(_spvm.UcList2VM.SelectedItem.Key) + ")";

            } catch { }
        }

        private string GetAgentSelectTypeLstStr(string pType) {
            string _rtnStr = "---";

            switch (pType) {
                case "N":
                    _rtnStr = Lang.global_txtStanda;
                    break;

                case "Y":
                    _rtnStr = Lang.txtShareWithDownLine;
                    break;

                case "D":
                    _rtnStr = Lang.txtDirectCreditAccWithDownLine;
                    break;
            }

            return _rtnStr;
        }

        private string GetReturnedMarkerTypeOptStr(string pType) {
            string _rtnStr = "---";

            switch (pType) {
                case "Y":
                    _rtnStr = Lang.global_optMarker_M;
                    break;

                case "N":
                    _rtnStr = Lang.txtNonExpiredMarker;
                    break;

                case "I":
                    _rtnStr = Lang.txtOnlyInterest_Opt;
                    break;
            }

            return _rtnStr;
        }

        private async void LoadIOUWarnData() {
            IsBusy = true;
            //reset collection
            IOULst = null;
            try {
                string _agentCodeIn = "";
                int? _overDueDays = null;
                if (_spvm.UcAgentCodeVM.wAgentCodeIn != null) _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                if (_spvm.wText3 != "") _overDueDays = Convert.ToInt16(_spvm.wText3);
                GetIOUWarnSMSRt _rp = new GetIOUWarnSMSRt() {
                    pAgentCodeIn = _agentCodeIn,
                    pShowSubLevel = _spvm.UcList1VM.SelectedItem.Key,
                    pShowOverDue = _spvm.UcList2VM.SelectedItem.Key,
                    pDate = _spvm.UcDateVM.wDate,
                    pShowLineGrp = _spvm.wText1,
                    pShowShareGrp = _spvm.wText2,
                    pOverDueDays = _overDueDays,
                    pLineGrp = LoginInfo.wLineGrp,
                    pMType = __IOUType,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue
                };

                GetIOUWarnSMSRp _u = await _repository.GetIOUWarnSMS(_rp);
                if (_u.wRecordCount > 0) {
                    IOUWarnSMSLst = new ObservableCollection<GetIOUWarnSMSResult>(_u.wLst);
                    foreach (var item in IOUWarnSMSLst) {
                        item.PropertyChanged += item_PropertyChanged;
                    }
                    UcPagerVM.RecordCount = IOUWarnSMSLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    //LoadIOUWarnDataByPage();
                    __UcPagerVM.PageNum = 1;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (IOUWarnSMSLst != null) {
                        foreach (var item in IOUWarnSMSLst) {
                            item.PropertyChanged -= item_PropertyChanged;
                        }
                        IOUWarnSMSLst.Clear();
                    }
                    //reset properties
                    UcPagerVM.RecordCount = 0;
                    UcPagerVM.PageNum = 1;

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        void item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wMessage":
                case "wNeedNotSend":
                case "wSend":
                case "wSendDateTime":
                    var obj = sender as GetIOUWarnSMSResult;
                    obj.wHasChanged = true;
                    break;
            }
        }
        //生成SMS短訊
        private void GenSMSWarn() {
            if (_spvm.UcList1VM.SelectedItem.Key == "" || _spvm.UcList2VM.SelectedItem.Key == "") {
                if (this.FunctionCd == "IOUWARNLST_CH") {
                    ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + ":" + Lang.global_txtStanda + ", " +
                                                             Lang.global_optMarker_M + "/" + Lang.txtOnlyInterest_Opt);
                } else {
                    ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + ":" + Lang.global_txtStanda + "/" + Lang.txtShareWithDownLine + "/" + Lang.txtDirectCreditAccWithDownLine + ", " +
                                                                                 Lang.global_optMarker_M + "/" + Lang.txtNonExpiredMarker + "/" + Lang.txtOnlyInterest_Opt);
                }
                return;
            } else if (_spvm.UcList1VM.SelectedItem.Key == "N" && _spvm.UcList2VM.SelectedItem.Key == "N" && string.IsNullOrEmpty(SearchPanelVM.wText3)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrMissingOverdueDay);
                return;
            } else {
                if (MessageBox.Show(Lang.txtBtnGenIOUWarnSMS + " (" + Lang.global_MsgInfoOverwriteOldRec + ") ?", Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { bActionType = ActionType.INSERT });
                }
            }
        }

        private void SendSMS() {
            var _q = IOUWarnSMSLst.Where(q => q.wSend == "N" && q.wIsSending == "N" && q.wIsSelect > 0);
            if (!_q.Any()) {
                ShowMessage(DialogType.Information, Lang.global_msgErrRecordNotFound);
            } else {
                __IOUWarnSMSWorkingLst = _q.ToList();
                Check_ActionCodeProcess(ActionType.SMS.ToString(), new ModelBase() { });
            }
        }

        private void OnExportReport() {
            string _strExtend = "";
            string _agentCodeIn = "";
            string _showLevel = "";
            int? _overDueDays = null;
            if (_spvm.UcList1VM.SelectedItem.Key == "" || _spvm.UcList2VM.SelectedItem.Key == "") {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + ":" + Lang.global_txtStanda + "/" + Lang.txtShareWithDownLine + ", " +
                                                            Lang.txtNonExpiredMarker + "/" + Lang.txtNonExpiredMarker);
                return;
            }
            //
            if (_spvm.UcAgentCodeVM.wAgentCodeIn != "") _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
            if (_spvm.wText3 != "") _overDueDays = Convert.ToInt16(_spvm.wText3);
            // 0 - All, 3 - Share Only
            _showLevel = (_spvm.UcList1VM.SelectedItem.Key == "N") ? "0" : "3";
            //
            _strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pTranType={2}&pShowSubLevel={3}&pShowOverDue={4}&" +
                                      "pCutOffDate={5}&pShowLevel={6}&pShowLineGrp={7}&pOverDueDays={8}&pLineGrp={9}&pGenSMS={10}&pUpdBy={11}&pType={12}",
                                      "rIOUWarnList", _agentCodeIn, "O", _spvm.UcList1VM.SelectedItem.Key, (_spvm.UcList2VM.SelectedItem.Key == "") ? "N" : _spvm.UcList2VM.SelectedItem.Key,
                                      Utils.DateTimeToString(_spvm.UcDateVM.wDate), _showLevel,
                                      _spvm.wText1, _overDueDays, LoginInfo.wLineGrp, "N", 0, __IOUType);

            Call_ExcelExport(_strExtend, base.FunctionCd);
        }
        private async void GenSMSWarnData() {
            IsBusy = true;
            try {
                OnExportReport();
                string _agentCodeIn = "";
                string _showLevel = "";
                int? _overDueDays = null;
                // Generate eIOUWarn Data
                if (_spvm.UcAgentCodeVM.wAgentCodeIn != null) _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                if (_spvm.wText3 != "") _overDueDays = Convert.ToInt16(_spvm.wText3);
                // 0 - All, 3 - Share Only
                _showLevel = (_spvm.UcList1VM.SelectedItem.Key == "N") ? "0" : "3";
                //2017-03-23 分多貨幣，和報表用同一個sp：GetIOUWarnList,而GetIOUWarnListRollex已經沒用了
                GetIOUWarnListRt _rt = new GetIOUWarnListRt() {
                    pAgentCodeIn = _agentCodeIn,
                    pTranType = "O",
                    pShowSubLevel = _spvm.UcList1VM.SelectedItem.Key,
                    pShowOverDue = (_spvm.UcList2VM.SelectedItem.Key == "") ? "N" : _spvm.UcList2VM.SelectedItem.Key,
                    pDate = _spvm.UcDateVM.wDate,
                    pShowLevel = _showLevel,
                    pShowLineGrp = _spvm.wText1,
                    pOverDueDays = _overDueDays,
                    pLineGrp = LoginInfo.wLineGrp,
                    pUpdBy = LoginInfo.wUserRid,
                    pGenSMS = "Y",
                    pMType = __IOUType,
                };

                //GetIOUWarnListRollexRt _rt = new GetIOUWarnListRollexRt() {
                //    pAgentCodeIn = _agentCodeIn,
                //    pTranType = "O",
                //    pShowSubLevel = _spvm.UcList1VM.SelectedItem.Key,
                //    pShowOverDue = (_spvm.UcList2VM.SelectedItem.Key == "") ? "N" : _spvm.UcList2VM.SelectedItem.Key,
                //    pDate = _spvm.UcDateVM.wDate,
                //    pShowLevel = _showLevel,
                //    pShowLineGrp = _spvm.wText1,
                //    pOverDueDays = _overDueDays,
                //    pLineGrp = LoginInfo.wLineGrp,
                //    pUpdBy = LoginInfo.wUserRid,
                //    pGenSMS = "Y",
                //    pMType = __IOUType,
                //};
                GetIOUWarnListRp _u = await _repository.GetIOUWarnList(_rt);
                if (_u.wRecordCount > 0) {
                    LoadIOUWarnData();
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }

        private async void AddSMSRecord() {
            IsBusy = true;
            try {
                IsSendSMSEnable = false;
                List<RollsMary.Share.Models.SMS.eSMSExten> _smsLst = new List<Share.Models.SMS.eSMSExten>();
                List<RollsMary.Share.Models.SMS.eSMSMessage> _smsMsgLst = new List<Share.Models.SMS.eSMSMessage>();
                GetUsrSMSTelRt _usrTelRt = new GetUsrSMSTelRt();
                GetUsrSMSTelRp _usrTelRp = new GetUsrSMSTelRp();
                List<Share.Models.SMS.eSMSTelDtl> _agentTelList = new List<Share.Models.SMS.eSMSTelDtl>();
                List<GetIOUWarnSMSResult> _UpdateIOUWarnSMSList = new List<GetIOUWarnSMSResult>();
                foreach (GetIOUWarnSMSResult _data in IOUWarnSMSLst) {
                    if (_data.wNeedNotSend == 'N' && _data.wIsSelect > 0) {
                        //_usrTelRt = new GetUsrSMSTelRt() { pAgentCodeIn = string.IsNullOrEmpty(wTestTel) ? _data.wAgentCodeIn : wTestTel, pCustomerRid = 0, pSMSType = SMSTemplateType.SMS_IOUWARN.ToString(), pType = "AGENT", pUserLineGrp = "" };
                        //_usrTelRp = _repository.GetUsrSMSTel(_usrTelRt);
                        //if (_usrTelRp.wRecordCount > 0) {
                        //    foreach (GetUsrSMSTelResult _telRecord in _usrTelRp.wLst) {
                        //        _agentTelList.Add(new Share.Models.SMS.eSMSTelDtl() { wTelNo = _telRecord.wTel, wAgentCodeIn = _telRecord.wAgentCodeIn });
                        //    }
                        //} else {
                        //    _usrTelRt = new GetUsrSMSTelRt() { pAgentCodeIn = string.IsNullOrEmpty(wTestTel) ? _data.wAgentCodeIn : wTestTel, pCustomerRid = 0, pSMSType = "", pType = "AGENT", pUserLineGrp = "" };
                        //    _usrTelRp = _repository.GetUsrSMSTel(_usrTelRt);
                        //    if (_usrTelRp.wRecordCount > 0) {
                        //        GetUsrSMSTelResult _telRecordFirst = _usrTelRp.wLst.FirstOrDefault();
                        //        _agentTelList.Add(new Share.Models.SMS.eSMSTelDtl() { wTelNo = _telRecordFirst.wTel, wAgentCodeIn = _telRecordFirst.wAgentCodeIn });
                        //    }
                        //}

                        ////測試號碼 
                        //if (((_agentTelList == null || _agentTelList.Count() == 0)) && !string.IsNullOrEmpty(wTestTel)) {
                        //    _agentTelList.Add(new Share.Models.SMS.eSMSTelDtl() { wTelNo = wTestTel, wAgentCodeIn = wTestTel });
                        //}

                        RollsMary.Share.Models.SMS.eSMSExten _sms = new RollsMary.Share.Models.SMS.eSMSExten() {
                            RowID = _data.RowID,
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wCurDateTime = DateTime.UtcNow.AddHours(8),
                            wDate = LoginInfo.wInputDate ?? new DateTime(DateTime.UtcNow.AddHours(8).Year, DateTime.UtcNow.AddHours(8).Month, DateTime.UtcNow.AddHours(8).Day),
                            wLineGrp = LoginInfo.wLineGrp,
                            wMessage = _data.wMessage,
                            wSendDateTime = DateTime.UtcNow.AddHours(8),
                            wSendGrp = string.IsNullOrEmpty(wTestTel) ? _data.wAgentCodeIn : wTestTel,
                            wShift = LoginInfo.wInputShift,
                            wStatus = "Q",
                            wRoomId = LoginInfo.wRoomId,
                            wType = "SMS_IOUWARN",
                            wUpdBy = UpdateUserRid ?? LoginInfo.wUserRid,
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wSendType = "AGENT"
                        };
                        //Share.Models.SMS.eSMSMessage _msg = new Share.Models.SMS.eSMSMessage {
                        //    wLang = "HKG",
                        //    wRefRowID = _smsLst.Count,
                        //    wMessage = _data.wMessage
                        //};
                        //_smsMsgLst.Add(_msg);
                        _smsLst.Add(_sms);

                        _data.wSend = "Y";
                        _data.wSendDateTime = DateTime.UtcNow.AddHours(8);
                    }
                    _data.wUpdBy = UpdateUserRid ?? 0;
                    _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _UpdateIOUWarnSMSList.Add(_data);
                }

                char[] _langSeparators = new char[] { '|' };
                string __langStr = "HKG";
                string[] _lang = __langStr.Split(_langSeparators, StringSplitOptions.None);
                List<Share.Models.SMS.eSMSTelDtl> _eSMSTelDtlLst = new List<Share.Models.SMS.eSMSTelDtl>();
                foreach (string _l in _lang) {
                    foreach (Share.Models.SMS.eSMSTelDtl _agentTel in _agentTelList) {
                        _agentTel.wLang = _l;
                        _eSMSTelDtlLst.Add(_agentTel);
                    }
                }

                //List<GetIOUWarnSMSResult> _copyIOUWarnSMSLst = new List<GetIOUWarnSMSResult>();
                //if (IOUWarnSMSLst != null && IOUWarnSMSLst.Count > 0) {

                //    foreach (GetIOUWarnSMSResult item in IOUWarnSMSLst) {
                //        GetIOUWarnSMSResult _new = Utils.CastWithPropertyNames<GetIOUWarnSMSResult>(item);
                //        _new.PropertyChanged += item_PropertyChanged;
                //        _copyIOUWarnSMSLst.Add(_new);
                //    }
                //}

                //foreach (var item in _copyIOUWarnSMSLst.Where(q => q.wNeedNotSend == 'N' && q.wSend == "N")) {
                //    item.wSendDateTime = DateTime.UtcNow.AddHours(8);
                //    item.wSend = "Y";
                //}

                //List<GetIOUWarnSMSResult> _list = new List<GetIOUWarnSMSResult>();
                //if (_copyIOUWarnSMSLst != null && _copyIOUWarnSMSLst.Count > 0) {
                //    foreach (GetIOUWarnSMSResult item in _copyIOUWarnSMSLst.Where(x => x.wHasChanged)) {
                //        item.wUpdBy = UpdateUserRid ?? (LoginInfo.wUserRid ?? 0);
                //        item.wUpdDt = DateTime.UtcNow.AddHours(8);
                //        _list.Add(item);
                //    }
                //}

                SetProcessSMSToQueProcsV2Rt _rt = new SetProcessSMSToQueProcsV2Rt() {
                    pDataSMS = _smsLst.ToArray(),
                    pTel = string.IsNullOrEmpty(wTestTel) ? "" : wTestTel,
                    pDate = (DateTime)_spvm.UcDateVM.wDate,
                    pMType = __IOUType,
                    //pDataSMSMsg = _smsMsgLst.ToArray(),
                    //pDataSMSTelDtl = _eSMSTelDtlLst.ToArray(),
                    pDataIOUWarn = _UpdateIOUWarnSMSList.ToArray(),
                    pMainCompNo = LoginInfo.wCompNo,
                    pActionType = 'U',
                    pNonceToken = String.Empty
                };


                OnlyMsgRp _u = await _repository.SetProcessSMSToQueProcsV2(_rt);
                if (_u.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.txtSendSMSToQueProcs);
                    //foreach (var item in IOUWarnSMSLst.Where(q => q.wNeedNotSend == 'N' && q.wSend == "N")) {
                    //    item.wSendDateTime = DateTime.UtcNow.AddHours(8);
                    //    item.wSend = "Y";
                    //}
                    //SaveIOUWarn();
                    LoadIOUWarnData();
                } else {
                    ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _u.msg);
                }

            } finally {
                IsBusy = false;
                IsSendSMSEnable = true;
            }
        }

        private async void SaveIOUWarn() {
            IsBusy = true;
            try {
                List<GetIOUWarnSMSResult> _list = new List<GetIOUWarnSMSResult>();
                if (IOUWarnSMSLst != null && IOUWarnSMSLst.Count > 0) {
                    foreach (GetIOUWarnSMSResult item in IOUWarnSMSLst) {
                        item.wUpdBy = UpdateUserRid ?? (LoginInfo.wUserRid ?? 0);
                        item.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _list.Add(item);
                    }
                    SetIOUWarnRt _rt = new SetIOUWarnRt() { pData = _list.ToArray(), bActionType = 'U' };
                    string _msg = await _repository.SetIOUWarn(_rt);
                    if (_msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
                    }
                    LoadIOUWarnData();
                }
            } finally {
                IsBusy = false;
            }
        }

        private void LoadIOUWarnDataByPage() {
            if (IOUWarnSMSLst != null) {
                IOULst = new ObservableCollection<GetIOUWarnSMSResult>(IOUWarnSMSLst.Skip((UcPagerVM.PageNum - 1) * 20).Take(UcPagerVM.PageSize));
            }
        }

        private void ChkAllRows(object value) {
            if (value is bool) {
                if (IOUWarnSMSLst != null) {
                    bool flag = Convert.ToBoolean(value);
                    //IOULst.ForEach(e => e.wIsSelect = ((flag == true) ? 1 : 0));
                    foreach (var item in IOUWarnSMSLst) {
                        item.wIsSelect = ((flag == true) ? 1 : 0);
                    }
                }
            }
        }

        private void OnExportCommand(object pListView)
        {
            if (pListView is ListView)
            {
                //Share.Helper.Report.ExportToExcel.Export<GetCurrencyRateResult>((pListView as ListView).ItemsSource.Cast<GetCurrencyRateResult>().ToList());
                Share.Helper.Report.ExportToExcel.ExportFromListView<GetIOUWarnSMSResult>(pListView as ListView);
            }
        }

        private void OnExportAllCommand(object pListView)
        {
            if (pListView is ListView)
            {
                ExportAll(pListView as ListView);
            }
        }

        private async void ExportAll(ListView pListView)
        {
            try
            {
                IsBusy = true;

                string _agentCodeIn = "";
                int? _overDueDays = null;
                if (_spvm.UcAgentCodeVM.wAgentCodeIn != null) _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                if (_spvm.wText3 != "") _overDueDays = Convert.ToInt16(_spvm.wText3);
                GetIOUWarnSMSRt _rp = new GetIOUWarnSMSRt()
                {
                    pAgentCodeIn = _agentCodeIn,
                    pShowSubLevel = _spvm.UcList1VM.SelectedItem.Key,
                    pShowOverDue = _spvm.UcList2VM.SelectedItem.Key,
                    pDate = _spvm.UcDateVM.wDate,
                    pShowLineGrp = _spvm.wText1,
                    pShowShareGrp = _spvm.wText2,
                    pOverDueDays = _overDueDays,
                    pLineGrp = LoginInfo.wLineGrp,
                    pMType = __IOUType,
                    bPageNum = 1,
                    bPageSize = Int32.MaxValue
                };

                GetIOUWarnSMSRp _u = await _repository.GetIOUWarnSMS(_rp);

                if (_u.msg == "OK")
                {
                    if (_u.wRecordCount > 0)
                    {
                        Share.Helper.Report.ExportToExcel.ExportFromListView<GetIOUWarnSMSResult>(pListView as ListView, _u.wLst);
                    }
                    else
                    {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                else
                {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            }
            finally
            {
                IsBusy = false;
            }
        }
        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {
                if (ParamIn?.bFunctionCd == ViewModelCode.IOUWARNLST) {
                    SearchStr = "信貸 - 借貸提示 - 戶主";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUWARNLST, bType = "ShowNameColumn" }, ViewModelCode.IOUWARNLST);
                }

                if (ParamIn?.bFunctionCd == ViewModelCode.IOUWARNLST_Y) {
                    SearchStr = "信貸 - 借貸提示(營運) - 戶主";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUWARNLST_Y, bType = "ShowNameColumn" }, ViewModelCode.IOUWARNLST_Y);
                }

                if (ParamIn?.bFunctionCd == ViewModelCode.IOUWARNLST_F) {
                    SearchStr = "信貸 - 借貸提示(海外) - 戶主";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUWARNLST_F, bType = "ShowNameColumn" }, ViewModelCode.IOUWARNLST_F);
                }

                if (ParamIn?.bFunctionCd == ViewModelCode.IOUWARNLST_CH) {
                    SearchStr = "信貸 - 借貸提示(個人) - 戶主";
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOUWARNLST_CH, bType = "ShowNameColumn" }, ViewModelCode.IOUWARNLST_CH);
                }

                SearchStr = "";
                return;
            }

        }


        #endregion private functions
    }

}
