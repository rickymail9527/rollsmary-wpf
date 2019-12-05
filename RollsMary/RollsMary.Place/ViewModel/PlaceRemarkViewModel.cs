using GalaSoft.MvvmLight.Command;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace RollsMary.Place.ViewModel {

    public class PlaceRemarkViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceRemarkViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        private string __remarkType = "";
        private long __custWinLossRID = -1;
        private string __prevShiftRemarkStr = string.Empty;

        #endregion private properties

        public PlaceRemarkViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
        }

        #region commands

        private RelayCommand __addRemarkCommand;

        public RelayCommand AddRemarkCommand {
            get {
                if (__addRemarkCommand == null)
                    __addRemarkCommand = new RelayCommand(OnAddRemarkCommand);
                return __addRemarkCommand;
            }
        }

        private RelayCommand<object> __deleteRemarkCommand;

        public RelayCommand<object> DeleteRemarkCommand {
            get {
                if (__deleteRemarkCommand == null)
                    __deleteRemarkCommand = new RelayCommand<object>(OnDeleteRemarkCommand);
                return __deleteRemarkCommand;
            }
        }

        private RelayCommand<object> __addCapitalCommand;

        public RelayCommand<object> AddCapitalCommand {
            get {
                if (__addCapitalCommand == null)
                    __addCapitalCommand = new RelayCommand<object>(OnAddCapitalCommand);
                return __addCapitalCommand;
            }
        }

        #endregion commands

        #region getters and setters

        private bool __isAddCapital = false;

        public bool IsAddCapital {
            get { return __isAddCapital; }
            set { Set(() => IsAddCapital, ref __isAddCapital, value); }
        }

        private bool __IsActionEnabled = true;

        public bool IsActionEnabled {
            get { return __IsActionEnabled; }
            set { Set(() => IsActionEnabled, ref __IsActionEnabled, value); }
        }

        private bool __IsAmtTypeEnabled = true;

        public bool IsAmtTypeEnabled {
            get { return __IsAmtTypeEnabled; }
            set { Set(() => IsAmtTypeEnabled, ref __IsAmtTypeEnabled, value); }
        }


        public string RemarkType {
            get { return __remarkType; }
            set { Set(() => RemarkType, ref __remarkType, value); }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private decimal __amount = 0;
        public decimal Amount { get { return __amount; } set { Set(() => Amount, ref __amount, value); } }

        private short __seqNo = 0;
        public short SeqNo { get { return __seqNo; } set { Set(() => SeqNo, ref __seqNo, value); } }

        private string __leaveAction = "";
        public string LeaveAction { get { return __leaveAction; } set { Set(() => LeaveAction, ref __leaveAction, value); } }

        private string __capitalType = "";
        public string CapitalType { get { return __capitalType; } set { Set(() => CapitalType, ref __capitalType, value); } }

        private string __leaveType = "";
        public string LeaveType { get { return __leaveType; } set { Set(() => LeaveType, ref __leaveType, value); } }

        private string __remarkResult = "";

        public string RemarkString {
            get { return __remarkResult; }
            set { Set(() => RemarkString, ref __remarkResult, value); }
        }
        private string __InputType = string.Empty;

        public string InputType {
            get { return __InputType; }
            set { Set(() => InputType, ref __InputType, value); }
        }
        private int __recordCnt = 0;

        public int RecordCnt {
            get { return RemarkDataList.Count(); }
            set { Set(() => RecordCnt, ref __recordCnt, value); }
        }

        private DataList<GetRemark_PLACEResult> __remarkDataList = new DataList<GetRemark_PLACEResult>();

        public DataList<GetRemark_PLACEResult> RemarkDataList {
            get { return __remarkDataList; }
            set {
                if (value != null) {
                    foreach (var item in value) {
                        item.IsEnableAction = (item.wAction != "S" && IsActionEnabled);
                    }
                }
                Set(() => RemarkDataList, ref __remarkDataList, value);
            }
        }

        private RelayCommand<GetRemark_PLACEResult> __ActionChangedCommand;

        public RelayCommand<GetRemark_PLACEResult> ActionChangedCommand {
            get {
                if (__ActionChangedCommand == null)
                    __ActionChangedCommand = new RelayCommand<GetRemark_PLACEResult>((param) => ActionSelectionChanged(param));
                return __ActionChangedCommand;
            }
        }

        private Visibility __VisTopPanel = Visibility.Visible;

        public Visibility VisTopPanel {
            get { return __VisTopPanel; }
            set { Set(() => VisTopPanel, ref __VisTopPanel, value); }
        }

        #endregion getters and setters

        #region public functions

        public override void Preload() {
            if (this.ParamIn is Model.RemarkDataModel) {
                RemarkType = (this.ParamIn as Model.RemarkDataModel).pType;
                InputType = (this.ParamIn as Model.RemarkDataModel).pInputType;
                __custWinLossRID = (this.ParamIn as Model.RemarkDataModel).pCustWinLossRID;
                SetTitleName();
                LoadData();
            }

            base.Preload();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.PLACE_REMARK;
            base.Set_ViewModel();
        }

        public override async void Run_SaveCommand() {
            //List<GetRemark_PLACEResult> _recordStateDataList = __remarkDataList.GetChange().ToList();
            List<GetRemark_PLACEResult> _recordStateDataList = __remarkDataList.GetChange().ToList();
            ////insert
            //if (_recordStateDataList.Where(w => w.RecordState == "I").Any()) {
            //    SetRemarkRp _rp = await __repository.SetRemark(_recordStateDataList.Where(w => w.RecordState == "I").ToList(), ActionType.INSERT);

            //    if (_rp.ErrCode != 0) {
            //        ShowMessage(DialogType.Error, Lang.global_txtInvalid + Lang.global_txtData + ":" + _rp.msg);
            //    }
            //}

            ////update
            //if (_recordStateDataList.Where(w => w.RecordState == "U").Any()) {
            //    SetRemarkRp _rp = await __repository.SetRemark(_recordStateDataList.Where(w => w.RecordState == "U").ToList(), ActionType.UPDATE);

            //    if (_rp.ErrCode != 0) {
            //        ShowMessage(DialogType.Error, Lang.global_txtInvalid + Lang.global_txtData + ":" + _rp.msg);
            //    }
            //}

            ////delete
            //if (_recordStateDataList.Where(w => w.RecordState == "D").Any()) {
            //    SetRemarkRp _rp = await __repository.SetRemark(_recordStateDataList.Where(w => w.RecordState == "D").ToList(), ActionType.DELETE);

            //    if (_rp.ErrCode != 0) {
            //        ShowMessage(DialogType.Error, Lang.global_txtInvalid + Lang.global_txtData + ":" + _rp.msg);
            //    }
            //}

            //__remarkDataList.ToList().ForEach(e => e.RowID)

            base.Run_SaveCommand();
            ReloadRemarkString();
            ParamOut = new ModelBase() { bData = __remarkDataList.GetChange().ToList(), bMsg = RemarkString };
            base.Run_CloseCommand(PopupResultType.Success);
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRemark_PLACEResult>(pListView);
        //}

        #endregion public functions

        #region private functions

        private void ActionSelectionChanged(GetRemark_PLACEResult data) {
            //OP#24352, 現場客不需要選擇得到, 只有電投使用, 但有DISPLAY 需要
            if (data.wAction == "S") {
                ShowMessage(DialogType.Warning, Lang.msgCanNotSelectS);
                data.wAction = "";
            }
        }

        //private async void LoadData() {
        //    IsBusy = true;
        //    try {
        //        List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
        //        GetRemarkRp _rp = await __repository.GetRemark(__custWinLossRID, RemarkType, 99999, 1);

        //        if (_rp != null && _rp.msg == "OK")
        //            _lst = _rp.wLst.ToList();

        //        RemarkDataList = new DataList<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
        //        LoadPreviousShiftRemarkString();
        //        ReloadRemarkString();
        //    }
        //    finally {
        //        IsBusy = false;
        //    }
        //}
        private async void LoadData() {
            await Task.Delay(1);

            switch (RemarkType) {
                case "LEAVE":
                    HideColumns = InputType == "IPAD" ? "3,7,8,9" : "3,7";
                    break;

                case "CAPITAL":
                    HideColumns = InputType == "IPAD" ? "0,4,8,9" : "0,4";
                    break;
            }

            if ((this.ParamIn as Model.RemarkDataModel).bData is List<GetRemark_PLACEResult>)
                RemarkDataList = new DataList<GetRemark_PLACEResult>((this.ParamIn as Model.RemarkDataModel).bData as List<GetRemark_PLACEResult>);

            DataList<GetRemark_PLACEResult> tmpDataList = new DataList<GetRemark_PLACEResult>();
            foreach (GetRemark_PLACEResult pData in RemarkDataList) {
                if (pData.RecordState == "D")
                    tmpDataList.Add(pData as GetRemark_PLACEResult);
            }
            foreach (GetRemark_PLACEResult pData in tmpDataList) {
                if (pData.RecordState == "D")
                    RemarkDataList.Remove(pData as GetRemark_PLACEResult);
            }
            //ReloadRemarkString();
            LoadPreviousShiftRemarkString();
            ReloadRemarkString();
            SetControl();
        }

        private void LoadPreviousShiftRemarkString() {
            if (RemarkDataList.Where(q => q.wDate != null).Count() > 0) {
                List<GetRemark_PLACEResult> _prevRemarkLst = RemarkDataList.Where(q => q.wDate != null).OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo).ToList();
                DateTime _prevShiftDate = (DateTime)_prevRemarkLst.FirstOrDefault().wDate;
                string _amtType = string.Empty;
                string _action = string.Empty;
                string _seperator = "+";
                if (RemarkType == "LEAVE") {
                    _seperator = ",";
                }

                foreach (GetRemark_PLACEResult _rec in _prevRemarkLst) {
                    _amtType = (RemarkType == "CAPITAL")
                    ? (Share.Global.OptionLst.CapitalRemarkTypeLst.Options.Where(w => w.Key == _rec.wAmtType).Select(s => s.Title).FirstOrDefault() ?? "")
                    : (Share.Global.OptionLst.LeaveRemarkTypeLst.Options.Where(w => w.Key == _rec.wAmtType).Select(s => s.Title).FirstOrDefault() ?? "");
                    _amtType = _amtType == "NIL" ? "" : _amtType;

                    if (RemarkType == "LEAVE") {
                        _action = Share.Global.OptionLst.LeaveRemarkTypeLst.Options.Where(w => w.Key == _rec.wAction).Select(s => s.Title).FirstOrDefault() ?? "";
                    }

                    if (_rec.wDate != _prevShiftDate) {
                        if (RemarkType == "CAPITAL") __prevShiftRemarkStr = "<" + __prevShiftRemarkStr + ">";
                        _prevShiftDate = (DateTime)_rec.wDate;
                    }
                    //_amtType = (_rec.wAmtType == Lang.emptyString) ? string.Empty : _rec.wAmtType;
                    __prevShiftRemarkStr += ((string.IsNullOrEmpty(__prevShiftRemarkStr)) ? string.Empty : _seperator) + _action + _rec.wAmt.ToString("#,##0.####") + _amtType;
                }
                if (RemarkType == "CAPITAL") __prevShiftRemarkStr = "<" + __prevShiftRemarkStr + ">";
            }
        }

        private string RemarkListToString() {
            List<GetRemark_PLACEResult> _list = RemarkDataList.Where(q => q.wDate == null).OrderBy(o => o.wSeqNo).ToList();
            string _rtn = string.Empty;
            string _amtType = string.Empty;
            string _action = string.Empty;
            string _seperator = "+";

            if (RemarkType == "LEAVE") {
                _seperator = ",";
            }

            foreach (GetRemark_PLACEResult _rec in _list) {
                _amtType = (RemarkType == "CAPITAL")
                    ? (Share.Global.OptionLst.CapitalRemarkTypeLst.Options.Where(w => w.Key == _rec.wAmtType).Select(s => s.Title).FirstOrDefault() ?? "")
                    : (Share.Global.OptionLst.LeaveRemarkTypeLst.Options.Where(w => w.Key == _rec.wAmtType).Select(s => s.Title).FirstOrDefault() ?? "");
                _amtType = _amtType == "NIL" ? "" : _amtType;
                if (RemarkType == "LEAVE") {
                    _action = Share.Global.OptionLst.LeaveRemarkActionLst.Options.Where(w => w.Key == _rec.wAction).Select(s => s.Title).FirstOrDefault() ?? "";
                }

                _rtn += ((string.IsNullOrEmpty(_rtn)) ? string.Empty : _seperator) + _action + _rec.wAmt.ToString(ConstantString.STR_AMT_FORMAT) + _amtType;
            }

            return string.IsNullOrEmpty(__prevShiftRemarkStr) ? _rtn : string.IsNullOrEmpty(_rtn) ? __prevShiftRemarkStr : __prevShiftRemarkStr + _seperator + _rtn; ;
        }

        /// <summary>
        /// Copied From Rollex, marked for review
        /// </summary>
        /// <param name="pSeqNo"></param>
        /// <returns></returns>
        private short GetSeqNo(double? pSeqNo) {
            short _rtn = 0;
            short _cnt = 0;
            pSeqNo = pSeqNo ?? 0;

            _cnt = (short)RemarkDataList.Count();

            if (RemarkType == "CAPITAL" && pSeqNo == 0) {
                _rtn = (short)(_cnt + 1);
            } else if (RemarkType == "LEAVE" && pSeqNo == 0) {
                switch (LeaveAction) {
                    case "R": //贖
                        _rtn = (short)(10 + _cnt + 1);
                        break;

                    case "D": //存
                        _rtn = (short)(20 + _cnt + 1);
                        break;

                    case "T": //袋
                        _rtn = (short)(30 + _cnt + 1);
                        break;

                    case "K": //取現
                        _rtn = (short)(40 + _cnt + 1);
                        break;

                    case "TIP": //小費
                        _rtn = (short)(50 + _cnt + 1);
                        break;

                    default:
                        _rtn = (short)(pSeqNo == 0 ? _cnt + 1 : (double)pSeqNo);
                        break;
                }
            } else {
                _rtn = (short)pSeqNo;
            }
            return _rtn;
        }

        private void OnAddRemarkCommand() {
            short _seqNo = 0;
            if (Amount == 0 || (RemarkType == "CAPITAL" && string.IsNullOrEmpty(CapitalType))) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
            } else {
                //auto assign wSeqno if not typed.
                _seqNo = GetSeqNo(SeqNo);
                if (RemarkType == "LEAVE") {
                    switch (LeaveAction) {
                        case "R":
                            _seqNo = 1;
                            break;
                        case "D":
                            _seqNo = 2;
                            break;
                        case "T":
                            _seqNo = 3;
                            break;
                        case "K":
                            _seqNo = 4;
                            break;
                        case "TIP":
                            _seqNo = 5;
                            break;
                        default:
                            _seqNo = 6;
                            break;
                    }
                }

                GetRemark_PLACEResult _data = new GetRemark_PLACEResult {
                    RowID = 0,
                    wCustWinLossTranRID = __custWinLossRID, //will update in parent
                    wRemarkType = RemarkType,
                    wAction = (RemarkType == "CAPITAL" || LeaveAction == null) ? null : LeaveAction,
                    wAmt = Amount,
                    wAmtType = (LeaveType != null && RemarkType == "LEAVE") ? LeaveType
                                : (CapitalType != null && RemarkType == "CAPITAL") ? CapitalType
                                : null,
                    wSeqNo = _seqNo,
                    wInputType = "",
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wDate = null,
                    wIsAddCapital = this.IsAddCapital ? 'Y' : 'N',
                    IsEnableAction = IsActionEnabled
                };
                RemarkDataList.Add(_data);
                //DataList<GetRemark_PLACEResult> _DeleteRemarkDataList = new DataList<GetRemark_PLACEResult>(RemarkDataList.GetChange().Where(s => s.RecordState == "D").ToList());
                //RemarkDataList = new DataList<GetRemark_PLACEResult>(RemarkDataList.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo).ToList());
                RemarkDataList.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo).ToList();

                LeaveAction = null;
                CapitalType = null;
                LeaveType = null;

                Amount = 0;
                SeqNo = 0;
            }

            ReloadRemarkString();
        }

        private void OnDeleteRemarkCommand(object pData) {
            if (pData is GetRemark_PLACEResult)
                RemarkDataList.Remove(pData as GetRemark_PLACEResult);

            ReloadRemarkString();
        }

        private void OnAddCapitalCommand(object pData) {
        }

        private void ReloadRemarkString() {
            RemarkString = RemarkListToString();
            RecordCnt = RemarkDataList.Count();
        }
        private void SetTitleName() {
            switch (RemarkType) {
                case "CAPITAL":
                    TitleName = InputType == "IPAD" ? Lang.global_txtIpadCapitalRemark : Lang.global_txtCapitalRemark;
                    break;
                case "LEAVE":
                    TitleName = InputType == "IPAD" ? Lang.global_txtIpadLeaveRemark : Lang.global_txtLeaveRemark;
                    break;
                default:
                    break;
            }
        }

        /// <summary>
        /// Task #38387 場面app修改ver3_場面管理->客人詳細 增加Ipad本金備註和Ipad離枱備註
        /// </summary>
        private void SetControl() {
            if (InputType == "IPAD") {
                VisTopPanel = Visibility.Collapsed;
                IsActionEnabled = false;
                IsAmtTypeEnabled = false;

                Set_CommandEnable(CommandLst.SaveCommand, false);

            } else {
                VisTopPanel = Visibility.Visible;
                IsActionEnabled = true;
                IsAmtTypeEnabled = true;
                Set_CommandEnable(CommandLst.SaveCommand, true);

            }

        }
        #endregion private functions
    }
}