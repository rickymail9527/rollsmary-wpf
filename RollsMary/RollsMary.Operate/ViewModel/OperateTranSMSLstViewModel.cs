using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運每日訊息表
    /// </summary>
    public class OperateTranSMSLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateTranSMSLstViewModel>(TypeKey);
        }

        #region properties      

        private OperateDbRepository __repositoryDb;
        private string __PageActionType;

        #endregion properties

        #region constructor

        public OperateTranSMSLstViewModel() {
            __repositoryDb = new OperateDbRepository();
            GenSMSCommand = new RelayCommand(GenSMSData);
            SendSMSCommand = new RelayCommand(SendSMS);
        }

        #endregion

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //截數日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pDateIsShowDate = true, pDate_DateText = Lang.txtCutOffDate, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;
                    _spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;
                    InitControl();
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetOperateSMSResult> _AllOperateSMSLst;
        public ObservableCollection<GetOperateSMSResult> AllOperateSMSLst { get { return _AllOperateSMSLst; } set { Set(() => AllOperateSMSLst, ref _AllOperateSMSLst, value); } }

        private ObservableCollection<GetOperateSMSResult> _OperateSMSLst;
        public ObservableCollection<GetOperateSMSResult> OperateSMSLst { get { return _OperateSMSLst; } set { Set(() => OperateSMSLst, ref _OperateSMSLst, value); } }

        private RollsMary.Base.ViewModel.UserControls.UcPagerViewModel _UcPagerVM;
        public RollsMary.Base.ViewModel.UserControls.UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new Base.ViewModel.UserControls.UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private string _wCondition;
        public string wCondition { get { return _wCondition; } set { Set(() => wCondition, ref _wCondition, value); } }

        private string _wTestTel;
        public string wTestTel { get { return _wTestTel; } set { Set(() => wTestTel, ref _wTestTel, value); } }

        #endregion

        #region ICommand

        public ICommand GenSMSCommand { get; set; }

        public ICommand SendSMSCommand { get; set; }

        private ICommand _ChkAllCommand;
        public ICommand ChkAllCommand {
            get {
                if (_ChkAllCommand == null) {
                    _ChkAllCommand = new RelayCommand<object>(ChkAllRecord);
                }
                return _ChkAllCommand;
            }
        }

        private ICommand _ChkCommand;
        public ICommand ChkCommand {
            get {
                if (_ChkCommand == null) {
                    _ChkCommand = new RelayCommand<object>(ChkRecord);
                }
                return _ChkCommand;
            }
        }

        #endregion

        #region public function

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATETRANSMSLST;
            this.TitleName = Lang.typeOPERATETRANSMSLST_Core;
            ModuleTitle = "OperateTranSMS Lst";

            Set_CommandEnable(CommandLst.SMSCommand, false);
            base.Set_ViewModel();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "INSERT") {
                OnGenSMSData();
            } else {
                OnSendSMS();
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetOperateSMSResult>(pListView);
        //}

        #endregion

        #region private function

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadDataByPage();
                    }
                    break;
            }
        }

        void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            GenerateCondition();
        }

        void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            GenerateCondition();
        }

        private void InitControl() {
            _spvm.UcAgentCodeVM.Reset();
            _spvm.UcDateVM.wDate = DateTime.UtcNow.AddHours(8).AddDays(-1).Date;
        }

        private void GenerateCondition() {
            try {
                wCondition = Lang.txtAgentCode + ": " + ((_spvm.UcAgentCodeVM.wAgentCode == null) ? Lang.global_txtAll : _spvm.UcAgentCodeVM.wAgentCode) + Environment.NewLine +
                                   Lang.txtCutOffDate + ": " + ((_spvm.UcDateVM.wDate == null) ? "---" :
                                                               ((DateTime)_spvm.UcDateVM.wDate).ToString(ConstantString.STR_DATE));
            } catch { }
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                GetOperateSMSRt _rt = new GetOperateSMSRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.AgentData == null ? "" : _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn,
                    pDate = _spvm.UcDateVM.wDate,
                    pSMSType = "DAILY",
                    bPageNum = 1,
                    bPageSize = int.MaxValue
                };
                if (AllOperateSMSLst != null) {
                    foreach (var item in AllOperateSMSLst) {
                        item.PropertyChanged -= item_PropertyChanged;
                    }
                    AllOperateSMSLst.Clear();
                }
                GetOperateSMSRp _u = await __repositoryDb.GetOperateSMS(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        AllOperateSMSLst = new ObservableCollection<GetOperateSMSResult>(_u.wLst);
                        foreach (var item in AllOperateSMSLst) {
                            item.PropertyChanged += item_PropertyChanged;
                        }
                        UcPagerVM.RecordCount = AllOperateSMSLst.FirstOrDefault().wCnt ?? 0;
                        //LoadDataByPage();
                        _UcPagerVM.PageNum = 1;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (OperateSMSLst != null) {
                            OperateSMSLst.Clear();
                        }
                        if (AllOperateSMSLst != null) {
                            AllOperateSMSLst.Clear();
                        }
                        UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void LoadDataByPage() {
            if (AllOperateSMSLst != null) {
                OperateSMSLst = new ObservableCollection<GetOperateSMSResult>(AllOperateSMSLst.Skip((UcPagerVM.PageNum - 1) * 20).Take(UcPagerVM.PageSize));
            }
        }

        void item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wMessage":
                case "wNeedNotSend":
                case "wSend":
                case "wSendDateTime":
                    var obj = sender as GetOperateSMSResult;
                    obj.wHasChanged = true;
                    break;
            }
        }

        private void ChkAllRecord(object sender) {
            CheckBox _cbCheckAll = sender as CheckBox;
            bool _isChecked = _cbCheckAll.IsChecked.Value;
            if (OperateSMSLst != null) {
                foreach (var item in OperateSMSLst) {
                    item.wIsSelect = (_isChecked == true) ? 1 : 0;
                }
            }
        }

        private void ChkRecord(object sender) {
            CheckBox _ckb = sender as CheckBox;
            bool _isChecked = _ckb.IsChecked.Value;
            GetOperateSMSResult __opSMS = _ckb.DataContext as GetOperateSMSResult;
            __opSMS.wIsSelect = (_isChecked == true) ? 1 : 0;
        }

        private async void SaveData() {
            IsBusy = true;
            try {
                if (OperateSMSLst != null) {
                    List<GetOperateSMSResult> _list = new List<GetOperateSMSResult>();
                    foreach (GetOperateSMSResult item in AllOperateSMSLst.Where(x => x.wHasChanged)) {
                        item.wUpdBy = UpdateUserRid ?? (LoginInfo.wUserRid ?? 0);
                        item.wUpdDt = DateTime.UtcNow.AddHours(8);
                        _list.Add(item);
                    }
                    SetOperateTranSMSRt _rt = new SetOperateTranSMSRt() {
                        pData = _list.ToArray(),
                        pUpdBy = UpdateUserRid ?? LoginInfo.wUserRid,
                        pUpdDt = DateTime.UtcNow.AddHours(8)
                    };
                    OnlyMsgRp _u = await __repositoryDb.SetOperateTranSMS(_rt);
                    if (_u.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        LoadData();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                    }

                }
            } finally {
                IsBusy = false;
            }
        }

        private void GenSMSData() {
            if (MessageBox.Show(Lang.txtBtnGenIOUWarnSMS + " (" + Lang.global_MsgInfoOverwriteOldRec + ") ?", Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                //__PageActionType = "New";
                Check_ActionCodeProcess(ActionType.INSERT.ToString(), new ModelBase() { });
            }
        }

        private async void OnGenSMSData() {
            IsBusy = true;
            try {
                GenOperateDailySMSRt _rt = new GenOperateDailySMSRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pSMSType = "DAILY",
                    pDate = _spvm.UcDateVM.wDate,
                    pGenSMS = "Y",
                    pLocationGrp = LoginInfo.wCompLocationGrp,
                    pUpdBy = UpdateUserRid ?? LoginInfo.wUserRid,
                    bMainCompNo = LoginInfo.wCompMainNo
                };
                OnlyMsgRp _u = await __repositoryDb.GenOperateDailySMS(_rt);
                if (_u.msg == "OK") {
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void SendSMS() {
            //__PageActionType = "EXPORT";
            if (AllOperateSMSLst != null && !AllOperateSMSLst.Where(q => q.wNeedNotSend == 'N' && q.wSend == "N").Any()) {
                ShowMessage(DialogType.Information, Lang.global_msgErrRecordNotFound);
            } else {
                Check_ActionCodeProcess("SMS", new ModelBase() { });
            }
        }

        private async void OnSendSMS() {
            IsBusy = true;
            try {
                List<RollsMary.Share.Models.SMS.eSMSExten> _smsLst = new List<Share.Models.SMS.eSMSExten>();
                List<RollsMary.Share.Models.SMS.eSMSMessage> _smsMsgLst = new List<Share.Models.SMS.eSMSMessage>();
                if (AllOperateSMSLst != null) {
                    foreach (GetOperateSMSResult _data in AllOperateSMSLst) {
                        if (_data.wIsSelect == 1 && _data.wNeedNotSend == 'N') {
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
                                wType = "SMS_OPERATE_RM_DAILY",
                                wUpdBy = UpdateUserRid ?? LoginInfo.wUserRid,
                                wUpdDt = DateTime.UtcNow.AddHours(8),
                                wSendType = "AGENT"
                            };
                            Share.Models.SMS.eSMSMessage _msg = new Share.Models.SMS.eSMSMessage {
                                wLang = "HKG",
                                wRefRowID = _smsLst.Count,
                                wMessage = _data.wMessage
                            };
                            _smsMsgLst.Add(_msg);
                            _smsLst.Add(_sms);
                        }
                    }
                    Share.Models.SMS.SetProcessSMSModel _rt = new Share.Models.SMS.SetProcessSMSModel() {
                        pDataSMS = _smsLst,
                        pDataSMSMsg = _smsMsgLst,
                        pMainCompNo = LoginInfo.wCompNo,
                    };

                    RollsMary.Share.Models.SMS.SetProcessSMSModel sms = new RollsMary.Share.Models.SMS.SetProcessSMSModel();
                    OnlyMsgRp _u = await __repositoryDb.SetProcessSMS(_rt);
                    if (_u.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.txtSendSMSSuccess);
                        foreach (var item in AllOperateSMSLst.Where(q => q.wNeedNotSend == 'N' && q.wIsSelect == 1)) {
                            item.wSendDateTime = DateTime.UtcNow.AddHours(8);
                            item.wSend = "Y";
                        }
                        SaveData();
                    } else {
                        ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _u);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion
    }
}
