using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Rolling.ViewModel {
    public class PitRequestLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PitRequestLstViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PITREQUESTLST;
            //@@ModuleTitle = Lang.txtRollTranMgmLst;

            this.TitleName = Lang.typePITREQUESTLST_Core;
            base.Set_ViewModel();
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowCurrCode = false,
                        pCompIsShowLocation = false,
                        pCompIsShowAllCompany = true,
                        pCompIsShowBPlayCompany = false
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.AgentCode,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.txtTicketNumber
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDatePeriod_txtDatePeriod = Lang.wDate
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ListBox,
                        pUcList_ItemList = Share.Global.OptionLst.Pit.RequestStatusLst.Options,
                        pUcList_ItemListName = Lang.global_txtStatus,
                        pUcList_SelectionMode = SelectionMode.Multiple,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text2,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.global_txtRefNo
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ListBox,
                        pUcList_ItemList = Share.Global.OptionLst.Pit.RequestSourceTypeLst.Options,
                        pUcList_ItemListName = Lang.wChannel,
                        pUcList_SelectionMode = SelectionMode.Single,
                    });

                    _spvm.UcList1VM.ItemList.Where(q => q.Key == "W" || q.Key == "I").ToList().ForEach(c => c.IsSelected = true);
                }

                _spvm.UcDateTimePeriodVM.IsShowDateShift = _spvm.UcDateTimePeriodVM.IsShowTime = false;
                _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
                _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                _spvm.UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
                _spvm.UcCompanyVM.wIsEnabled = false;
                return _spvm;
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

        private RelayCommand<object> __ShowSubRequestDtlCommand_Normal;
        public RelayCommand<object> ShowSubRequestDtlCommand_Normal {
            get {
                if (__ShowSubRequestDtlCommand_Normal == null) {
                    __ShowSubRequestDtlCommand_Normal = new RelayCommand<object>((param) => OnShowSubRequestDtl_Normal(param));
                }
                return __ShowSubRequestDtlCommand_Normal;
            }
        }

        private RelayCommand<object> __ShowSubRequestDtlCommand_WorkStart;
        public RelayCommand<object> ShowSubRequestDtlCommand_WorkStart {
            get {
                if (__ShowSubRequestDtlCommand_WorkStart == null) {
                    __ShowSubRequestDtlCommand_WorkStart = new RelayCommand<object>((param) => OnShowSubRequestDtl_WorkStart(param));
                }
                return __ShowSubRequestDtlCommand_WorkStart;
            }
        }

        private RelayCommand<object> __ShowTabRequestDtlCommand_Normal;
        public RelayCommand<object> ShowTabRequestDtlCommand_Normal {
            get {
                if (__ShowTabRequestDtlCommand_Normal == null) {
                    __ShowTabRequestDtlCommand_Normal = new RelayCommand<object>((param) => OnShowTabRequestDtl_Normal(param));
                }
                return __ShowTabRequestDtlCommand_Normal;
            }
        }

        private RelayCommand<object> __ShowTabRequestDtlCommand_WorkStart;
        public RelayCommand<object> ShowTabRequestDtlCommand_WorkStart {
            get {
                if (__ShowTabRequestDtlCommand_WorkStart == null) {
                    __ShowTabRequestDtlCommand_WorkStart = new RelayCommand<object>((param) => OnShowTabRequestDtl_WorkStart(param));
                }
                return __ShowTabRequestDtlCommand_WorkStart;
            }
        }

        private RelayCommand<string> __Base_PopPageCommand;
        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary_Normal(param));
                }
                return __Base_PopPageCommand;
            }
        }

        private RelayCommand<object> __Base_PopPageCommand_WorkStart;
        public RelayCommand<object> Base_PopPageCommand_WorkStart {
            get {
                if (__Base_PopPageCommand_WorkStart == null) {
                    __Base_PopPageCommand_WorkStart = new RelayCommand<object>((param) => CreatePopup_AgentSummary_WorkStart(param));
                }
                return __Base_PopPageCommand_WorkStart;
            }
        }


        private RelayCommand<object> __ProgressCommand;
        public RelayCommand<object> ProgressCommand {
            get {
                if (__ProgressCommand == null) {
                    __ProgressCommand = new RelayCommand<object>((param) => OnProgress(param));
                }
                return __ProgressCommand;
            }
        }

        private RelayCommand<object> __RemarkCommand;
        public RelayCommand<object> RemarkCommand {
            get {
                if (__RemarkCommand == null) {
                    __RemarkCommand = new RelayCommand<object>((param) => OnRemark(param));
                }
                return __RemarkCommand;
            }
        }

        private RelayCommand<object> __ShowTransferAllTranCommand;
        public RelayCommand<object> ShowTransferAllTranCommand {
            get {
                if (__ShowTransferAllTranCommand == null) {
                    __ShowTransferAllTranCommand = new RelayCommand<object>((param) => ShowTransferAllTran(param));
                }
                return __ShowTransferAllTranCommand;
            }
        }

        private RelayCommand<object> __RejectCommand;
        public RelayCommand<object> RejectCommand {
            get {
                if (__RejectCommand == null) {
                    __RejectCommand = new RelayCommand<object>((param) => OnReject(param));
                }
                return __RejectCommand;
            }
        }

        private RelayCommand<object> __FinishCommand;
        public RelayCommand<object> FinishCommand {
            get {
                if (__FinishCommand == null) {
                    __FinishCommand = new RelayCommand<object>((param) => OnFinish(param));
                }
                return __FinishCommand;
            }
        }

        private RelayCommand<object> __ARollingCommand;
        public RelayCommand<object> ARollingCommand {
            get {
                if (__ARollingCommand == null) {
                    __ARollingCommand = new RelayCommand<object>((param) => OnARolling(param));
                }
                return __ARollingCommand;
            }
        }

        private RelayCommand<object> __BRollingCommand;
        public RelayCommand<object> BRollingCommand {
            get {
                if (__BRollingCommand == null) {
                    __BRollingCommand = new RelayCommand<object>((param) => OnBRolling(param));
                }
                return __BRollingCommand;
            }
        }

        private RelayCommand<object> __ConfirmIVRCommand;
        public RelayCommand<object> ConfirmIVRCommand {
            get {
                if (__ConfirmIVRCommand == null) {
                    __ConfirmIVRCommand = new RelayCommand<object>((param) => OnConfirmIVR(param));
                }
                return __ConfirmIVRCommand;
            }
        }

        private RelayCommand<object> __RedoIVRCommand;
        public RelayCommand<object> RedoIVRCommand {
            get {
                if (__RedoIVRCommand == null) {
                    __RedoIVRCommand = new RelayCommand<object>((param) => OnRedoIVR(param));
                }
                return __RedoIVRCommand;
            }
        }

        private RelayCommand<object> __EditHistoryCommand;
        public RelayCommand<object> EditHistoryCommand {
            get {
                if (__EditHistoryCommand == null) {
                    __EditHistoryCommand = new RelayCommand<object>((param) => EditHistory(param));
                }
                return __EditHistoryCommand;
            }
        }

        private RelayCommand<object> __ActionCommand;
        public RelayCommand<object> ActionCommand {
            get {
                if (__ActionCommand == null) {
                    __ActionCommand = new RelayCommand<object>((param) => OnAction(param));
                }
                return __ActionCommand;
            }
        }

        private RelayCommand<object> _OnDisableDiffAgentCommand;
        public RelayCommand<object> OnDisableDiffAgentCommand {
            get {
                if (_OnDisableDiffAgentCommand == null) {
                    _OnDisableDiffAgentCommand = new RelayCommand<object>((param) => OnDisableDiffAgent(param));
                }
                return _OnDisableDiffAgentCommand;
            }
        }

        private RelayCommand<object> _OnEnableAllAgentCommand;
        public RelayCommand<object> OnEnableAllAgentCommand {
            get {
                if (_OnEnableAllAgentCommand == null) {
                    _OnEnableAllAgentCommand = new RelayCommand<object>((param) => OnEnableAllAgent(param));
                }
                return _OnEnableAllAgentCommand;
            }
        }

        private List<GetPitRequestListResult> _GetPitRequestLst;
        public List<GetPitRequestListResult> GetPitRequestLst {
            get { return _GetPitRequestLst; }
            set {
                _GetPitRequestLst = value;
                OnPropertyChanged("GetPitRequestLst");
            }
        }

        private List<GetPitRequestListResult> _GetPitRequestLst_Normal;
        public List<GetPitRequestListResult> GetPitRequestLst_Normal {
            get { return _GetPitRequestLst_Normal; }
            set {
                _GetPitRequestLst_Normal = value;
                OnPropertyChanged("GetPitRequestLst_Normal");

            }
        }

        private List<GetPitRequestListResult> _GetPitRequestLst_WorkStart;
        public List<GetPitRequestListResult> GetPitRequestLst_WorkStart {
            get { return _GetPitRequestLst_WorkStart; }
            set {
                _GetPitRequestLst_WorkStart = value;
                OnPropertyChanged("GetPitRequestLst_WorkStart");

            }
        }

        private List<PitListItem> __PitItemLst;
        public List<PitListItem> PitItemLst {
            get { return __PitItemLst; }
            set {
                Set(() => PitItemLst, ref __PitItemLst, value);
            }
        }

        private List<PitListItem> __PitItemLst_Normal;
        public List<PitListItem> PitItemLst_Normal {
            get { return __PitItemLst_Normal; }
            set {
                Set(() => PitItemLst_Normal, ref __PitItemLst_Normal, value);

            }
        }

        private List<PitListItem> __PitItemLst_WorkStart;
        public List<PitListItem> PitItemLst_WorkStart {
            get { return __PitItemLst_WorkStart; }
            set {
                Set(() => PitItemLst_WorkStart, ref __PitItemLst_WorkStart, value);
            }
        }

        private int __NormalPitRequestCount = 0;
        public int NormalPitRequestCount {
            get { return __NormalPitRequestCount; }
            set {
                Set(() => NormalPitRequestCount, ref __NormalPitRequestCount, value);
            }
        }

        private int __WorkStartPitRequestCount = 0;
        public int WorkStartPitRequestCount {
            get { return __WorkStartPitRequestCount; }
            set {
                Set(() => WorkStartPitRequestCount, ref __WorkStartPitRequestCount, value);
            }
        }

        private long? __RedoIVRRequestedRID = 0;
        public long? RedoIVRRequestedRID {
            get { return __RedoIVRRequestedRID; }
            set {
                Set(() => RedoIVRRequestedRID, ref __RedoIVRRequestedRID, value);
            }
        }

        //private long? __AccessToAgentSummaryRID = 0;
        //public long? AccessToAgentSummaryRID {
        //    get { return __AccessToAgentSummaryRID; }
        //    set {
        //        Set(() => AccessToAgentSummaryRID, ref __AccessToAgentSummaryRID, value);
        //    }
        //}

        private string __AccessToAgentSummaryUUID;
        public string AccessToAgentSummaryUUID {
            get { return __AccessToAgentSummaryUUID; }
            set {
                Set(() => AccessToAgentSummaryUUID, ref __AccessToAgentSummaryUUID, value);
            }
        }

        private char? __IsIVR = 'N';
        public char? IsIVR {
            get { return __IsIVR; }
            set {
                Set(() => IsIVR, ref __IsIVR, value);
            }
        }

        private int __tabControlSelectedIndex = 0;
        public int TabControlSelectedIndex {
            get { return __tabControlSelectedIndex; }
            set {
                Set(() => TabControlSelectedIndex, ref __tabControlSelectedIndex, value);
            }
        }

        private char __isBPlayCompany = 'Y';
        public char IsBPlayCompany {
            get { return __isBPlayCompany; }
            set {
                Set(() => IsBPlayCompany, ref __isBPlayCompany, value);
            }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);
            TabControlSelectedIndex = 0;
            if (ParamIn != null) {
                if (ParamIn.bFunctionCd == "PITQRCODE") {
                    switch (ParamIn.bType) {
                        case "START":
                            TabControlSelectedIndex = 0;
                            break;
                        case "NORMAL":
                            TabControlSelectedIndex = 1;
                            break;
                        default:
                            TabControlSelectedIndex = -1;
                            break;
                    }
                }
            }

            base.Preload();
        }

        #region ICommand
        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public void LoadData() {
            LoadRequest();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }
        public override void Run_AddCommand() {
            base.Run_AddCommand();
        }

        private ICommand _refGrid;
        public ICommand refGrid {
            get {
                if (_refGrid == null) {
                    _refGrid = new RelayCommand<GetRollTranForUpdateByCageResult>((param) => RefData(param));
                }
                return _refGrid;
            }
        }
        #endregion

        #region Function
        private async void LoadRequest() {
            IsBusy = true;
            try {
                string _pStatus = string.Join(",", _spvm.UcList1VM.ItemList.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray());
                AccessToAgentSummaryUUID = "";

                if (!new List<int>(Share.Global.Func.Get_ValueSource("BPLAYCOMPANY", false).Select(s => int.Parse(s.Key))).Contains(LoginInfo.wCompNo)) {
                    IsBPlayCompany = 'N';
                }

                GetPitRequestListRt _rt = new GetPitRequestListRt() {
                    pCompNo = LoginInfo.wCompNo,
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pTicketNumber = _spvm.wText1,
                    pStartDT = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pEndDT = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pRecStatus = _pStatus,
                    pReferNo = _spvm.wText2,
                    pSourceType = _spvm.UcList2VM.SelectedValue
                };

                GetPitRequestListCountRt _rtCount = new GetPitRequestListCountRt() {
                    pCompNo = LoginInfo.wCompNo,
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pTicketNumber = _spvm.wText1,
                    pStartDT = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pEndDT = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pRecStatus = _pStatus,
                    pReferNo = _spvm.wText2
                };
                LoadRequestCount(_rtCount);

                GetPitRequestListRp _rp = await _repository.GetPitRequestList(_rt);


                if (_rp.msg == "OK") {
                    if (_rp.wLst == null || _rp.wRecordCount == 0) {
                        GetPitRequestLst = new List<GetPitRequestListResult>();
                        GetPitRequestLst_Normal = new List<GetPitRequestListResult>();
                        GetPitRequestLst_WorkStart = new List<GetPitRequestListResult>();
                        this.PitItemLst_Normal = new List<PitListItem>();
                        this.PitItemLst_WorkStart = new List<PitListItem>();
                    } else {
                        GetPitRequestLst = _rp.wLst.ToList();
                        this.PitItemLst_Normal = new List<PitListItem>();
                        this.PitItemLst_WorkStart = new List<PitListItem>();

                        GetPitRequestLst_Normal = GetPitRequestLst.Where(q => q.TranType == "PAYCOMM" || q.TranType == "DEPOSIT" || q.TranType == "WITHDRAWAL" || q.TranType == "TRANSFER" || q.TranType == "RETURN").ToList();
                        GetPitRequestLst_WorkStart = GetPitRequestLst.Where(q => q.TranType == "CHECKIN" || q.TranType == "ADDCAPITAL").ToList();

                        if (GetPitRequestLst_Normal.Count() > 0) {
                            var _ticketQuery_Normal = from item in GetPitRequestLst_Normal
                                                      group item by new {
                                                          item.TicketNumber,
                                                          item.AgentCodeIn,
                                                          item.AgentCode,
                                                          item.AgentCodeInDisplay,
                                                          item.AgentCName,
                                                          item.ReferTable,
                                                          item.ReferRID,
                                                          item.CustType,
                                                          item.CustReferRID,
                                                          item.CustName,
                                                          item.CustTel,
                                                          item.TicketRecStatus,
                                                          item.FollowByStaffName,
                                                          item.IsIVR,
                                                          item.IsPriority,
                                                          item.AUCOMM,
                                                          item.AUIOU,
                                                          item.AUSTORE,
                                                          //item.RowID,
                                                          //item.RecStatus,
                                                          item.UpdBy,
                                                          item.UUID,
                                                          //item.ToAgentCodeIn,
                                                          //item.ToAgentCodeInDisplay
                                                          item.SourceType
                                                      } into x
                                                      select new PitTicketItemModel_Normal {
                                                          TicketNumber = x.Key.TicketNumber,
                                                          AgentCodeIn = x.Key.AgentCodeIn,
                                                          AgentCode = x.Key.AgentCode,
                                                          AgentCodeInDisplay = x.Key.AgentCodeInDisplay,
                                                          AgentCName = x.Key.AgentCName,
                                                          ReferTable = x.Key.ReferTable,
                                                          ReferRID = x.Key.ReferRID ?? 0,
                                                          CustType = x.Key.CustType,
                                                          CustReferRID = x.Key.CustReferRID ?? 0,
                                                          CustName = x.Key.CustName,
                                                          CustTel = x.Key.CustTel,
                                                          TicketRecStatus = x.Key.TicketRecStatus ?? 'W',
                                                          FollowByStaffName = x.Key.FollowByStaffName,
                                                          IsIVR = x.Key.IsIVR ?? 'N',
                                                          IsPriority = x.Key.IsPriority ?? 'N',
                                                          AUCOMM = x.Key.AUCOMM ?? 'N',
                                                          AUIOU = x.Key.AUIOU ?? 'N',
                                                          AUSTORE = x.Key.AUSTORE ?? 'N',
                                                          //RowID = x.Key.RowID,
                                                          //RecStatus = x.Key.RecStatus,
                                                          UpdBy = x.Key.UpdBy ?? 0,
                                                          UUID = x.Key.UUID,
                                                          //ToAgentCodeIn = x.Key.ToAgentCodeIn,
                                                          //ToAgentCodeInDisplay = x.Key.ToAgentCodeInDisplay
                                                          SourceType = x.Key.SourceType
                                                      };
                            List<PitListItem> _lst_Normal = new List<PitListItem>();
                            List<PitTicketItemModel_Normal> _ticketLst_Normal = new List<PitTicketItemModel_Normal>();

                            //foreach (PitTicketItemModel_Normal item in _ticketQuery_Normal) {
                            //    var _ticketItem_Normal = GetPitRequestLst_Normal.Where(x => x.TicketNumber == item.TicketNumber).ToList();
                            //    item.GetPitRequestLst_Normal = new List<GetPitRequestListResult>();
                            //    item.GetPitRequestLst_Normal = _ticketItem_Normal.ToList();
                            //    //2019-3-27 預設所有ROW 都是打開的
                            //    item.IsShowRequestDtl = true;
                            //    _ticketLst_Normal.Add(item);
                            //}
                            var _processNormalItem = _ticketQuery_Normal.Where(q => q.TicketRecStatus == 'I' && q.UpdBy == base.UpdateUserRid);
                            if (_processNormalItem.Count() > 0) {
                                foreach (PitTicketItemModel_Normal item in _processNormalItem) {
                                    var _ticketItem_Normal = GetPitRequestLst_Normal.Where(x => x.UUID == item.UUID).ToList();
                                    item.GetPitRequestLst_Normal = new List<GetPitRequestListResult>();
                                    item.GetPitRequestLst_Normal = _ticketItem_Normal.ToList();
                                    item.IsShowRequestDtl = true;
                                    _ticketLst_Normal.Add(item);
                                }
                            } else {
                                foreach (PitTicketItemModel_Normal item in _ticketQuery_Normal) {
                                    var _ticketItem_Normal = GetPitRequestLst_Normal.Where(x => x.UUID == item.UUID).ToList();
                                    item.GetPitRequestLst_Normal = new List<GetPitRequestListResult>();
                                    item.GetPitRequestLst_Normal = _ticketItem_Normal.ToList();
                                    //2019-3-27 預設所有ROW 都是打開的
                                    item.IsShowRequestDtl = true;
                                    _ticketLst_Normal.Add(item);
                                }
                            }
                            NormalPitRequestCount = _ticketLst_Normal.Count();

                            _lst_Normal.Add(new PitListItem {
                                GetPitTicketLst_Normal = _ticketLst_Normal
                            });

                            this.PitItemLst_Normal = _lst_Normal;
                            // this.NormalPitRequestCount = _ticketLst_Normal.Count();

                        } else {
                            GetPitRequestLst_Normal = new List<GetPitRequestListResult>();
                        }

                        if (GetPitRequestLst_WorkStart.Count() > 0) {
                            if (IsBPlayCompany == 'N') {
                                GetPitRequestLst_WorkStart.ForEach(q => q.IsBPlayCompany = IsBPlayCompany);
                                GetPitRequestLst_WorkStart = GetPitRequestLst_WorkStart.Where(q => q.ShowType == "A").ToList();
                            }
                            var _ticketQuery_WorkStart = from item in GetPitRequestLst_WorkStart
                                                         group item by new {
                                                             item.TicketNumber,
                                                             item.AgentCodeIn,
                                                             item.AgentCode,
                                                             item.AgentCodeInDisplay,
                                                             item.AgentCName,
                                                             item.ReferTable,
                                                             item.ReferRID,
                                                             item.CustType,
                                                             item.CustReferRID,
                                                             item.CustName,
                                                             item.CustTel,
                                                             item.TicketRecStatus,
                                                             item.FollowByStaffName,
                                                             item.IsIVR,
                                                             item.IsSecretPlay,
                                                             item.IsCashSecretPlay,
                                                             item.IsCreditSecretPlay,
                                                             item.IsPriority,
                                                             item.AUCOMM,
                                                             item.AUIOU,
                                                             item.AUSTORE,
                                                             //item.StatusStr,
                                                             //item.CanConfirmIVR,
                                                             //item.ATARefNoWithCardCode,
                                                             //item.RollingCard,
                                                             //item.OperateRemark,
                                                             item.UpdBy,
                                                             item.UUID,
                                                             //item.RecStatus,
                                                             //item.RowID,
                                                             //item.IsAccessAgentSummary,
                                                             //item.IsExistedRefNo,
                                                             //item.FollowUpTogether,
                                                             //item.IsEnableFollowUpTogether,
                                                         } into x
                                                         select new PitTicketItemModel_WorkStart {
                                                             TicketNumber = x.Key.TicketNumber,
                                                             AgentCodeIn = x.Key.AgentCodeIn,
                                                             AgentCode = x.Key.AgentCode,
                                                             AgentCodeInDisplay = x.Key.AgentCodeInDisplay,
                                                             AgentCName = x.Key.AgentCName,
                                                             ReferTable = x.Key.ReferTable,
                                                             ReferRID = x.Key.ReferRID ?? 0,
                                                             CustType = x.Key.CustType,
                                                             CustReferRID = x.Key.CustReferRID ?? 0,
                                                             CustName = x.Key.CustName,
                                                             CustTel = x.Key.CustTel,
                                                             TicketRecStatus = x.Key.TicketRecStatus ?? 'W',
                                                             FollowByStaffName = x.Key.FollowByStaffName,
                                                             IsIVR = x.Key.IsIVR ?? 'N',
                                                             IsSecretPlay = x.Key.IsSecretPlay ?? 'N',
                                                             IsCashSecretPlay = x.Key.IsCashSecretPlay ?? 'N',
                                                             IsCreditSecretPlay = x.Key.IsCreditSecretPlay ?? 'N',
                                                             IsPriority = x.Key.IsPriority ?? 'N',
                                                             AUCOMM = x.Key.AUCOMM ?? 'N',
                                                             AUIOU = x.Key.AUIOU ?? 'N',
                                                             AUSTORE = x.Key.AUSTORE ?? 'N',
                                                             //StatusStr = x.Key.StatusStr,
                                                             //CanConfirmIVR = x.Key.CanConfirmIVR,
                                                             //ATARefNoWithCardCode = x.Key.ATARefNoWithCardCode,
                                                             //RollingCard = x.Key.RollingCard,
                                                             //OperateRemark = x.Key.OperateRemark,
                                                             UpdBy = x.Key.UpdBy ?? 0,
                                                             UUID = x.Key.UUID,
                                                             //RecStatus = x.Key.RecStatus,
                                                             //RowID = x.Key.RowID,
                                                             //IsAccessAgentSummary = x.Key.IsAccessAgentSummary,
                                                             //IsExistedRefNo = x.Key.IsExistedRefNo,
                                                             //FollowUpTogether = x.Key.FollowUpTogether,
                                                             //IsEnableFollowUpTogether = x.Key.IsEnableFollowUpTogether,
                                                         };
                            List<PitListItem> _lst_WorkStart = new List<PitListItem>();

                            List<PitTicketItemModel_WorkStart> _ticketLst_WorkStart = new List<PitTicketItemModel_WorkStart>();


                            var _processWorkStartItem = _ticketQuery_WorkStart.Where(q => q.TicketRecStatus == 'I' && q.UpdBy == base.UpdateUserRid);
                            if (_processWorkStartItem.Count() > 0) {
                                foreach (PitTicketItemModel_WorkStart item in _processWorkStartItem) {
                                    var _ticketItem_WorkStart = GetPitRequestLst_WorkStart.Where(x => x.UUID == item.UUID).ToList();
                                    item.GetPitRequestLst_WorkStart = new List<GetPitRequestListResult>();
                                    item.GetPitRequestLst_WorkStart = _ticketItem_WorkStart.ToList();
                                    //2019-3-27 預設所有ROW 都是打開的
                                    item.IsShowRequestDtl = true;
                                    _ticketLst_WorkStart.Add(item);
                                }
                            } else {
                                foreach (PitTicketItemModel_WorkStart item in _ticketQuery_WorkStart) {
                                    var _ticketItem_WorkStart = GetPitRequestLst_WorkStart.Where(x => x.UUID == item.UUID).ToList();
                                    item.GetPitRequestLst_WorkStart = new List<GetPitRequestListResult>();
                                    item.GetPitRequestLst_WorkStart = _ticketItem_WorkStart.ToList();
                                    //2019-3-27 預設所有ROW 都是打開的
                                    item.IsShowRequestDtl = true;
                                    _ticketLst_WorkStart.Add(item);
                                }
                            }
                            WorkStartPitRequestCount = _ticketLst_WorkStart.Count();


                            _lst_WorkStart.Add(new PitListItem {
                                GetPitTicketLst_WorkStart = _ticketLst_WorkStart
                            });

                            this.PitItemLst_WorkStart = _lst_WorkStart;
                            //   this.WorkStartPitRequestCount = _ticketLst_WorkStart.Count();
                        } else {
                            GetPitRequestLst_WorkStart = new List<GetPitRequestListResult>();
                        }

                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRequestCount(GetPitRequestListCountRt pRt) {
            IsBusy = true;
            try {
                GetPitRequestListCountRp _rp = _repository.GetPitRequestListCount(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst == null || _rp.wRecordCount == 0) {
                        WorkStartPitRequestCount = 0;
                        NormalPitRequestCount = 0;
                    } else {
                        WorkStartPitRequestCount = _rp.wLst.FirstOrDefault().WorkStartPitRequestCount ?? 0;
                        NormalPitRequestCount = _rp.wLst.FirstOrDefault().NormalPitRequestCount ?? 0;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private string ShowNumberInString(decimal num) {
            return (num % 10000 == 0) ? Convert.ToInt32(Func.GetValueByBase((decimal)num)).ToString().PadLeft(8) + Lang.global_txtTenk :
                    (Func.GetValueByBase((decimal)num) != 0) ? string.Format("{0:F4}", (Convert.ToDouble(num) / 10000.0)).ToString().TrimEnd('0').PadLeft(8) + Lang.global_txtTenk : string.Empty;

        }


        private void RefData(GetRollTranForUpdateByCageResult pRecord) {
            CreatePopup(typeof(RollingEditRefNoView), "RollingEditRefNoView", new RollingTranModel() {
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wAgentCardCodeDisplay,
                wAgentCode = pRecord.wAgentCode,
                wCardCode = pRecord.wCardCode,
                wOperateRefNo = pRecord.wRefNoOperate,
                wForeignRefNo = pRecord.wRefNoForeign,
                wBPlayRefNo = pRecord.wRefNoBPlay,
                wCanEditTableCheckOut = true,
                wRollingKey = pRecord.wRollingKey ?? 0,
                wTableCheckOutAmt = pRecord.wTableCheckOutAmt ?? 0,
                wTips = pRecord.wTips ?? 0,
                wWinLoss = pRecord.wWinLoss ?? 0,


            }, true);
        }

        public override void Run_SaveCommand() {

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {


            //  if (_pitReqData.RecStatus == 'W' || _pitReqData.UpdBy == 0 || _pitReqData.UpdBy == base.UpdateUserRid) {

            if (!string.IsNullOrEmpty(pParam.bType)) {
                GetPitRequestListResult _pitReqData = new GetPitRequestListResult();
                _pitReqData = (GetPitRequestListResult)pParam.bData;

                if (_pitReqData.RecStatus == 'W' || _pitReqData.UpdBy == base.UpdateUserRid) {
                    SetPitRequestCageActionRt _rt = new SetPitRequestCageActionRt();

                    _rt.pCompNo = LoginInfo.wCompNo;
                    _rt.pRequestRID = _pitReqData.RowID ?? 0;
                    _rt.pResponseRemark = _pitReqData.ResponseRemark;
                    _rt.pAction = "I";
                    _rt.pSettleUUID = "";
                    _rt.IsRemark = 'Y';
                    if (_pitReqData.RecStatus == 'W' || _pitReqData.UpdBy == 0) {
                        _rt.pUpdBy = base.UpdateUserRid ?? 0;
                    } else {
                        _rt.pUpdBy = _pitReqData.UpdBy ?? 0;
                    }

                    if (pParam.bType == "ONPROGRESS") {
                        if (!string.IsNullOrEmpty(_pitReqData.ATARefNo)) {
                            Call_RollingCentre(_pitReqData.RowID ?? 0, ActionType.EDIT, _pitReqData.ATARefNo, _pitReqData.TranType);
                        } else if (!string.IsNullOrEmpty(_pitReqData.BTARefNo)) {
                            GetBPlayTranDtlRt _rtBPlay = new GetBPlayTranDtlRt() {
                                pRowID = null,
                                pAgentCodeIn = null,
                                pBPlayTranRefNo = _pitReqData.BTARefNo,
                                pStartDate = null,
                                pEndDate = null,
                                pSettleDate = null,
                                pStatusBPlay = null,
                                pGameSite = 0,
                                pRollTranYearMth = "",
                                pLineGrp = "",
                                pCageCodeIn = ""
                            };
                            GetBPlayTranDtlRp _rpBPlay = _repository.GetBPlayTranDtl(_rtBPlay);
                            if (_rpBPlay.msg == "OK") {
                                if (_rpBPlay.wRecordCount > 0) {
                                    GetBPlayTranDtlResult _pRecord = _rpBPlay.wLst.FirstOrDefault();
                                    CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = _pRecord.wRefNo, pCapitalType = _pRecord.wCapitalType, pCapLimit = _pRecord.wCapLimit ?? 'N', pBPlayRollSource = _pRecord.wRollSource, bActionType = ActionType.EDIT, pRateType = _pRecord.wRateType }, new BPlayModel() { bRowID = _pRecord.RowID, bRefNo = _pRecord.wRefNo, pBPlayTranRID = _pRecord.wBPlayTranRID }, ActionType.EDIT);
                                } else {
                                    CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT }, new BPlayModel { bAgentCodeIn = _pitReqData.AgentCodeIn, wCapital = _pitReqData.Amt ?? 0, wCurrCode = _pitReqData.CurrCode }, ActionType.INSERT);
                                }
                            }
                        } else if (string.IsNullOrEmpty(_pitReqData.ATARefNo) && string.IsNullOrEmpty(_pitReqData.BTARefNo)) {
                            switch (_pitReqData.ShowType) {
                                case "A":
                                    // Call 一條龍
                                    Call_RollingCentre(_pitReqData.RowID ?? 0, ActionType.INSERT, _pitReqData.ATARefNo, _pitReqData.TranType);
                                    break;
                                case "B":
                                    //Call B數管理

                                    CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() {
                                        bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT
                                    }, new BPlayModel {
                                        bAgentCodeIn = _pitReqData.AgentCodeIn,
                                        wCapital = _pitReqData.Amt ?? 0,
                                        wCurrCode = _pitReqData.CurrCode,
                                        wPitRequestRID = _pitReqData.RowID ?? 0
                                    },
                                        ActionType.INSERT);

                                    break;
                            }
                        }

                    } else if (pParam.bType == "ONAROLLING") {
                        Save_Data(_rt);
                        if (!string.IsNullOrEmpty(_pitReqData.ATARefNo)) {
                            Call_RollingCentre(_pitReqData.RowID ?? 0, ActionType.EDIT, _pitReqData.ATARefNo, _pitReqData.TranType);
                        } else {
                            Call_RollingCentre(_pitReqData.RowID ?? 0, ActionType.INSERT, _pitReqData.ATARefNo, _pitReqData.TranType);
                        }

                    } else if (pParam.bType == "ONBROLLING") {
                        Save_Data(_rt);
                        // CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT }, new BPlayModel { bAgentCodeIn = _pitReqData.AgentCodeIn, wCapital = _pitReqData.Amt ?? 0, wCurrCode = _pitReqData.CurrCode }, ActionType.INSERT);
                        if (!string.IsNullOrEmpty(_pitReqData.BTARefNo) && _pitReqData.TranType == "ADDCAPITAL") {
                            GetBPlayTranDtlRt _rtBPlay = new GetBPlayTranDtlRt() {
                                pRowID = null,
                                pAgentCodeIn = null,
                                pBPlayTranRefNo = _pitReqData.BTARefNo,
                                pStartDate = null,
                                pEndDate = null,
                                pSettleDate = null,
                                pStatusBPlay = null,
                                pGameSite = 0,
                                pRollTranYearMth = "",
                                pLineGrp = "",
                                pCageCodeIn = ""
                            };
                            GetBPlayTranDtlRp _rpBPlay = _repository.GetBPlayTranDtl(_rtBPlay);
                            if (_rpBPlay.msg == "OK") {
                                if (_rpBPlay.wRecordCount > 0) {
                                    GetBPlayTranDtlResult _pRecord = _rpBPlay.wLst.FirstOrDefault();
                                    CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = _pRecord.wRefNo, pCapitalType = _pRecord.wCapitalType, pCapLimit = _pRecord.wCapLimit ?? 'N', pBPlayRollSource = _pRecord.wRollSource, bActionType = ActionType.EDIT, pRateType = _pRecord.wRateType }, new BPlayModel() { bRowID = _pRecord.RowID, bRefNo = _pRecord.wRefNo, pBPlayTranRID = _pRecord.wBPlayTranRID }, ActionType.EDIT);
                                } else {
                                    CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT }, new BPlayModel { bAgentCodeIn = _pitReqData.AgentCodeIn, wCapital = _pitReqData.Amt ?? 0, wCurrCode = _pitReqData.CurrCode }, ActionType.INSERT);
                                }
                            }

                        } else {
                            CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() {
                                bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT
                            }, new BPlayModel {
                                bAgentCodeIn = _pitReqData.AgentCodeIn,
                                wCapital = _pitReqData.Amt ?? 0,
                                wCurrCode = _pitReqData.CurrCode,
                                wPitRequestRID = _pitReqData.RowID ?? 0
                            },
                                    ActionType.INSERT);
                        }
                    } else if (pParam.bType == "ONNORMALPROGRESS") {
                        HandleNormalProcess(_pitReqData);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.msgErrorNotInitialFollower);
                }
            } else {
                // Core View
                SetPitRequestCageActionRt _rt = (SetPitRequestCageActionRt)pParam.bData;
                if (_rt.pRecStatus == "W") {
                    _rt.pUpdBy = base.UpdateUserRid ?? 0;
                }
                if (_rt.pAction == "W" || _rt.pUpdBy == base.UpdateUserRid) {
                    if (_rt.pAction == "I" && (_rt.TranType == "ADDCAPITAL") || (_rt.TranType == "CHECKIN")) {
                        if (PitItemLst_WorkStart.FirstOrDefault().GetPitTicketLst_WorkStart.Where(q => q.UpdBy == base.UpdateUserRid && q.TicketRecStatus == 'I').Count() == 0) {
                            Save_Data(_rt);
                        } else {
                            ShowMessage(DialogType.WarningConfirm, Lang.txtMsgHavingItemInProgress);
                        }
                    } else if (_rt.pAction == "I" && _rt.TranType != "ADDCAPITAL" && _rt.TranType != "CHECKIN") {
                        if (PitItemLst_Normal.FirstOrDefault().GetPitTicketLst_Normal.Where(q => q.UpdBy == base.UpdateUserRid && q.TicketRecStatus == 'I').Count() == 0) {
                            Save_Data(_rt);
                        } else {
                            ShowMessage(DialogType.WarningConfirm, Lang.txtMsgHavingItemInProgress);
                        }
                    } else {
                        Save_Data(_rt);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.msgErrorNotInitialFollower);
                }
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "POPUPPITREQUESTREMARK" && pRtnType == PopupResultType.Success) {
                //LoadData();
                Run_SearchCommand();
            } else if (pFunctionCd != ViewModelCode.TRANSFERCENTRE.ToString() && pRtnType == PopupResultType.Success && pFunctionCd != "IVR" && pFunctionCd != "AGENT_SUMMARY" && pFunctionCd != "ROLLCENTERDTL" && pFunctionCd != "BPLAY_DTL") {
                //LoadData();
                var _tempUUID = AccessToAgentSummaryUUID;
                Run_SearchCommand();
                AccessToAgentSummaryUUID = _tempUUID;
            } else if (pFunctionCd == "IVR" && pRtnType == PopupResultType.Success) {
                //SetPitRequestCageIVRRt _rt = new SetPitRequestCageIVRRt();
                var _rt = pRtn.bData as GetPitRequestListResult;
                RedoIVRRequestedRID = _rt.RowID;
                IsIVR = _rt.IsIVR ?? 'N';

                SetPitRequestCageIVRRt _rtIVR = new SetPitRequestCageIVRRt();

                _rtIVR.pCompNo = LoginInfo.wCompNo;
                _rtIVR.pRequestRID = RedoIVRRequestedRID ?? 0;
                _rtIVR.pIVR = "N";
                _rtIVR.pSettleUUID = "";
                if (_rt.RecStatus == 'W') {
                    _rtIVR.pUpdBy = base.UpdateUserRid ?? 0;
                } else {
                    _rtIVR.pUpdBy = _rt.UpdBy ?? 0;
                }
                Save_IVR(_rtIVR);
                GetPitRequestLst_WorkStart.Where(w => w.RowID == RedoIVRRequestedRID).ToList().ForEach(i => i.CanConfirmIVR = false);
            } else if (pFunctionCd == "ROLLCENTERDTL") {
                //LoadData();
                Run_SearchCommand();
                CancelIVR();

            } else if (pFunctionCd == "BPLAY_DTL") {
                //LoadData();
                Run_SearchCommand();
                CancelIVR();

            } else if (pFunctionCd == "AGENT_SUMMARY" && pRtnType == PopupResultType.Success) {
                if (PitItemLst_WorkStart?.Count > 0) {
                    var _list_WorkStart = PitItemLst_WorkStart.FirstOrDefault().GetPitTicketLst_WorkStart.Where(q => q.UUID == AccessToAgentSummaryUUID);
                    if (_list_WorkStart.Count() > 0) {
                        foreach (var item in _list_WorkStart) {
                            item.GetPitRequestLst_WorkStart.Where(q => q.UUID == AccessToAgentSummaryUUID).ToList().ForEach(x => x.IsAccessAgentSummary = true);
                        }
                    }
                }

                if (PitItemLst_Normal?.Count > 0) {
                    var _list_Normal = PitItemLst_Normal.FirstOrDefault().GetPitTicketLst_Normal.Where(q => q.UUID == AccessToAgentSummaryUUID);
                    if (_list_Normal.Count() > 0) {
                        foreach (var item in _list_Normal) {
                            item.GetPitRequestLst_Normal.Where(q => q.UUID == AccessToAgentSummaryUUID).ToList().ForEach(x => x.IsAccessAgentSummary = true);
                        }
                    }
                }


            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void OnShowTabRequestDtl_Normal(object pData) {
            ((PitListItem)pData).IsShowTabRequestDtl = ((PitListItem)pData).IsShowTabRequestDtl != true ? true : false;

            (from p in ((PitListItem)pData).GetPitTicketLst_Normal select p).ToList()
                                                                           .ForEach(
                                                                                     x => {
                                                                                         x.IsShowRequestDtl = ((PitListItem)pData).IsShowTabRequestDtl;
                                                                                     });
        }

        private void OnShowTabRequestDtl_WorkStart(object pData) {
            ((PitListItem)pData).IsShowTabRequestDtl = ((PitListItem)pData).IsShowTabRequestDtl != true ? true : false;

            (from p in ((PitListItem)pData).GetPitTicketLst_WorkStart select p).ToList()
                                                                           .ForEach(
                                                                                     x => {
                                                                                         x.IsShowRequestDtl = ((PitListItem)pData).IsShowTabRequestDtl;
                                                                                     });
        }

        private void OnShowSubRequestDtl_Normal(object pData) {
            ((PitTicketItemModel_Normal)pData).IsShowRequestDtl = ((PitTicketItemModel_Normal)pData).IsShowRequestDtl != true ? true : false;
        }

        private void OnShowSubRequestDtl_WorkStart(object pData) {
            ((PitTicketItemModel_WorkStart)pData).IsShowRequestDtl = ((PitTicketItemModel_WorkStart)pData).IsShowRequestDtl != true ? true : false;
        }

        private void OnProgress(object pData) {
            if (pData != null) {

                SetPitRequestCageActionRt _rt = new SetPitRequestCageActionRt();
                GetPitRequestListResult _requestData = (GetPitRequestListResult)pData;

                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.pRequestRID = _requestData.RowID ?? 0;
                _rt.pResponseRemark = _requestData.ResponseRemark;
                _rt.pAction = "I";
                _rt.pSettleUUID = "";
                _rt.pRecStatus = _requestData.RecStatus.ToString();

                if (_rt.pRecStatus == "W") {
                    _rt.pUpdBy = LoginInfo.wUserRid ?? 0;
                } else {
                    _rt.pUpdBy = _requestData.UpdBy ?? 0;
                }

                Check_ActionCodeProcess("UPDATE", new ModelBase() {
                    bActionType = ActionType.UPDATE,
                    bData = _rt
                });
            }
        }

        private void OnRemark(object pData) {
            if (pData != null) {
                SetPitRequestCageActionRt _rt = new SetPitRequestCageActionRt();
                GetPitRequestListResult _requestData = (GetPitRequestListResult)pData;

                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.pRequestRID = _requestData.RowID ?? 0;
                _rt.pResponseRemark = _requestData.ResponseRemark;
                _rt.pAction = (_requestData.RecStatus ?? 'W').ToString();
                _rt.pSettleUUID = _requestData.SettleUUID;
                _rt.pTel = _requestData.CustTel;
                _rt.pRecStatus = _requestData.RecStatus.ToString();
                _rt.IsRemark = 'Y';
                if (_rt.pRecStatus == "W") {
                    _rt.pUpdBy = LoginInfo.wUserRid ?? 0;
                } else {
                    _rt.pUpdBy = _requestData.UpdBy ?? 0;
                }

                CreatePopup(typeof(View.Popup.PopupRequestRemarkView), ViewModelCode.POPUPPITREQUESTREMARK, new ModelBase() { bData = _rt, }, true, ActionType.SAVE);
            }
        }

        private void OnReject(object pData) {
            if (pData != null) {
                SetPitRequestCageActionRt _rt = new SetPitRequestCageActionRt();
                GetPitRequestListResult _requestData = (GetPitRequestListResult)pData;

                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.pRequestRID = _requestData.RowID ?? 0;
                _rt.pResponseRemark = _requestData.ResponseRemark;
                _rt.pAction = "R";
                _rt.pSettleUUID = "";
                _rt.pRecStatus = _requestData.RecStatus.ToString();
                if (_rt.pRecStatus == "W") {
                    _rt.pUpdBy = base.UpdateUserRid ?? 0;
                } else {
                    _rt.pUpdBy = _requestData.UpdBy ?? 0;
                }

                CreatePopup(typeof(View.Popup.PopupRequestRemarkView), ViewModelCode.POPUPPITREQUESTREMARK, new ModelBase() { bData = _rt }, true, ActionType.SAVE);
            }
        }

        private void OnAction(object pData) {
            if (pData != null) {
                //SetPitRequestCageActionRt _rt = new SetPitRequestCageActionRt();
                GetPitRequestListResult _pitReqData = new GetPitRequestListResult();
                _pitReqData = (GetPitRequestListResult)pData;
                bool _checkFollowUpTogether = CheckFollowUpTogether(_pitReqData.RowID ?? 0, _pitReqData.TranType);
                if (_checkFollowUpTogether) {

                    if (_pitReqData.RecStatus == 'W') {
                        SetPitRequestCageActionRt _rt = new SetPitRequestCageActionRt();
                        List<SetPitRequestCageActionResult> _followUpList = GenFollowUpTogetherList(_pitReqData.RowID ?? 0, _pitReqData.TranType, _pitReqData.UUID);

                        _rt.pCompNo = LoginInfo.wCompNo;
                        _rt.pRequestRID = _pitReqData.RowID ?? 0;
                        _rt.pResponseRemark = _pitReqData.ResponseRemark;
                        _rt.pAction = "I";
                        _rt.pSettleUUID = "";
                        _rt.pRecStatus = _pitReqData.RecStatus.ToString();
                        _rt.pUpdBy = LoginInfo.wUserRid ?? 0;
                        _rt.pFollowUpTogetherRidXML = _followUpList.ToArray();
                        _rt.TranType = _pitReqData.TranType;

                        Check_ActionCodeProcess("UPDATE", new ModelBase() {
                            bActionType = ActionType.UPDATE,
                            bData = _rt
                        });
                        LoadData();

                    } else if (_pitReqData.TranType == "ADDCAPITAL" || _pitReqData.TranType == "CHECKIN") {
                        if (_pitReqData.IsAccessAgentSummary || !string.IsNullOrEmpty(_pitReqData.ATARefNo) || !string.IsNullOrEmpty(_pitReqData.BTARefNo)) {
                            Check_ActionCodeProcess("UPDATE", new ModelBase() {
                                bActionType = ActionType.INSERT,
                                bData = pData,
                                bType = "ONPROGRESS"
                            });
                        } else {
                            ShowMessage(DialogType.WarningConfirm, Lang.txtMsgGoToAgentSummaryMainViewFirst);
                        }

                    } else {
                        if (_pitReqData.IsAccessAgentSummary || _pitReqData.UUID == AccessToAgentSummaryUUID) {
                            Check_ActionCodeProcess("UPDATE", new ModelBase() {
                                bActionType = ActionType.UPDATE,
                                bData = pData,
                                bType = "ONNORMALPROGRESS"
                            });
                        } else {
                            ShowMessage(DialogType.WarningConfirm, Lang.txtMsgGoToAgentSummaryMainViewFirst);
                        }
                    }
                } else {
                    ShowMessage(DialogType.WarningConfirm, Lang.msgPlsChooseFollowUpTogetherAgent);
                }

            }
        }

        private bool CheckFollowUpTogether(long _pitRequestRID, string _tranType) {
            List<GetPitRequestListResult> _followUp = new List<GetPitRequestListResult>();
            if (_tranType == "ADDCAPITAL" || _tranType == "CHECKIN") {
                _followUp = GetPitRequestLst_WorkStart.ToList();
            } else {
                _followUp = GetPitRequestLst_Normal.ToList();
            }
            if (_followUp.Where(q => q.FollowUpTogether == 'Y').Count() > 0) {
                if (_followUp.Where(x => x.RowID == _pitRequestRID).ToList().FirstOrDefault().FollowUpTogether == 'N') {
                    return false;
                } else {
                    return true;
                }
            } else {
                return true;
            }
        }

        private List<SetPitRequestCageActionResult> GenFollowUpTogetherList(long _pitRequestRID, string _tranType, string _uUID) {
            List<GetPitRequestListResult> _followUp = new List<GetPitRequestListResult>();
            List<GetPitRequestListResult> _sameUUIDList = new List<GetPitRequestListResult>();
            if (_tranType == "ADDCAPITAL" || _tranType == "CHECKIN") {
                _followUp = GetPitRequestLst_WorkStart.Where(q => q.FollowUpTogether == 'Y').ToList();
                _sameUUIDList = GetPitRequestLst_WorkStart.Where(q => q.UUID == _uUID && q.RowID != _pitRequestRID).ToList();
            } else {
                _followUp = GetPitRequestLst_Normal.Where(q => q.FollowUpTogether == 'Y').ToList();
                _sameUUIDList = GetPitRequestLst_Normal.Where(q => q.UUID == _uUID && q.RowID != _pitRequestRID).ToList();
            }
            //var _followUp = GetPitRequestLst_WorkStart.Where(q => q.FollowUpTogether == 'Y');
            List<SetPitRequestCageActionResult> _followUpList = new List<SetPitRequestCageActionResult>();
            if (_followUp.Count() > 1) {
                foreach (var item in _followUp) {
                    if (item.RowID != _pitRequestRID && item.UUID != _uUID) {
                        _followUpList.Add(new SetPitRequestCageActionResult { RowID = item.RowID });
                    }
                }
            }
            if (_sameUUIDList?.Count() > 0) {
                foreach (var item in _sameUUIDList) {
                    _followUpList.Add(new SetPitRequestCageActionResult { RowID = item.RowID });
                }
            }

            return _followUpList;
        }

        private void OnFinish(object pData) {
            if (pData != null) {
                GetPitRequestListResult _pData = (GetPitRequestListResult)pData;
                if ((_pData.ShowType == "A" && !string.IsNullOrEmpty(_pData.BTARefNo)) || (_pData.ShowType == "B" && !string.IsNullOrEmpty(_pData.ATARefNo))) {
                    if (MessageBox.Show(Lang.msgCageShowTypeNotMatchRequested, Lang.msgAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                        return;
                    } else {
                        CallAction_Finish(pData);
                    }
                } else if ((_pData.ShowType == "A" && !string.IsNullOrEmpty(_pData.ATARefNo)) || (_pData.ShowType == "B" && !string.IsNullOrEmpty(_pData.BTARefNo)) && _pData.RecStatus == 'I') {
                    if (MessageBox.Show(Lang.msgCageRequestedAmtNotSameAsOutAmt, Lang.msgAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                        return;
                    } else {
                        CallAction_Finish(pData);
                    }
                } else if (_pData.TranType != "ADDCAPITAL" && _pData.TranType != "CHECKIN") {
                    var _noTransfer = GetPitRequestLst_Normal.Where(q => q.UUID == _pData.UUID && q.TranType != "PAYCOMM" && q.IsTransferCentre == 'N' && q.RecStatus == 'I').ToList();
                    if (_noTransfer?.Count() > 0 && _pData.TranType != "PAYCOMM") {
                        if (MessageBox.Show(Lang.msgNotAllPitRequestHaveTransferRecord, Lang.msgAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                            return;
                        } else {
                            CallAction_Finish(pData);
                        }
                    } else {
                        CallAction_Finish(pData);
                    }
                } else {
                    CallAction_Finish(pData);
                }
            }
        }

        private void OnARolling(object pData) {
            if (((GetPitRequestListResult)pData).IsAccessAgentSummary) {
                Check_ActionCodeProcess("UPDATE", new ModelBase() {
                    bActionType = ActionType.INSERT,
                    bData = pData,
                    bType = "ONAROLLING",
                });
            } else {
                ShowMessage(DialogType.WarningConfirm, Lang.txtMsgGoToAgentSummaryMainViewFirst);
            }

        }


        private void OnBRolling(object pData) {
            if (((GetPitRequestListResult)pData).IsAccessAgentSummary) {
                Check_ActionCodeProcess("UPDATE", new ModelBase() {
                    bActionType = ActionType.INSERT,
                    bData = pData,
                    bType = "ONBROLLING"
                });
            } else {
                ShowMessage(DialogType.WarningConfirm, Lang.txtMsgGoToAgentSummaryMainViewFirst);
            }

        }


        private void OnConfirmIVR(object pData) {
            GetPitRequestListResult _requestData = (GetPitRequestListResult)pData;
            if (_requestData.AUIOU == 'Y' && _requestData.AUSTORE == 'Y') {
                ConfirmIVR(pData);
            } else if (_requestData.AUIOU == 'Y' && _requestData.RollType == "IOU") {
                ConfirmIVR(pData);
            } else if (_requestData.AUSTORE == 'Y' && (_requestData.RollType == "CHIPB" || _requestData.RollType == "CHIPI")) {
                ConfirmIVR(pData);
            } else if (_requestData.RollType == "CHIPC" || _requestData.RollType == "CHIPNN" || _requestData.RollType == "CASH") {
                ConfirmIVR(pData);
            } else {
                if (MessageBox.Show(Lang.msgIVRAccessRightNotMatchShowType, Lang.msgAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                } else {
                    ConfirmIVR(pData);
                }
            }

        }

        private void OnRedoIVR(object pData) {
            var _rt = pData as GetPitRequestListResult;
            //RedoIVRRequestedRID = _rt.RowID;
            //IsIVR = _rt.IsIVR ?? 'N';

            //SetPitRequestCageIVRRt _rtIVR = new SetPitRequestCageIVRRt();

            //_rtIVR.pCompNo = LoginInfo.wCompNo;
            //_rtIVR.pRequestRID = RedoIVRRequestedRID ?? 0;
            //_rtIVR.pIVR = "Y";
            //_rtIVR.pSettleUUID = "";
            //if (_rt.RecStatus == 'W') {
            //    _rtIVR.pUpdBy = base.UpdateUserRid ?? 0;
            //} else {
            //    _rtIVR.pUpdBy = _rt.UpdBy ?? 0;
            //}
            //Save_IVR(_rtIVR);

            //if (SysInfo.IsTelB) {
            //    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVR_TelBView), "CheckIVR", new RollsMary.Base.Model.ActionByModel() {
            //        IVRType = IVRType.CHECKING_PWD,
            //        pAgentCodeIn = _rt.AgentCodeIn,
            //        pUpLvlAgentCodeIn = "",
            //        pType = ""
            //    });
            //} else {
            CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "CheckIVR", new RollsMary.Base.Model.ActionByModel() {
                IVRType = IVRType.CHECKING_PWD,
                pAgentCodeIn = _rt.AgentCodeIn,
                pUpLvlAgentCodeIn = "",
                pType = "",
                bData = pData
            });
            //}
        }

        private void EditHistory(object pData) {

            //RedoIVRRequestedRID = _rt.RowID;
            //IsIVR = _rt.IsIVR ?? 'N';

            //SetPitRequestCageIVRRt _rtIVR = new SetPitRequestCageIVRRt();

            //_rtIVR.pCompNo = LoginInfo.wCompNo;
            //_rtIVR.pRequestRID = RedoIVRRequestedRID ?? 0;
            //_rtIVR.pIVR = "Y";
            //_rtIVR.pSettleUUID = "";
            //if (_rt.RecStatus == 'W') {
            //    _rtIVR.pUpdBy = base.UpdateUserRid ?? 0;
            //} else {
            //    _rtIVR.pUpdBy = _rt.UpdBy ?? 0;
            //}
            //Save_IVR(_rtIVR);

            //if (SysInfo.IsTelB) {
            //    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVR_TelBView), "CheckIVR", new RollsMary.Base.Model.ActionByModel() {
            //        IVRType = IVRType.CHECKING_PWD,
            //        pAgentCodeIn = _rt.AgentCodeIn,
            //        pUpLvlAgentCodeIn = "",
            //        pType = ""
            //    });
            //} else {

            GetPitRequestListResult GetPitRequestListData = pData as GetPitRequestListResult;
            ModelBase _param = new ModelBase() { bData = GetPitRequestListData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.PITREQUESTDTL, bRowID = GetPitRequestListData.RowID ?? 0 };

            CreatePage(typeof(PitRequestDtlView).Module.Name, typeof(PitRequestDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);

        }

        private async void Save_Data(SetPitRequestCageActionRt pRt) {

            string _rtn = await _repository.SetPitRequestCageAction(pRt);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn);
            }
        }

        private async void Save_IVR(SetPitRequestCageIVRRt pRt) {
            if (IsIVR == 'N') {
                string _rtn = await _repository.SetPitRequestCageIVR(pRt);
                if (_rtn == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn);
                }
            }
        }

        private void Call_FinancialCentre(GetPitRequestListResult pitReqData) {

            if (!string.IsNullOrEmpty(pitReqData.AgentCodeIn)) {
                RequestModel _requestDtl = new RequestModel() {
                    TranType = pitReqData.TranType == "RETURN" ? "WITHDRAWAL" : pitReqData.TranType,
                    CashFlow = "CHIPB",
                    Action = pitReqData.TranType == "RETURN" ? "REPAYMENT" : "CASH",
                    ToAgentCodeIn = pitReqData.TranType == "TRANSFER" ? pitReqData.ToAgentCodeIn : "",
                    CurrCode = pitReqData.CurrCode,
                    HaveIVR = 'N',//pitReqData.IsIVR ?? 'N',
                };
                if (pitReqData.TranType == "TRANSFER") {
                    var _transferList = new List<TransferTypeModel>();
                    var _otherTranfer = GetPitRequestLst_Normal.Where(q => q.UUID == pitReqData.UUID && q.TranType == "TRANSFER" && q.RowID != pitReqData.RowID && q.CurrCode == pitReqData.CurrCode && q.RecStatus == pitReqData.RecStatus).ToList();

                    if (_otherTranfer.Count() > 0) {
                        foreach (var item in _otherTranfer) {
                            _transferList.Add(new TransferTypeModel { Amt = item.Amt ?? 0, ToAgentCodeIn = item.ToAgentCodeIn, ToAgentCodeInDisplay = item.ToAgentCodeInDisplay, ToAgentCode = item.ToAgentCode, ToAgentCName = item.ToAgentCName, CurrCode = item.CurrCode });
                        }
                        _requestDtl.TransferList = _transferList;
                    }
                }
                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                    bAgentCodeIn = pitReqData.AgentCodeIn,
                    pDisplayType = FinancialDisplayType.REQUEST,
                    RequestDtl = _requestDtl,
                    wCurrCode = pitReqData.CurrCode,
                    RequestRID = pitReqData.RowID ?? 0,
                    bFunctionCd = FunctionCd,
                    bFlowCd = FunctionCd,
                    wAmount = pitReqData.Amt ?? 0,
                }, true, ActionType.NONE, false);
            } else {

                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentRequired);
            }
        }

        private async void Call_RollingCentre(long pRowID, ActionType action, string ATARefNo, string _tranType) {

            GetPitRequestDtlRt _rt = new GetPitRequestDtlRt() { pPitTranRequestRID = pRowID };
            GetPitRequestDtlRp _rp = await _repository.GetPitRequestDtl(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {

                if (action == ActionType.INSERT) {
                    CreatePage(typeof(RollingCenterDtlView).Module.Name
                        , typeof(RollingCenterDtlView).FullName
                        , ViewModelCode.ROLLCENTERDTL
                        , new ModelBase() {
                            bActionType = ActionType.INSERT,
                            bRowID = 0,
                            bFunctionCd = FunctionCd,
                            bType = _tranType,
                            bAgentCodeIn = _rp.wLst.FirstOrDefault().AgentCodeIn,
                            bData = _rp
                        }, ActionType.INSERT);
                } else {
                    CreatePage(typeof(RollingCenterDtlView).Module.Name, typeof(RollingCenterDtlView).FullName, ViewModelCode.ROLLCENTERDTL,
                         new ModelBase() {
                             bActionType = ActionType.EDIT,
                             bFunctionCd = FunctionCd,
                             bType = _tranType,
                             bAgentCodeIn = _rp.wLst.FirstOrDefault().AgentCodeIn,
                             bGuid = _rp.wLst.Where(q => (!string.IsNullOrEmpty(q.wBatchGuid))).ToList().FirstOrDefault().wBatchGuid,
                             bRefNo = ATARefNo,
                             bData = _rp

                         }, ActionType.EDIT);
                }
            }

        }

        private async void Call_CounterRolling(long pRowID, string pRollTranNo, decimal pAmt) {

            GetPitRequestDtlRt _rt = new GetPitRequestDtlRt() { pPitTranRequestRID = pRowID };
            GetPitRequestDtlRp _rp = await _repository.GetPitRequestDtl(_rt);

            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                CreatePage(typeof(CounterRollingView).Module.Name
                , typeof(CounterRollingView).FullName
                , ViewModelCode.COUNTERROLLING
                , new ModelBase() { bRowID = -1, bActionType = ActionType.EDIT, bFunctionCd = FunctionCd, bData = _rp });
            }
        }

        private void Call_SettleTranComplexLst(string pAgentCodeIn) {
            CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleTranComplexLstView", ViewModelCode.SETTLETRANCOMPLEXLST,
                new ModelBase() {
                    bAgentCodeIn = pAgentCodeIn,
                    bData = DateTime.UtcNow.AddHours(8).ToString("yyyyMM")
                }, ActionType.EDIT);
        }

        private void CancelIVR() {
            var _agentList = GetPitRequestLst_WorkStart.Where(q => q.AgentCodeIn == SysInfo.IVR.wAgentCodeIn);
            if (_agentList.Where(q => q.RecStatus == 'I').Count() == 0) {
                SysInfo.IVR = new IVRModel();
                SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
                SysInfo.IVR.wAgentCodeIn = "";
                SysInfo.IVR.wCheckAgentCodeIn = "";
                SysInfo.IVR.wIVRpw = "";
                SysInfo.IVR.wAgentCode_Display = "";
            }
        }
        private void CreatePopup_AgentSummary_Normal(string pAgentCodeIn) {
            CreatePopup_AgentSummary(pAgentCodeIn);
        }

        private void CreatePopup_AgentSummary_WorkStart(object pData) {
            string _pPage = (pData as object[])[0].ToString();
            string _pValue = (pData as object[]).Count() > 1 ? (pData as object[])[1].ToString() : "";
            object _pRecord = (pData as object[]).Count() > 2 ? (pData as object[])[2] : null;
            PitTicketItemModel_WorkStart _recordWorkStart = new PitTicketItemModel_WorkStart();
            PitTicketItemModel_Normal _recordNormal = new PitTicketItemModel_Normal();
            if (_pPage == "WorkStart") {
                _recordWorkStart = _pRecord as PitTicketItemModel_WorkStart;
                //AccessToAgentSummaryRID = _recordWorkStart.RowID;
                AccessToAgentSummaryUUID = _recordWorkStart.UUID;
            } else {
                _recordNormal = _pRecord as PitTicketItemModel_Normal;
                //AccessToAgentSummaryRID = _recordNormal.RowID;
                AccessToAgentSummaryUUID = _recordNormal.UUID;
            }


            bool _RtnResult = true;

            Messenger.Default.Register<RollsMary.Base.Model.PopupReturnMessage>(this, "AGENT_SUMMARY", m => {
                Messenger.Default.Unregister<RollsMary.Base.Model.PopupReturnMessage>(this, "AGENT_SUMMARY");

                if (m.pResult == PopupResultType.Success) {
                    _RtnResult = true;
                } else {
                    _RtnResult = false;
                }

                OnChild_Closed(m.pFunctionCd, m.pResult, m.pResultModel);
            });

            Messenger.Default.Send(new Base.Model.FunctionMessage {
                pLibraryName = "RollsMary.Agent.dll",
                pNamespace = "RollsMary.Agent.View.AgentSummaryMainView",
                pRtnToken = "AGENT_SUMMARY",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = false,
                pScrollBarVisibility = ScrollBarVisibility.Disabled,

                IsPopupFullScreen = true,
                pParam = new ModelBase() { bAgentCodeIn = _recordWorkStart.AgentCodeIn != null ? _recordWorkStart.AgentCodeIn : _recordNormal.AgentCodeIn }
            });
        }

        private void CallAction_Finish(object pData) {
            SetPitRequestCageActionRt _rt = new SetPitRequestCageActionRt();
            GetPitRequestListResult _requestData = (GetPitRequestListResult)pData;
            List<SetPitRequestCageActionResult> _sameUUIDListRID = new List<SetPitRequestCageActionResult>();

            if (_requestData.TranType != "CHECKIN" && _requestData.TranType != "ADDCAPITAL") {
                List<GetPitRequestListResult> _sameUUIDList = GetPitRequestLst_Normal.Where(q => q.UUID == _requestData.UUID && q.RowID != _requestData.RowID && q.TranType != "PAYCOMM" && q.RecStatus == _requestData.RecStatus).ToList();
                if (_sameUUIDList?.Count() > 0) {
                    foreach (var item in _sameUUIDList) {
                        _sameUUIDListRID.Add(new SetPitRequestCageActionResult { RowID = item.RowID });
                    }
                }
            }
            _rt.pCompNo = LoginInfo.wCompNo;
            _rt.pRequestRID = _requestData.RowID ?? 0;
            _rt.pResponseRemark = _requestData.ResponseRemark;
            _rt.pAction = "C";
            _rt.pSettleUUID = "";
            _rt.pRecStatus = _requestData.RecStatus.ToString();
            _rt.pFollowUpTogetherRidXML = _sameUUIDListRID.ToArray();
            if (_rt.pRecStatus == "W") {
                _rt.pUpdBy = base.UpdateUserRid ?? 0;
            } else {
                _rt.pUpdBy = _requestData.UpdBy ?? 0;
            }

            Check_ActionCodeProcess("FINISH", new ModelBase() {
                bActionType = ActionType.UPDATE,
                bData = _rt
            });

            CancelIVR();
        }

        private void ConfirmIVR(object pData) {
            GetPitRequestListResult _requestData = (GetPitRequestListResult)pData;
            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt;
            string _privatekey = "BwIAAACkAABSU0EyAAQAAAEAAQCxdmy5umTFSiHetj1UKUnbGPS/1f2eymDmOrqgaqNV6LCBhoZQnT62sxCMKC8nwTxuKa+HdE+KOGEk5P7M/0ULlhVWHP02rdkkg2D/9zufrlzYukbCq4kKSEiJfpjSCNZnyWBYC4LDn0bxgfRtp6vx4WRqtCQi6fpkG3THvf/rreuoIMfIU8sGsBgy40H5NvnZgV0HpQ1KNE2zI+hyVYsED0mPaCHWofab1i1yXPa5SUet5GH5uUqXR7qr9f7YJsPTd/SBjSjyELq0h7FXVcHnEK6ECmFiMpLvrmO1W91ZTSOMyb0uncqtR83JE4ZQlDKqcpSqadUT6RhUFq07kSbk6XfyX3i5lpLkNJnZJPJoCYaRtY9KRqJogMGRPXYPP43dFyF/m7KwPfdgfhGSHgnlfpA/JUJ0aFH5xCJU/adZwVUyYryj0AV8BT7Oj9p2dCdipNyHCAWa8QWM/tPW43ThEqhYlnBhzgCMuZdvNdmSmfcKTbAzOkkpUDw82WQtoKPM7hfOPwhr4p/dnH6m4rLFQM83+o+xI4Oj6u7i35k0c214DjJyKrrDrYLm3BtEOYWEzZ/s684AQbGlS5E0oVNH9RYbj+NKAL0pYgvmg5ysReqq4XA8HqH/drpBkTeVEDKm1j9w4Y8N9rfKTUKWPjlhmp+a/wxo3n0PvUYlTcGc/n05q/nxZjnQ2XL3uXFXoW8baOCwuLTgHtesrEE8oGOcb2lNm6KPVeSCi0/GUxgH0YXpuxH5bsPRUnepCfGov5s=";
            string _IVRPassword_PARTIAL = "";
            if (string.IsNullOrEmpty(_requestData.IVRPwd)) {
                _IVRPassword_PARTIAL = "";
            } else {
                _IVRPassword_PARTIAL = Share.Helper.API_Cryptography.Decrypt(_privatekey, _requestData.IVRPwd);

            }
            SysInfo.IVR = new IVRModel();
            SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
            SysInfo.IVR.wAgentCodeIn = _requestData.AgentCodeIn;
            SysInfo.IVR.wCheckAgentCodeIn = _requestData.AuthAgentCodeIn;
            SysInfo.IVR.wIVRpw = _symCrpt.Encrypt(_IVRPassword_PARTIAL);
            SysInfo.IVR.wAgentCode_Display = _requestData.AuthAgentCodeInDisplay;
            if (SysInfo.IVR.wAgentCodeIn == _requestData.AgentCodeIn) {
                ShowMessage(DialogType.Information, Lang.msgConfirmIVRSuccessed);
            }


        }

        private void OnDisableDiffAgent(object pData) {
            GetPitRequestListResult _record = pData as GetPitRequestListResult;
            if (_record != null) {
                if (_record.TranType == "ADDCAPITAL" || _record.TranType == "CHECKIN") {
                    GetPitRequestLst_Normal.ToList().ForEach(q => q.FollowUpTogether = 'N');
                    GetPitRequestLst_WorkStart.Where(q => q.UUID == _record.UUID).ToList().ForEach(q => q.FollowUpTogether = _record.FollowUpTogether);
                    var _disableAgentExists = GetPitRequestLst_WorkStart.Where(q => q.IsEnableFollowUpTogether == 'N').Count() > 0 ? true : false;
                    if (!_disableAgentExists) {
                        GetPitRequestLst_WorkStart.Where(q => q.AgentCodeIn != _record.AgentCodeIn).ToList().ForEach(q => q.IsEnableFollowUpTogether = 'N');
                    }
                } else {
                    GetPitRequestLst_WorkStart.ToList().ForEach(q => q.FollowUpTogether = 'N');
                    GetPitRequestLst_Normal.Where(q => q.UUID == _record.UUID).ToList().ForEach(q => q.FollowUpTogether = _record.FollowUpTogether);
                    var _disableAgentExists = GetPitRequestLst_Normal.Where(q => q.IsEnableFollowUpTogether == 'N').Count() > 0 ? true : false;
                    if (!_disableAgentExists) {
                        GetPitRequestLst_Normal.Where(q => q.AgentCodeIn != _record.AgentCodeIn).ToList().ForEach(q => q.IsEnableFollowUpTogether = 'N');
                    }
                }
            }
        }

        private void OnEnableAllAgent(object pData) {
            GetPitRequestListResult _record = pData as GetPitRequestListResult;
            List<GetPitRequestListResult> _followUp = new List<GetPitRequestListResult>();

            if (_record != null) {
                if (_record.TranType == "ADDCAPITAL" || _record.TranType == "CHECKIN") {
                    _followUp = GetPitRequestLst_WorkStart.Where(q => q.FollowUpTogether == 'Y').ToList();
                    GetPitRequestLst_WorkStart.Where(q => q.UUID == _record.UUID).ToList().ForEach(q => q.FollowUpTogether = _record.FollowUpTogether);
                    if (_followUp.Count() == 0) {
                        GetPitRequestLst_WorkStart.ForEach(q => q.IsEnableFollowUpTogether = 'Y');
                    }
                } else {
                    _followUp = GetPitRequestLst_Normal.Where(q => q.FollowUpTogether == 'Y').ToList();
                    GetPitRequestLst_Normal.Where(q => q.UUID == _record.UUID).ToList().ForEach(q => q.FollowUpTogether = _record.FollowUpTogether);
                    if (_followUp.Count() == 0) {
                        GetPitRequestLst_Normal.ForEach(q => q.IsEnableFollowUpTogether = 'Y');
                    }
                }
            }
            #endregion
        }

        private void HandleNormalProcess(GetPitRequestListResult _pitReqData) {
            if (_pitReqData != null) {
                SetPitRequestCageActionRt _rt = new SetPitRequestCageActionRt();
                switch (_pitReqData.TranType) {
                    //綜合理財
                    case "DEPOSIT":
                    case "WITHDRAWAL":
                    case "TRANSFER":
                    case "RETURN":
                        Call_FinancialCentre(_pitReqData);
                        break;
                    //綜合出糧管理
                    case "PAYCOMM":
                        Call_SettleTranComplexLst(_pitReqData.AgentCodeIn);
                        break;
                    default:
                        break;
                }
            }
        }

        private async void ShowTransferAllTran(object pData) {
            IsBusy = true;
            try {
                var _pData = (GetPitRequestListResult)pData;
                bool _rtnResult = false;
                GetPitRequestTransferAllTranRt _rt = new GetPitRequestTransferAllTranRt { pPitTranRequestRID = _pData.RowID };
                GetPitRequestTransferAllTranRp _rp = await _repository.GetPitRequestTransferAllTran(_rt);

                if (_rp.wLst?.Length > 0) {
                    //_rp.wLst.ToList().ForEach(obj => obj.wRollBackRemark = _result?.wRefNo);
                    DataList<GetTransferAllTranResult> _rtnList = new DataList<GetTransferAllTranResult>();
                    foreach (var item in _rp.wLst) {
                        _rtnList.Add(item.CastWithPropertyNames<GetTransferAllTranResult>());
                    }
                    _rtnResult = CreatePopup(typeof(PopupTransferAllTranView), "Pop_TransferAllTran", new ModelBase() { bData = new DataList<GetTransferAllTranResult>(_rtnList.Where(q => q.wIsVoid == 'N')), bGuid = _pData.TransferCentreGUID, bType = "CENTRE", bFunctionCd = FunctionCd }, true);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        public class PitListItem : INotifyPropertyChanged {

            private bool _IsShowTabRequestDtl = false;
            public bool IsShowTabRequestDtl {
                get { return _IsShowTabRequestDtl; }
                set {
                    _IsShowTabRequestDtl = value;
                    OnPropertyChanged("IsShowTabRequestDtl");
                }
            }

            private List<PitTicketItemModel_Normal> _GetPitTicketLst_Normal;
            public List<PitTicketItemModel_Normal> GetPitTicketLst_Normal {
                get { return _GetPitTicketLst_Normal; }
                set {
                    _GetPitTicketLst_Normal = value;
                    OnPropertyChanged("GetPitTicketLst_Normal");
                }
            }

            private List<PitTicketItemModel_WorkStart> _GetPitTicketLst_WorkStart;
            public List<PitTicketItemModel_WorkStart> GetPitTicketLst_WorkStart {
                get { return _GetPitTicketLst_WorkStart; }
                set {
                    _GetPitTicketLst_WorkStart = value;
                    OnPropertyChanged("GetPitTicketLst_WorkStart");
                }
            }

            public event PropertyChangedEventHandler PropertyChanged;

            private void OnPropertyChanged(string propertyName) {
                PropertyChangedEventHandler changed = PropertyChanged;
                if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
            }
        }

        public class PitTicketItemModel_Normal : INotifyPropertyChanged {

            private bool _IsShowRequestDtl = false;
            public bool IsShowRequestDtl {
                get { return _IsShowRequestDtl; }
                set {
                    _IsShowRequestDtl = value;
                    OnPropertyChanged("IsShowRequestDtl");
                }
            }
            public string TicketNumber { get; set; }
            public string AgentCodeIn { get; set; }
            public string AgentCode { get; set; }
            public string AgentCodeInDisplay { get; set; }
            public string AgentCName { get; set; }
            public string ReferTable { get; set; }
            public long ReferRID { get; set; }
            public string CustType { get; set; }
            public string CustName { get; set; }
            public long CustReferRID { get; set; }
            public string CustTel { get; set; }
            public char IsIVR { get; set; }
            public char TicketRecStatus { get; set; }
            public string FollowByStaffName { get; set; }
            public string UpdByStaffName { get; set; }
            public DateTime UpdDT { get; set; }

            private List<GetPitRequestListResult> _GetPitRequestLst_Normal;
            public List<GetPitRequestListResult> GetPitRequestLst_Normal {
                get {
                    if (_GetPitRequestLst_Normal == null) {
                        _GetPitRequestLst_Normal = new List<GetPitRequestListResult>();
                    }
                    return _GetPitRequestLst_Normal;
                }
                set {
                    _GetPitRequestLst_Normal = value;
                    OnPropertyChanged("GetPitRequestLst_Normal");
                }
            }

            public event PropertyChangedEventHandler PropertyChanged;
            private void OnPropertyChanged(string propertyName) {
                PropertyChangedEventHandler changed = PropertyChanged;
                if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
            }
            public char IsPriority { get; set; }
            public char AUCOMM { get; set; }
            public char AUIOU { get; set; }
            public char AUSTORE { get; set; }
            //public long? RowID { get; set; }
            public long UpdBy { get; set; }
            //public char? RecStatus { get; set; }
            //public string ToAgentCodeIn { get; set; }
            //public string ToAgentCodeInDisplay { get; set; }
            public string SourceType { get; set; }
            public string UUID { get; set; }
        }

        public class PitTicketItemModel_WorkStart : INotifyPropertyChanged {

            private bool _IsShowRequestDtl = false;
            public bool IsShowRequestDtl {
                get { return _IsShowRequestDtl; }
                set {
                    _IsShowRequestDtl = value;
                    OnPropertyChanged("IsShowRequestDtl");
                }
            }
            public string TicketNumber { get; set; }
            public string AgentCodeIn { get; set; }
            public string AgentCode { get; set; }
            public string AgentCodeInDisplay { get; set; }
            public string AgentCName { get; set; }
            public string ReferTable { get; set; }
            public long ReferRID { get; set; }
            public string CustType { get; set; }
            public string CustName { get; set; }
            public long CustReferRID { get; set; }
            public string CustTel { get; set; }
            public char IsIVR { get; set; }
            public char TicketRecStatus { get; set; }
            public string FollowByStaffName { get; set; }
            public string UpdByStaffName { get; set; }
            public DateTime UpdDT { get; set; }

            private List<GetPitRequestListResult> _GetPitRequestLst_WorkStart;
            public List<GetPitRequestListResult> GetPitRequestLst_WorkStart {
                get {
                    if (_GetPitRequestLst_WorkStart == null) {
                        _GetPitRequestLst_WorkStart = new List<GetPitRequestListResult>();
                    }
                    return _GetPitRequestLst_WorkStart;
                }
                set {
                    _GetPitRequestLst_WorkStart = value;
                    OnPropertyChanged("GetPitRequestLst_WorkStart");
                }
            }

            public event PropertyChangedEventHandler PropertyChanged;
            private void OnPropertyChanged(string propertyName) {
                PropertyChangedEventHandler changed = PropertyChanged;
                if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
            }
            public char IsSecretPlay { get; set; }
            public char IsCashSecretPlay { get; set; }
            public char IsCreditSecretPlay { get; set; }
            public char IsPriority { get; set; }
            public char AUCOMM { get; set; }
            public char AUIOU { get; set; }
            public char AUSTORE { get; set; }
            //public string StatusStr { get; set; }
            public bool CanConfirmIVR { get; set; }
            public string ATARefNoWithCardCode { get; set; }
            public string RollingCard { get; set; }
            public string OperateRemark { get; set; }
            public long UpdBy { get; set; }
            public string UUID { get; set; }
            //public char? RecStatus { get; set; }
            public long? RowID { get; set; }
            public bool IsAccessAgentSummary { get; set; }
            public char IsExistedRefNo { get; set; }
            public char FollowUpTogether { get; set; }
            public char IsEnableFollowUpTogether { get; set; }
            public string SourceType { get; set; }
        }
    }
}
