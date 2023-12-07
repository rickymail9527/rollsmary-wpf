using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class TripDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (UcAgentCdVM != null) {
                UcAgentCdVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<CalendarSelectedMessage>(this, OnSelectionChangedData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthCalendarSelectedMessage>(this, OnMthDataSelectionChanged);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthSchedulerStartTimeChangedMessage>(this, OnStartTimeChanged);

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TripDtlViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;
        public TripDtlViewModel(IMarketingRepository repository) {
            _repository = repository;
            SelectChangedRegisterMessage();
        }


        #region "getters and setters"
        private GetTrip_ByRowIDResult _TripResult;
        public GetTrip_ByRowIDResult TripResult {
            get { return _TripResult; }
            set {
                Set(() => TripResult, ref _TripResult, value);
                if (TripResult != null) {
                    TripResult.PropertyChanged -= TripResult_PropertyChanged;
                    TripResult.PropertyChanged += TripResult_PropertyChanged;
                }
            }
        }

        private void TripResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wStartDateTimeNull":
                case "wEndDateTimeNull":
                    DateTime? _fromDt = TripResult.wStartDateTimeNull;
                    DateTime? _toDt = TripResult.wEndDateTimeNull;
                    if (_fromDt > _toDt) {
                        if (e.PropertyName == "wStartDateTimeNull") {
                            ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckFmDate, ((DateTime)_toDt).ToString(ConstantString.STR_DATE)));
                            TripResult.wStartDateTimeNull = null;
                        } else {
                            ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckToDate, ((DateTime)_fromDt).ToString(ConstantString.STR_DATE)));
                            TripResult.wEndDateTimeNull = null;

                        }
                    }

                    break;
            }

        }

        private ObservableCollection<GetTripDtlLst_ByTripRidResult> _TripDtlLstResult;
        public ObservableCollection<GetTripDtlLst_ByTripRidResult> TripDtlLstResult {
            get { return _TripDtlLstResult; }
            set { Set(() => TripDtlLstResult, ref _TripDtlLstResult, value); }
        }



        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }


        public bool IsEnable {
            get {
                if ((ModelBase)ParamIn == null) {
                    return false;
                }
                return ((ModelBase)ParamIn).bActionType == ActionType.INSERT;
            }
        }

        public bool IsAddNew {
            get {
                if ((ModelBase)ParamIn == null) {
                    return true;
                }
                return ((ModelBase)ParamIn).bActionType == ActionType.INSERT;
            }
        }

        private bool _IsEditGridEnabled;
        public bool IsEditGridEnabled {
            get { return _IsEditGridEnabled; }
            set { Set(() => IsEditGridEnabled, ref _IsEditGridEnabled, value); }
        }

        private string _PreCmmdTitle = Lang.global_txtPreMonth;
        public string PreCmmdTitle { get { return _PreCmmdTitle; } set { Set(() => PreCmmdTitle, ref _PreCmmdTitle, value); } }

        private string _NextCmmdTitle = Lang.global_txtNextMonth;
        public string NextCmmdTitle { get { return _NextCmmdTitle; } set { Set(() => NextCmmdTitle, ref _NextCmmdTitle, value); } }

        private DateTime _StartTime;
        public DateTime StartTime {
            get { return _StartTime; }
            set {
                Set(() => StartTime, ref _StartTime, value);
                if (StartTime != null) {
                    LoadMthScheduleLst();
                }
            }
        }


        private DateTime _WeekStartTime;
        public DateTime WeekStartTime {
            get { return _WeekStartTime; }
            set {
                Set(() => WeekStartTime, ref _WeekStartTime, value);
                if (WeekStartTime != null) {
                    LoadFullWeekScheduleLst();
                    LoadAllWeekScheduleLst();
                }
            }
        }

        private DateTime _CalendarSelectedDate;
        public DateTime CalendarSelectedDate {
            get { return _CalendarSelectedDate; }
            set { Set(() => CalendarSelectedDate, ref _CalendarSelectedDate, value); }
        }

        private DateTime _MthSelecteDate;
        public DateTime MthSelecteDate {
            get { return _MthSelecteDate; }
            set {
                Set(() => MthSelecteDate, ref _MthSelecteDate, value);
                if (MthSelecteDate != null) {
                    LoadDayScheduleLst();
                }
            }
        }

        private bool _IsMonthMode = true;
        public bool IsMonthMode {
            get { return _IsMonthMode; }
            set { Set(() => IsMonthMode, ref _IsMonthMode, value); }
        }

        private bool _IsShowCalender;
        public bool IsShowCalender {
            get { return _IsShowCalender; }
            set { Set(() => IsShowCalender, ref _IsShowCalender, value); }
        }

        private string _TxtWeekDate;
        public string TxtWeekDate { get { return _TxtWeekDate; } set { Set(() => TxtWeekDate, ref _TxtWeekDate, value); } }

        private ObservableCollection<WeekScheduleModel> _AllWeekScheduleLst;
        public ObservableCollection<WeekScheduleModel> AllWeekScheduleLst {
            get { return _AllWeekScheduleLst; }
            set { Set(() => AllWeekScheduleLst, ref _AllWeekScheduleLst, value); }
        }

        private ObservableCollection<GetCalendarInfoList_ByTripRidResult> _MthScheduleLst;
        public ObservableCollection<GetCalendarInfoList_ByTripRidResult> MthScheduleLst {
            get { return _MthScheduleLst; }
            set { Set(() => MthScheduleLst, ref _MthScheduleLst, value); }
        }

        private ObservableCollection<GetCalendarInfoList_ByTripRidResult> _DayScheduleLst;
        public ObservableCollection<GetCalendarInfoList_ByTripRidResult> DayScheduleLst {
            get { return _DayScheduleLst; }
            set { Set(() => DayScheduleLst, ref _DayScheduleLst, value); }
        }

        private ObservableCollection<GetCalendarInfoList_ByTripRidResult> _FullWeekScheduleLst;
        public ObservableCollection<GetCalendarInfoList_ByTripRidResult> FullWeekScheduleLst {
            get { return _FullWeekScheduleLst; }
            set { Set(() => FullWeekScheduleLst, ref _FullWeekScheduleLst, value); }
        }

        private Dictionary<string, List<GetCalendarInfoListResult>> _DicScheduleLst;
        public Dictionary<string, List<GetCalendarInfoListResult>> DicScheduleLst {
            get { return _DicScheduleLst; }
            set { Set(() => DicScheduleLst, ref _DicScheduleLst, value); }
        }

        private bool _IsCalendarFormat;
        public bool IsCalendarFormat {
            get { return _IsCalendarFormat; }
            set { Set(() => IsCalendarFormat, ref _IsCalendarFormat, value); }
        }

        private string _wTitle;
        public string wTitle {
            get { return _wTitle; }
            set { Set(() => wTitle, ref _wTitle, value); }
        }

        #endregion "getters and setters"

        #region ICommand
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _EditGrid;
            }
        }

        private ICommand _NextCommand;
        public ICommand NextCommand {
            get {
                if (_NextCommand == null) {
                    _NextCommand = new RelayCommand(OnNextCommand);
                }
                return _NextCommand;
            }
        }

        private ICommand _PreCommand;
        public ICommand PreCommand {
            get {
                if (_PreCommand == null) {
                    _PreCommand = new RelayCommand(OnPreCommand);
                }
                return _PreCommand;
            }
        }

        private ICommand _ShowCalendarCommand;
        public ICommand ShowCalendarCommand {
            get {
                if (_ShowCalendarCommand == null) {
                    _ShowCalendarCommand = new RelayCommand(OnShowCalendarCommand);
                }
                return _ShowCalendarCommand;
            }
        }

        private ICommand _MthCalCommand;
        public ICommand MthCalCommand {
            get {
                if (_MthCalCommand == null) {
                    _MthCalCommand = new RelayCommand(OnMthCalCommand);
                }
                return _MthCalCommand;
            }
        }

        private ICommand _WeekCalCommand;
        public ICommand WeekCalCommand {
            get {
                if (_WeekCalCommand == null) {
                    _WeekCalCommand = new RelayCommand(OnWeekCalCommand);
                }
                return _WeekCalCommand;
            }
        }
        #endregion

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRIPDTL;
            SetDtlTitleName(Lang.txtTripDtl);
            ModuleTitle = Lang.txtTripDtl;
            base.Set_ViewModel();
        }

        public override void Preload() {
            UcAgentCdVM = new UcAgentViewModel(this.FunctionCd);
            LoadData();
            RaisePropertyChanged("IsEnable");
            RaisePropertyChanged("IsAddNew");
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn) || string.IsNullOrEmpty(TripResult.wTripType) || TripResult.wStatus == '\0' || string.IsNullOrEmpty(TripResult.wTripTitle) || string.IsNullOrEmpty(TripResult.wLocationGrp)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            DateTime? _fromDt = TripResult.wStartDateTimeNull;
            DateTime? _toDt = TripResult.wEndDateTimeNull;
            if (_fromDt == null || _toDt == null) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.global_txtStartDate + "," + Lang.global_txtEndDate);
                return false;
            }

            TripResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion "public function"

        #region "private function"
        private async void LoadData() {
            try {
                IsBusy = true;
                IsBusy2 = true;

                GetByRowIdRt _rt = new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ((ModelBase)ParamIn).bRowID };
                GetTrip_ByRowIDRp _rp = await _repository.GetTrip_ByRowID(_rt);
                if (_rp.msg == "OK") {
                    TripResult = _rp.wLst.FirstOrDefault();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                if (TripResult != null) {
                    UcAgentCdVM.wAgentCodeIn = TripResult.wAgentCodeIn;
                    UcAgentCdVM.wIsEnabled = false;
                    TripResult.RecordState = "U";
                    TripResult.wStartDateTimeNull = TripResult.wStartDateTime;
                    TripResult.wEndDateTimeNull = TripResult.wEndDateTime;
                } else {
                    TripResult = new GetTrip_ByRowIDResult() {
                        RowID = -1,
                        wTripTitle = "",
                        wRemark = "",
                        wType = "BOOKING", //2017-09-23 新增trip的時候都算預約，在接觸的時候沒有預約就算WALKIN 
                        wTripType = "GAMING",
                        wStatus = 'O',
                        wCreateDateTime = DateTime.UtcNow.AddHours(8),
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wUpdBy = LoginInfo.wUserRid ?? 0,
                        RecordState = "I"
                    };
                }
                IsBusy = false;

                //Dtl
                //GetTripDtlLst_ByTripRidRt _dtlRt = new GetTripDtlLst_ByTripRidRt() { pTripRid = TripResult.RowID };
                //GetTripDtlLst_ByTripRidRp _dtlRp = await _repository.GetTripDtlLst_ByTripRid(_dtlRt);
                //if (_dtlRp.msg == "OK") {
                //    TripDtlLstResult = new ObservableCollection<GetTripDtlLst_ByTripRidResult>(_dtlRp.wLst);

                //} else {
                //    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _dtlRp.msg);
                //}
                StartTime = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
                WeekStartTime = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
                CalendarSelectedDate = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
                MthSelecteDate = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
            } finally {
                IsBusy = false;
                IsBusy2 = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                List<GetTrip_ByRowIDResult> _list = new List<GetTrip_ByRowIDResult>();
                TripResult.wUpdBy = this.UpdateUserRid ?? 0;
                _list.Add(TripResult);
                SetProcessTripRt _rt = new SetProcessTripRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pTripData = _list.ToArray(),
                    pTripDtlListData = (new List<GetTripDtlLst_ByTripRidResult>()).ToArray()

                };
                SetBaseRp _rtn = await _repository.SetProcessTrip(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    if (ParamIn != null && ParamIn.bFunctionCd == "PLACE_TRIPDTL") {
                        PopupClose(true);
                    } else {
                        Run_CloseCommand();
                    }
                } else {
                    string _msg = _rtn.msg;
                    if (_rtn.ErrCode == 100001) {
                        _msg = Lang.msgErrorTripConflict;
                    }
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            ModelBase _param = new ModelBase() { bRowID = ((GetTripDtlLst_ByTripRidResult)pRecord).RowID, bActionType = ActionType.UPDATE, bPageActionType = "U" };
            Check_ActionCodeProcess("UPDATE", _param, "TRIPDTLRELATE");
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            Messenger.Default.Register<PopupReturnMessage>(this, "TRIPDTLRELATE", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, "TRIPDTLRELATE");
                if (m.pResult == PopupResultType.Success) {
                    LoadData();
                }
            });
            CreatePopup(typeof(TripDtlRelateView).Module.Name, typeof(TripDtlRelateView).FullName, "TRIPDTLRELATE", pParam, true, ActionType.UPDATE);


        }

        private void OnNextCommand() {
            if (StartTime == null) {
                return;
            }

            if (IsMonthMode) {
                DateTime dt = StartTime.AddMonths(1);
                StartTime = dt;
            } else {
                DateTime _weekBegin = WeekStartTime.AddDays(-Convert.ToInt32(WeekStartTime.DayOfWeek));
                DateTime dt = _weekBegin.AddDays(7);
                WeekStartTime = dt;
                TxtWeekDate = dt.ToString("D") + " - " + dt.AddDays(6).ToString("D");
            }
        }

        private void OnPreCommand() {
            if (StartTime == null) {
                return;
            }
            if (IsMonthMode) {
                DateTime dt = StartTime.AddMonths(-1);
                StartTime = dt;
            } else {
                DateTime _weekBegin = WeekStartTime.AddDays(-Convert.ToInt32(WeekStartTime.DayOfWeek));
                DateTime dt = _weekBegin.AddDays(-7);
                WeekStartTime = dt;
                TxtWeekDate = dt.ToString("D") + " - " + dt.AddDays(6).ToString("D");
            }

        }

        private void SelectChangedRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<CalendarSelectedMessage>(this, OnSelectionChangedData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<CalendarSelectedMessage>(this, OnSelectionChangedData);

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthCalendarSelectedMessage>(this, OnMthDataSelectionChanged);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<MthCalendarSelectedMessage>(this, OnMthDataSelectionChanged);

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthSchedulerStartTimeChangedMessage>(this, OnStartTimeChanged);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<MthSchedulerStartTimeChangedMessage>(this, OnStartTimeChanged);
        }

        private void OnSelectionChangedData(object param) {
            if (param != null && param is CalendarSelectedMessage) {
                CalendarSelectedMessage _message = (CalendarSelectedMessage)param;
                CalendarSelectedDate = _message.pDateTime;
                OnCalendar_SelectedDateChangedCommand();
            }
        }

        private void OnMthDataSelectionChanged(object param) {
            if (param != null && param is MthCalendarSelectedMessage) {
                MthCalendarSelectedMessage _message = (MthCalendarSelectedMessage)param;
                DateTime _dt = _message.pDateTime;
                StartTime = _dt;
                IsCalendarFormat = _message.pIsCalendarFormat;
            }
        }

        private void OnStartTimeChanged(object param) {
            if (param != null && param is MthSchedulerStartTimeChangedMessage) {
                MthSelecteDate = ((MthSchedulerStartTimeChangedMessage)param).pStartTime;
            }
        }

        private void OnCalendar_SelectedDateChangedCommand() {
            DateTime _start = new DateTime();
            DateTime _end = new DateTime();
            Utils.GetCalendarWeekDate(CalendarSelectedDate, ref _start, ref _end);
            TxtWeekDate = _start.ToString("D") + " - " + _end.ToString("D");
            WeekStartTime = _start;
            IsShowCalender = false;
        }

        private void OnShowCalendarCommand() {
            IsShowCalender = true;
        }

        private void OnMthCalCommand() {
            IsMonthMode = true;

            PreCmmdTitle = Lang.global_txtPreMonth;
            NextCmmdTitle = Lang.global_txtNextMonth;

        }
        private void OnWeekCalCommand() {
            IsMonthMode = false;

            PreCmmdTitle = Lang.global_txtPreWeek;
            NextCmmdTitle = Lang.global_txtNextWeek;

            DateTime _start = new DateTime();
            DateTime _end = new DateTime();
            Utils.GetCalendarWeekDate(CalendarSelectedDate, ref _start, ref _end);

            if (string.IsNullOrEmpty(TxtWeekDate)) {
                TxtWeekDate = _start.ToString("D") + " - " + _end.ToString("D");
            }
            WeekStartTime = _start;
        }

        private async Task<ObservableCollection<GetCalendarInfoList_ByTripRidResult>> LoadCalanderInfo(DateTime pFromDate, DateTime pToDate) {
            ObservableCollection<GetCalendarInfoList_ByTripRidResult> _list = new ObservableCollection<GetCalendarInfoList_ByTripRidResult>();

            try {
                GetCalendarInfoList_ByTripRidRt _rt = new GetCalendarInfoList_ByTripRidRt() {
                    pTripRid = (ParamIn == null) ? -1 : ((ModelBase)ParamIn).bRowID,
                    pFromDate = pFromDate,
                    pToDate = pToDate
                };
                GetCalendarInfoList_ByTripRidRp _rtn = await _repository.GetCalendarInfoList_ByTripRid(_rt);
                if (_rtn.msg == "OK") {
                    _list = new ObservableCollection<GetCalendarInfoList_ByTripRidResult>(_rtn.wLst);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rtn.msg);
                }
            } catch (Exception ex) {
                throw ex;
            }

            return _list;

        }

        private async void LoadMthScheduleLst() {
            DateTime _dateBegin = new DateTime();
            DateTime _dateEnd = new DateTime();
            if (IsCalendarFormat) {
                Utils.GetCalendarDate(StartTime, ref _dateBegin, ref _dateEnd);
            } else {
                _dateBegin = StartTime;
                _dateEnd = StartTime.AddDays(34);
                MthSchedulerStartTimeChangedMessage _message = new MthSchedulerStartTimeChangedMessage() { pStartTime = StartTime };
                GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
            }
            IsCalendarFormat = false;
            MthScheduleLst = await LoadCalanderInfo(_dateBegin, _dateEnd);
        }

        private async void LoadDayScheduleLst() {
            DayScheduleLst = await LoadCalanderInfo(MthSelecteDate, MthSelecteDate);
        }

        private async void LoadFullWeekScheduleLst() {
            DateTime _dateBegin = new DateTime();
            DateTime _dateEnd = new DateTime();
            Utils.GetCalendarWeekDate(WeekStartTime, ref _dateBegin, ref _dateEnd);

            FullWeekScheduleLst = await LoadCalanderInfo(_dateBegin, _dateEnd);
        }

        private async void LoadAllWeekScheduleLst() {
            DateTime _dateBegin = new DateTime();
            DateTime _dateEnd = new DateTime();
            Utils.GetCalendarWeekDate(WeekStartTime, ref _dateBegin, ref _dateEnd);

            wTitle = _dateBegin.ToString("D") + " - " + _dateEnd.ToString("M");

            List<WeekScheduleModel> _modelList = new List<WeekScheduleModel>();
            for (int i = 0; i < 7; i++) {
                DateTime _dt = _dateBegin.AddDays(i);
                WeekScheduleModel _model = new WeekScheduleModel();
                _model.UcDaySumScheduleVM = new UcDaySumScheduleViewModel();
                _model.UcDaySumScheduleVM.Date = _dt;
                _modelList.Add(_model);
            }

            ObservableCollection<GetCalendarInfoList_ByTripRidResult> _rp = await LoadCalanderInfo(_dateBegin, _dateEnd);
            if (_rp.Count() > 0) {
                List<GetCalendarInfoListResult> ScheduleLst = new List<GetCalendarInfoListResult>();
                foreach (GetCalendarInfoList_ByTripRidResult item in _rp) {
                    GetCalendarInfoListResult _result = new GetCalendarInfoListResult() {
                        RowID = item.RowID,
                        wAgentCodeIn = item.wAgentCodeIn,
                        wDate = item.wDate,
                        wEndTime = item.wEndTime,
                        wLocation = item.wLocation,
                        wReferRid = item.wReferRid,
                        wRemark = item.wRemark,
                        wStartTime = item.wStartTime,
                        wTitle = item.wTitle,
                        wType = item.wType,
                        wUpdby = item.wUpdby,
                        wUpdDt = item.wUpdDt
                    };
                    ScheduleLst.Add(_result);
                }
                List<GetCalendarInfoList_ByTripRidResult> _list = _rp.Where(r => r.wStartTime.ToShortDateString() != r.wEndTime.ToShortDateString()).ToList();

                foreach (GetCalendarInfoList_ByTripRidResult item in _list) {
                    int _count = (item.wEndTime - item.wStartTime).Days;
                    DateTime _dt = item.wStartTime;
                    for (int i = 1; i <= _count; i++) {
                        GetCalendarInfoListResult _result = new GetCalendarInfoListResult() {
                            RowID = item.RowID,
                            wAgentCodeIn = item.wAgentCodeIn,
                            wDate = item.wDate,
                            wEndTime = item.wEndTime,
                            wLocation = item.wLocation,
                            wReferRid = item.wReferRid,
                            wRemark = item.wRemark,
                            wStartTime = _dt.AddDays(i),
                            wTitle = item.wTitle,
                            wType = item.wType,
                            wUpdby = item.wUpdby,
                            wUpdDt = item.wUpdDt
                        };
                        ScheduleLst.Add(_result);
                    }
                }
                List<string> dtList = ScheduleLst.GroupBy(g => g.wStartTime).Select(s => s.Key.ToShortDateString()).ToList();
                DicScheduleLst = new Dictionary<string, List<GetCalendarInfoListResult>>();
                foreach (string item in dtList.OrderBy(o => o).Distinct().ToList()) {
                    if (DicScheduleLst.ContainsKey(item)) {
                        DicScheduleLst[item].AddRange(ScheduleLst.Where(s => s.wStartTime.ToShortDateString() == item).ToList());
                    } else {
                        DicScheduleLst.Add(item, ScheduleLst.Where(s => s.wStartTime.ToShortDateString() == item).ToList());
                    }
                }

                foreach (var item in DicScheduleLst) {
                    List<GetCalendarInfoListResult> _dataList = item.Value;
                    DateTime dt = _dataList.Select(s => s.wStartTime).FirstOrDefault();
                    WeekScheduleModel _model = _modelList.Where(r => r.UcDaySumScheduleVM.Date.ToShortDateString() == dt.ToShortDateString()).FirstOrDefault();
                    if (_model != null) {
                        _model.UcDaySumScheduleVM.Count = _dataList.Count;
                        _model.UcDaySumScheduleVM.ScheduleLst = new ObservableCollection<GetCalendarInfoListResult>(_dataList);
                        _model.UcDaySumScheduleVM.IsShowEditButton = false;
                    }
                }
            }
            AllWeekScheduleLst = new ObservableCollection<WeekScheduleModel>(_modelList);
        }

        #endregion "private function"


    }
}
