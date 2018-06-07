using DevExpress.Xpf.Scheduler;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Media.Imaging;

namespace RollsMary.Base.ViewModel.UserControls.CRMDashboard {
    public class UCMDAgentTripListViewModel : ViewModelBase {
        public override void Cleanup() {

            if (__UcMDMonthScheduleVM != null) {
                __UcMDMonthScheduleVM.Cleanup();
            }

            if (__ucAgentCdVM != null) {
                __ucAgentCdVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<UcMDMonthScheduleStartTimeChangedMessage>(this, OnStartTimeChanged);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<UcMDMonthScheduleSingleDateSelectedMessage>(this, OnSingleDateChanged);

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UCMDAgentTripListViewModel>(TypeKey);
        }
        private Service.BaseRepository __repository = new Service.BaseRepository();

        public UCMDAgentTripListViewModel() {
            RegisterMessage();
            //LoadData();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCMDAGENTTRIPLIST;
            ModuleTitle = "";
            TitleName = Lang.txtMDAgentTripList;
            UcAgentCdVM = new UcAgentViewModel(this.FunctionCd);
            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Preload();
        }

        #region commands
        private RelayCommand<object> __ShowMDBossCommand;

        public RelayCommand<object> ShowMDBossCommand {
            get {
                if (__ShowMDBossCommand == null) {
                    __ShowMDBossCommand = new RelayCommand<object>((param) => OnShowMDBossCommand(param));
                }
                return __ShowMDBossCommand;
            }
        }

        private RelayCommand _SearchLstCommand = null;
        public RelayCommand SearchLstCommand {
            get {
                if (_SearchLstCommand == null) {
                    _SearchLstCommand = new RelayCommand(
                       () => this.onSearchTripListCommand(),
                      () => true);
                }
                return _SearchLstCommand;
            }
        }

        private RelayCommand _PreMonthCommand = null;
        public RelayCommand PreMonthCommand {
            get {
                if (_PreMonthCommand == null) {
                    _PreMonthCommand = new RelayCommand(
                         () => this.onPreMonthCommand(),
                      () => true
                        );
                }
                return _PreMonthCommand;

            }
        }

        private RelayCommand _NextMonthCommand = null;
        public RelayCommand NextMonthCommand {
            get {
                if (_NextMonthCommand == null) {
                    _NextMonthCommand = new RelayCommand(
                         () => this.onNextMonthCommand(),
                      () => true
                        );
                }
                return _NextMonthCommand;
            }
        }


        private RelayCommand _GoToTodayCommand = null;
        public RelayCommand GoToTodayCommand {
            get {
                if (_GoToTodayCommand == null) {
                    _GoToTodayCommand = new RelayCommand(
                         () => this.onGoToTodayCommand(),
                      () => true
                        );
                }
                return _GoToTodayCommand;
            }
        }

        private RelayCommand _ShowSelectDateCommand = null;
        public RelayCommand ShowSelectDateCommand {
            get {
                if (_ShowSelectDateCommand == null) {
                    _ShowSelectDateCommand = new RelayCommand(
                       () => this.onShowSelectDateCommand(),
                    () => true
                      );
                }
                return _ShowSelectDateCommand;
            }
        }

        private RelayCommand<object> __ShowSubAgentTripCommand;
        public RelayCommand<object> ShowSubAgentTripCommand {
            get {
                if (__ShowSubAgentTripCommand == null) {
                    __ShowSubAgentTripCommand = new RelayCommand<object>((param) => OnShowSubAgentTrip(param));
                }
                return __ShowSubAgentTripCommand;
            }
        }
        #endregion commands

        #region "getter and setter"

        private DateTime __loadDateTime;
        public DateTime LoadDateTime {
            get { return __loadDateTime; }
            set { Set(() => LoadDateTime, ref __loadDateTime, value); }
        }

        private UcMDMonthScheduleViewModel __UcMDMonthScheduleVM;
        public UcMDMonthScheduleViewModel UcMDMonthScheduleVM {
            get {
                if (__UcMDMonthScheduleVM == null) {
                    __UcMDMonthScheduleVM = new UcMDMonthScheduleViewModel() {
                        BaseParentTypeKey = this.BaseParentTypeKey
                    };
                }
                return __UcMDMonthScheduleVM;

            }
        }

        private List<MDAgentTripDataList_Month_MDDModel> _MDAgentTripDataList;
        public List<MDAgentTripDataList_Month_MDDModel> MDAgentTripDataList {
            get { return _MDAgentTripDataList; }
            set { Set(() => MDAgentTripDataList, ref _MDAgentTripDataList, value); }
        }

        private DateTime _PreSelectedDate = new DateTime();
        private DateTime _SelectedDate = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
        public DateTime SelectedDate {
            get { return _SelectedDate; }
            set {
                _PreSelectedDate = _SelectedDate;
                Set(() => SelectedDate, ref _SelectedDate, value);
                IsShowSelectDate = false;
                if (_PreSelectedDate != SelectedDate) {
                    LoadData();
                }

            }
        }

        public string BaseParentTypeKey { get; set; }

        private bool _IsShowSelectDate = false;
        public bool IsShowSelectDate {
            get { return _IsShowSelectDate; }
            set {
                Set(() => IsShowSelectDate, ref _IsShowSelectDate, value);
                if (IsShowSelectDate) {
                    if (UcMDMonthScheduleVM != null) {
                        UcMDMonthScheduleVM.SelectionColor = "#FFFFFF";

                    }
                }
            }
        }

        private bool _IsFrmCalendar = true;
        public bool IsFrmCalendar {
            get { return _IsFrmCalendar; }
            set { Set(() => IsFrmCalendar, ref _IsFrmCalendar, value); }
        }


        private string _AgentCodeIn;
        public string AgentCodeIn {
            get { return _AgentCodeIn; }
            set { Set(() => AgentCodeIn, ref _AgentCodeIn, value); }
        }

        private string _TripTypeKey;
        public string TripTypeKey {
            get { return _TripTypeKey; }
            set { Set(() => TripTypeKey, ref _TripTypeKey, value); }
        }

        private string _TripType;
        public string TripType {
            get { return _TripType; }
            set { Set(() => TripType, ref _TripType, value); }
        }

        private bool __IsAgBusy;
        public bool IsAgBusy {
            get { return __IsAgBusy; }
            set { Set(() => IsAgBusy, ref __IsAgBusy, value); }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        public RelayCommand _VisSearchPanelCommand = null;
        public RelayCommand VisSearchPanelCommand {
            get {
                if (_VisSearchPanelCommand == null) {
                    _VisSearchPanelCommand = new RelayCommand(
                       () => this.onVisSearchPanelCommand(),
                      () => true);
                }
                return _VisSearchPanelCommand;
            }
        }

        private Visibility __visSearchPanel = Visibility.Collapsed;
        public Visibility VisSearchPanel { get { return __visSearchPanel; } set { Set(() => VisSearchPanel, ref __visSearchPanel, value); } }

        private Visibility __visTitle = Visibility.Collapsed;
        public Visibility VisTitle { get { return __visTitle; } set { Set(() => VisTitle, ref __visTitle, value); } }

        private SearchPanelV2ViewModel __spV2;
        public SearchPanelV2ViewModel SearchPanelVM {
            get {
                if (__spV2 == null) {
                    __spV2 = new SearchPanelV2ViewModel(this.FunctionCd);
                }
                return __spV2;
            }
        }

        //客戶跟進及追蹤的頂端的年月
        private string __YearMth;
        public string YearMth { get { return __YearMth; } set { Set(() => YearMth, ref __YearMth, value); } }


        private string __role;
        public string Role {
            get { return __role; }
            set { Set(() => Role, ref __role, value); }
        }

        private long __teamRID;
        public long TeamRID {
            get { return __teamRID; }
            set { Set(() => TeamRID, ref __teamRID, value); }
        }



        private string __SelectFilterDataStr = "";
        public string SelectFilterDataStr { get { return __SelectFilterDataStr; } set { Set(() => SelectFilterDataStr, ref __SelectFilterDataStr, value); } }


        #endregion
        private void onSearchTripListCommand() {
            if (UcMDMonthScheduleVM != null) {
                UcMDMonthScheduleVM.SelectionColor = "#FFFFFF";

            }
            LoadData();
        }

        private void onPreMonthCommand() {
            if (UcMDMonthScheduleVM != null) {
                UcMDMonthScheduleVM.SelectionColor = "#FFFFFF";


            }
            SelectedDate = SelectedDate.AddMonths(-1);
            // LoadData();
        }

        private void onNextMonthCommand() {
            if (UcMDMonthScheduleVM != null) {
                UcMDMonthScheduleVM.SelectionColor = "#FFFFFF";

            }
            SelectedDate = SelectedDate.AddMonths(1);
            //LoadData();
        }

        private void onGoToTodayCommand() {
            if (UcMDMonthScheduleVM != null) {
                UcMDMonthScheduleVM.SelectionColor = "#FFFFFF";

            }
            SelectedDate = DateTime.UtcNow.AddHours(8);
        }


        private void LoadData() {
            GetSchedulerList();

            string _yearMth = (SelectedDate == null ? string.Empty : SelectedDate.ToString("yyyyMM"));
            LoadAgentTripList(_yearMth, null);
            //List<ScheduleModel> _list = GetSchedulerDemoDbList();
            //UcMDMonthScheduleVM.StartTime = SelectedDate;
            //UcMDMonthScheduleVM.ScheduleLst = new System.Collections.ObjectModel.ObservableCollection<ScheduleModel>(_list);
        }

        private void onShowSelectDateCommand() {
            IsShowSelectDate = !IsShowSelectDate;
        }

        private static List<ScheduleModel> GetSchedulerDemoDbList() {
            List<ScheduleModel> _list = new List<ScheduleModel>();
            _list.Add(new ScheduleModel() {
                RowID = 1,
                wStartTime = new DateTime(2017, 10, 15),
                wEndTime = new DateTime(2017, 10, 15),
                wLabel = AppointmentLabel.Empty,
                wStatus = "H",
                wTitle = "2人"
            });
            _list.Add(new ScheduleModel() {
                RowID = 2,
                wStartTime = new DateTime(2017, 10, 16),
                wEndTime = new DateTime(2017, 10, 16),
                wLabel = AppointmentLabel.Empty,
                wStatus = "L",
                wTitle = "2人"
            });
            _list.Add(new ScheduleModel() {
                RowID = 20,
                wStartTime = new DateTime(2017, 10, 16),
                wEndTime = new DateTime(2017, 10, 16),
                wLabel = AppointmentLabel.Empty,
                wStatus = "N",
                wTitle = "1人"
            });
            _list.Add(new ScheduleModel() {
                RowID = 3,
                wStartTime = new DateTime(2017, 10, 17),
                wEndTime = new DateTime(2017, 10, 17),
                wLabel = AppointmentLabel.Empty,
                wStatus = "N",
                wTitle = "2人"
            });
            _list.Add(new ScheduleModel() {
                RowID = 4,
                wStartTime = new DateTime(2017, 10, 19),
                wEndTime = new DateTime(2017, 10, 19),
                wLabel = AppointmentLabel.Empty,
                wStatus = "L",
                wTitle = "3人"
            });
            return _list;
        }


        private async void GetSchedulerList() {
            try {
                DateTime _dateBegin = new DateTime();
                DateTime _dateEnd = new DateTime();
                //改為Load當月的,因為與右邊的Data不一致會引起誤會 2017.12.13
                _dateBegin = new DateTime(SelectedDate.Year, SelectedDate.Month, 1);
                _dateEnd = _dateBegin.AddMonths(1).AddDays(-1);
                if (IsFrmCalendar) {
                    // Utils.GetCalendarDate(SelectedDate, ref _dateBegin, ref _dateEnd);
                    SysInfo.UcMDMthSchdleCurrMth = SelectedDate;
                    UcMDMonthScheduleVM.IsFrmCalendar = true;
                    UcMDMonthScheduleVM.StartTime = _dateBegin;
                }
                //else {
                //    //_dateBegin = UcMDMonthScheduleVM.StartTime;
                //    //_dateEnd = _dateBegin.AddDays(34);
                //    //_dateBegin = new DateTime(SelectedDate.Year, SelectedDate.Month, 1);
                //    //_dateEnd = _dateBegin.AddMonths(1).AddDays(-1);
                //}

                GetMDAgentTripList_MonthSchedule_MDDRt _rt = new GetMDAgentTripList_MonthSchedule_MDDRt() {
                    //pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    //pTripType = TripType,
                    pFromDate = _dateBegin,
                    pToDate = _dateEnd,
                    pCompNo = LoginInfo.wCompNo,
                    pLineGrp = LoginInfo.wLineGrp,
                    pUsrRid = LoginInfo.wUserRid,
                    pConditionYearMth = YearMth,
                    pSearchXML = SearchPanelVM.GetSearchXML(),
                    pRole = Role,
                    pTeamRID = TeamRID
                };
                IsBusy = true;
                GetMDAgentTripList_MonthSchedule_MDDRp _rp = await __repository.GetMDAgentTripList_MonthSchedule_MDD(_rt);
                if (_rp.msg == "OK") {
                    List<ScheduleModel> _list = (from o in _rp.wLst
                                                 where o.wDate != null
                                                 select new ScheduleModel {
                                                     wStartTime = o.wDate.Value,
                                                     wEndTime = o.wDate.Value,
                                                     wTitle = o.wAgentCnt == null ? string.Empty : string.Format("{0}{1}", o.wAgentCnt.ToString(), Lang.txtPerson),
                                                     wStatus = o.wReason
                                                 }).ToList();

                    UcMDMonthScheduleVM.ScheduleLst = new System.Collections.ObjectModel.ObservableCollection<ScheduleModel>(_list);

                    LoadDateTime = DateTime.UtcNow.AddHours(8);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                UcMDMonthScheduleVM.IsFrmCalendar = false;
                IsFrmCalendar = true;
                IsBusy = false;


            }

        }

        private void RegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<UcMDMonthScheduleStartTimeChangedMessage>(this, OnStartTimeChanged);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<UcMDMonthScheduleStartTimeChangedMessage>(this, OnStartTimeChanged);

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<UcMDMonthScheduleSingleDateSelectedMessage>(this, OnSingleDateChanged);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<UcMDMonthScheduleSingleDateSelectedMessage>(this, OnSingleDateChanged);
        }

        private void OnStartTimeChanged(UcMDMonthScheduleStartTimeChangedMessage message) {
            if (message != null) {
                IsFrmCalendar = false;
                if (message.pIsSelectedDateChaged) {
                    SelectedDate = message.pStartTime;
                } else {
                    LoadData();
                }

            }
        }

        private Guid __MDAgentTripLastLoadGripMsgGuid = new Guid();
        private void OnSingleDateChanged(UcMDMonthScheduleSingleDateSelectedMessage message) {
            if (message != null && this.BaseParentTypeKey == message.pBaseParentTypeKey) {
                __MDAgentTripLastLoadGripMsgGuid = message.pGuid;
                LoadAgentTripList(string.Empty, message.pCurrDate);

            }
        }

        public async void LoadAgentTripList(string yearMth, DateTime? currDate) {
            //String _yearMth = String.Empty;
            //if (!IsSingleDateSelected) {
            //    _yearMth = (SelectedDate == null ? string.Empty : SelectedDate.ToString("yyyyMM"));
            //}

            // RollsMary.Share.Global.Func.AddPLogStr("LoadAgentTripList Start " + SelectFilterDataStr);

            GetMDAgentTripList_Month_MDDRt _rt = new GetMDAgentTripList_Month_MDDRt() {
                //pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                //pTripType = TripTypeKey,
                pYearMth = yearMth,
                pCurrDate = currDate,
                pCompNo = LoginInfo.wCompNo,
                pLineGrp = LoginInfo.wLineGrp,
                pUsrRid = LoginInfo.wUserRid,
                pConditionYearMth = YearMth,
                pSearchXML = SearchPanelVM.GetSearchXML(),
                pRole = Role,
                pTeamRID = TeamRID
            };
            try {
                IsAgBusy = true;
                GetMDAgentTripList_Month_MDDRp _rp = await __repository.GetMDAgentTripList_Month_MDD(_rt);
                if (_rp.msg == "OK") {
                    List<MDAgentTripDataList_Month_MDDModel> _tripDataLst = new List<MDAgentTripDataList_Month_MDDModel>();
                    List<MDAgentTripSubDtlList_Month_MDDModel> _dtlLst = new List<MDAgentTripSubDtlList_Month_MDDModel>();
                    GetMDAgentTripDtlList_Month_MDDRt _dtlRt = new GetMDAgentTripDtlList_Month_MDDRt();
                    if (_rp.wRecordCount > 0) {

                        List<string> _agentLst = _rp.wLst.GroupBy(g => g.wAgentCodeIn).Select(s => s.Key).ToList();

                        List<MDAgentTripDataList_Month_MDDModel> _tempTripDataLst = (from o in _rp.wLst
                                                                                     select new MDAgentTripDataList_Month_MDDModel {
                                                                                         RowID = o.RowID ?? 0,
                                                                                         wAgentCodeIn = o.wAgentCodeIn,
                                                                                         wAgentCode_Display = o.wAgentCode_Display,
                                                                                         wCName = o.wCName,
                                                                                         wTripTitle = o.wTripTitle,
                                                                                         wTripDateStr = o.wTripDateStr,
                                                                                         wTripType = o.wTripType,
                                                                                         wReason = o.wReason,
                                                                                         wReasonStr = o.wReasonStr,
                                                                                         wTripDateStrForDtl = o.wTripDateStrForDtl,
                                                                                         wMDBossCName = o.wMDBossCName,
                                                                                         wMDBossNickName = !string.IsNullOrEmpty(o.wMDBossNickName) ? "(" + o.wMDBossNickName + ")" : "",
                                                                                         wHasMDBoss = !string.IsNullOrEmpty(o.wMDBossCName) ? "Y" : "N",
                                                                                         //wHasMDBoss = "Y",
                                                                                         wPhotoStrokeColor = !string.IsNullOrEmpty(o.wMDBossCName) ? "#682626" : "Transparent",
                                                                                         wMDFontColor = !string.IsNullOrEmpty(o.wMDBossCName) ? "#682626" : "#c4c4c4",
                                                                                         wNickName = o.wNickName


                                                                                     }).ToList();
                        foreach (string agentCodeIn in _agentLst) {
                            _tempTripDataLst = GetTripLstStr(_tempTripDataLst, agentCodeIn);
                        }

                        _tripDataLst = (from o in _tempTripDataLst
                                        group o by new {
                                            o.wAgentCodeIn,
                                            o.wAgentCode_Display,
                                            o.wCName,
                                            o.wTripTitleLstStr,
                                            o.wTripTypeLstStr,
                                            o.wTripDateStrForDtlLstStr,
                                            o.wTripDateLstStr,
                                            o.wTripRIDLst,
                                            o.wNickName,
                                            o.wHasMDBoss,
                                            o.wMDBossCName,
                                            o.wMDBossNickName,
                                            o.wMDBossPhotoImage,
                                            o.wMDFontColor,
                                            o.wPhotoStrokeColor
                                        } into g
                                        select new MDAgentTripDataList_Month_MDDModel {
                                            wAgentCodeIn = g.Key.wAgentCodeIn,
                                            wAgentCode_Display = g.Key.wAgentCode_Display,
                                            wCName = g.Key.wCName,
                                            wTripTitleLstStr = g.Key.wTripTitleLstStr,
                                            wTripTypeLstStr = g.Key.wTripTypeLstStr,
                                            wTripDateStrForDtlLstStr = g.Key.wTripDateStrForDtlLstStr,
                                            wTripDateLstStr = g.Key.wTripDateLstStr,
                                            wTripRIDLst = g.Key.wTripRIDLst,
                                            wNickName = g.Key.wNickName,
                                            wHasMDBoss = g.Key.wHasMDBoss,
                                            wMDBossCName = g.Key.wMDBossCName,
                                            wMDBossNickName = g.Key.wMDBossNickName,
                                            wMDFontColor = g.Key.wMDFontColor,
                                            wPhotoStrokeColor = g.Key.wPhotoStrokeColor,
                                            wMDBossPhotoImage = g.Key.wMDBossPhotoImage,
                                        }).ToList();

                        if (_tripDataLst.Count > 0) {
                            List<GetDocumentLstByRefRIDResult> _refRIdLst = (from o in _tripDataLst
                                                                             where !string.IsNullOrEmpty(o.wAgentCodeIn)
                                                                             group o by o.wAgentCodeIn into g
                                                                             select new GetDocumentLstByRefRIDResult {
                                                                                 wRefRID = long.Parse(g.Key)
                                                                             }).ToList();


                            GetDocumentLstByRefRIDRp _photoRp = new GetDocumentLstByRefRIDRp();
                            _photoRp = await __repository.GetDocumentLstByRefRID(new GetDocumentLstByRefRIDRt() {
                                pRefRIDLst = _refRIdLst.ToArray(),
                                pCategory = "AGENT",
                                pType = "PHOTO"
                            });

                            if (_photoRp.wLst != null && _photoRp.wRecordCount > 0) {
                                List<GetDocumentLstByRefRIDResult> _photoLst = _photoRp.wLst.ToList();
                                foreach (MDAgentTripDataList_Month_MDDModel item in _tripDataLst.Where(r => !string.IsNullOrEmpty(r.wAgentCodeIn)).ToList()) {
                                    Binary bin = _photoLst.Where(r => r.wRefRID == long.Parse(item.wAgentCodeIn)).OrderByDescending(o => o.wUpdDt).Select(s => s.wFileData).FirstOrDefault();
                                    if (bin != null) {
                                        BitmapImage wPhoto = GetPhoto(bin.ToArray());
                                        item.wPhoto = wPhoto;
                                    } else {

                                        var defaultImage = new System.Windows.Controls.Image {
                                            Source = new BitmapImage(
                                                    new Uri(
                                                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
                                        };

                                        item.wPhoto = defaultImage.Source as BitmapImage;
                                    }




                                }
                            }

                            List<GetMDAgentTripList_Month_MDDResult> _rowIDLst = (from o in _tempTripDataLst
                                                                                  where o.RowID != 0
                                                                                  group o by o.RowID into g
                                                                                  select new GetMDAgentTripList_Month_MDDResult() {
                                                                                      RowID = g.Key
                                                                                  }).ToList();
                            _dtlRt = new GetMDAgentTripDtlList_Month_MDDRt() {
                                pLst = _rowIDLst.ToArray(),
                                //pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                                pYearMth = yearMth,
                                pCurrDate = currDate,
                                pCompNo = LoginInfo.wCompNo,
                                pLineGrp = LoginInfo.wLineGrp,
                                pUsrRid = LoginInfo.wUserRid,
                                pConditionYearMth = YearMth,
                                pSearchXML = SearchPanelVM.GetSearchXML(),
                                pRole = Role,
                                pTeamRID = TeamRID
                            };

                            GetMDAgentTripDtlList_Month_MDDRp _dtlRp = await __repository.GetMDAgentTripDtlList_Month_MDD(_dtlRt);
                            if (_dtlRp.msg == "OK") {
                                if (_dtlRp.wLst != null && _dtlRp.wLst.Count() > 0) {
                                    _dtlLst = (from o in _dtlRp.wLst
                                               where o.wDateTime != null
                                               select new MDAgentTripSubDtlList_Month_MDDModel() {
                                                   wTripRid = o.wTripRid ?? 0,
                                                   wStartDateTime = o.wDateTime.Value,
                                                   wLocation = o.wLocation,
                                                   wTableType = o.wTableType,
                                                   wTitle1 = o.wTitle1,
                                                   wTitle2 = o.wTitle2,
                                                   wTitle3 = o.wTitle3,
                                                   wAgentCodeIn = o.wAgentCodeIn
                                               }).ToList();
                                }

                            }

                        }

                        foreach (MDAgentTripDataList_Month_MDDModel dataItem in _tripDataLst) {
                            List<string> _reason = _tempTripDataLst.Where(r => r.wAgentCodeIn == dataItem.wAgentCodeIn).Select(s => s.wReason).ToList();
                            if (_reason.Where(r => r.Contains("H")).Count() > 0) {
                                dataItem.VisReason_H = true;
                            }
                            if (_reason.Where(r => r.Contains("L")).Count() > 0) {
                                dataItem.VisReason_L = true;
                            }
                            if (_reason.Where(r => r.Contains("N")).Count() > 0) {
                                dataItem.VisReason_N = true;
                            }

                            dataItem.MDAgentTripSubTtlList = new List<MDAgentTripSubTtlModel>();
                            foreach (long _tripRID in dataItem.wTripRIDLst) {

                                List<MDAgentTripSubList_Month_MDDModel> _subLst = new List<MDAgentTripSubList_Month_MDDModel>();

                                if (_tripRID == 0) {
                                    foreach (string date in _dtlLst.Where(r => r.wTripRid == _tripRID && r.wAgentCodeIn == dataItem.wAgentCodeIn).OrderBy(o => o.wStartDateTime).GroupBy(g => g.wStartDateTime.ToShortDateString()).Select(s => s.Key).ToList()) {
                                        List<MDAgentTripSubDtlList_Month_MDDModel> _subDtlLst = new List<MDAgentTripSubDtlList_Month_MDDModel>();
                                        _subDtlLst.AddRange(_dtlLst.Where(r => r.wTripRid == _tripRID && r.wAgentCodeIn == dataItem.wAgentCodeIn && r.wStartDateTime.ToShortDateString() == date).OrderBy(o => o.wStartDateTime).ToList());
                                        _subLst.Add(new MDAgentTripSubList_Month_MDDModel() { wStartDateTime = Convert.ToDateTime(date), wCount = _subDtlLst.Count(), MDAgentTripSubDtlList = _subDtlLst });
                                    }

                                } else {
                                    foreach (string date in _dtlLst.Where(r => r.wTripRid == _tripRID).OrderBy(o => o.wStartDateTime).GroupBy(g => g.wStartDateTime.ToShortDateString()).Select(s => s.Key).ToList()) {
                                        List<MDAgentTripSubDtlList_Month_MDDModel> _subDtlLst = new List<MDAgentTripSubDtlList_Month_MDDModel>();
                                        _subDtlLst.AddRange(_dtlLst.Where(r => r.wTripRid == _tripRID && r.wStartDateTime.ToShortDateString() == date).OrderBy(o => o.wStartDateTime).ToList());

                                        _subLst.Add(new MDAgentTripSubList_Month_MDDModel() { wStartDateTime = Convert.ToDateTime(date), wCount = _subDtlLst.Count(), MDAgentTripSubDtlList = _subDtlLst });
                                    }
                                }

                                dataItem.MDAgentTripSubTtlList.Add(new MDAgentTripSubTtlModel() {
                                    RowID = _tripRID,
                                    wTripTitle = _tempTripDataLst.Where(r => r.RowID == _tripRID).Select(s => s.wTripTitle).FirstOrDefault(),
                                    wTripDateStrForDtl = _tempTripDataLst.Where(r => r.RowID == _tripRID).Select(s => s.wTripDateStrForDtl).FirstOrDefault(),
                                    wTripDateStr = _tempTripDataLst.Where(r => r.RowID == _tripRID).Select(s => s.wTripDateStr).FirstOrDefault(),
                                    wTripType = _tempTripDataLst.Where(r => r.RowID == _tripRID).Select(s => s.wTripType).FirstOrDefault(),
                                    VisTravelContent = _tripRID == 0 ? false : true,
                                    MDAgentTripSubList = _subLst
                                });

                            }

                        }

                    }

                    DateTime _dt = new DateTime();
                    bool _isLoad = true;
                    bool _mthSelected = __UcMDMonthScheduleVM.SelectionColor == "#FFFFFF" ? true : false;
                    if (_mthSelected) {
                        if (currDate != null) {
                            _isLoad = false;
                        } else {
                            _isLoad = true;
                        }

                    } else {
                        if (__UcMDMonthScheduleVM != null && __UcMDMonthScheduleVM.DateDic != null) {
                            _dt = __UcMDMonthScheduleVM.DateDic.Keys.FirstOrDefault();
                        }
                        if (currDate != null && currDate.Value.ToShortDateString() == _dt.ToShortDateString()) {
                            _isLoad = true;
                        } else {
                            _isLoad = false;
                        }
                    }

                    if (_isLoad) {
                        MDAgentTripDataList = _tripDataLst;
                        if (currDate != null) {
                            SelectFilterDataStr = currDate.Value.ToString(ConstantString.STR_DATE);
                        } else {
                            SelectFilterDataStr = FormatYearMth(yearMth);
                        }
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    if (MDAgentTripDataList != null) {
                        MDAgentTripDataList.Clear();
                    }
                    if (currDate != null) {
                        SelectFilterDataStr = currDate.Value.ToString(ConstantString.STR_DATE);
                    } else {
                        SelectFilterDataStr = FormatYearMth(yearMth);
                    }
                }



            } finally {
                IsAgBusy = false;
            }

        }

        private string FormatYearMth(string pYearMth) {
            string _format = pYearMth;
            if (pYearMth.Length == 6) {
                _format = pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2);
            }
            return _format;
        }

        public void OnShowSubAgentTrip(object pData) {
            if (pData != null && pData is MDAgentTripDataList_Month_MDDModel) {
                MDAgentTripDataList_Month_MDDModel _data = (MDAgentTripDataList_Month_MDDModel)pData;
                bool _isShowDtl = !_data.IsShowSubAgentTrip;
                _data.IsShowSubAgentTrip = _isShowDtl;
                if (_isShowDtl) {
                    _data.IsBtnShowDown = Visibility.Collapsed;
                    _data.IsBtnShowUp = Visibility.Visible;
                } else {
                    _data.IsBtnShowDown = Visibility.Visible;
                    _data.IsBtnShowUp = Visibility.Collapsed;
                }
            }


        }

        private BitmapImage GetPhoto(byte[] _byteFileLst) {

            try {
                BitmapImage wPhoto = new BitmapImage();

                byte[] wBytePhoto = _byteFileLst;

                BitmapImage _image = new BitmapImage();
                using (var _ms = new MemoryStream(wBytePhoto)) {
                    _image.BeginInit();
                    _image.CacheOption = BitmapCacheOption.OnLoad; // here
                    _image.StreamSource = _ms;
                    _image.EndInit();
                }

                wPhoto = _image;
                return wPhoto;

            } catch (Exception e) {
                return null;
            }
        }

        private List<MDAgentTripDataList_Month_MDDModel> GetTripLstStr(List<MDAgentTripDataList_Month_MDDModel> tripDataLst, string agentCodeIn) {

            if (tripDataLst == null || tripDataLst.Count == 0) {
                return tripDataLst;
            }

            string tripTitleLstStr = string.Empty;
            string tripDateLstStr = string.Empty;
            string tripTypeLstStr = string.Empty;
            string tripDateStrForDtlLstStr = string.Empty;
            List<long> tripRIDLst = new List<long>();
            foreach (string _title in tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).OrderBy(o => o.RowID).ToList().Select(e => e.wTripTitle).ToList()) {
                tripTitleLstStr = string.IsNullOrEmpty(tripTitleLstStr) ? _title : (tripTitleLstStr + "\n" + _title);
            }

            foreach (string _tripDateStr in tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).OrderBy(o => o.RowID).ToList().Select(e => e.wTripDateStr).ToList()) {
                tripDateLstStr = string.IsNullOrEmpty(tripDateLstStr) ? _tripDateStr : (tripDateLstStr + "\n" + _tripDateStr);
            }

            foreach (string _tripDateStrForDtl in tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).OrderBy(o => o.RowID).ToList().Select(e => e.wTripDateStrForDtl).ToList()) {
                tripDateStrForDtlLstStr = string.IsNullOrEmpty(tripDateStrForDtlLstStr) ? _tripDateStrForDtl : (tripDateStrForDtlLstStr + "\n" + _tripDateStrForDtl);
            }

            foreach (string _tripType in tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).OrderBy(o => o.RowID).ToList().Select(e => e.wTripType).ToList()) {
                tripTypeLstStr = string.IsNullOrEmpty(tripTypeLstStr) ? GetTripType(_tripType) : (tripTypeLstStr + "\n" + GetTripType(_tripType));
            }
            tripRIDLst.AddRange(tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).Select(s => s.RowID).ToList());

            tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).ToList().ForEach(r => r.wTripTitleLstStr = tripTitleLstStr);
            tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).ToList().ForEach(r => r.wTripDateLstStr = tripDateLstStr);
            tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).ToList().ForEach(r => r.wTripTypeLstStr = tripTypeLstStr);
            tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).ToList().ForEach(r => r.wTripDateStrForDtlLstStr = tripDateStrForDtlLstStr);
            tripDataLst.Where(r => r.wAgentCodeIn == agentCodeIn).ToList().ForEach(r => r.wTripRIDLst = tripRIDLst);

            return tripDataLst;
        }

        private string GetTripType(string tripType) {
            List<Option> _tripTypeOpLst = TripTypeOptLst.Options.ToList();
            string _title = _tripTypeOpLst.Where(r => r.Key == tripType).Select(s => s.Title).FirstOrDefault();
            return string.IsNullOrEmpty(_title) ? tripType : _title;

        }

        private void onVisSearchPanelCommand() {
            VisSearchPanel = VisSearchPanel == Visibility.Collapsed ? Visibility.Visible : Visibility.Collapsed;
        }

        private async void OnShowMDBossCommand(object pData) {

            var defaultImage = new System.Windows.Controls.Image {
                Source = new BitmapImage(
                    new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };

            if (((MDAgentTripDataList_Month_MDDModel)pData).wMDBossPhotoImage == null) {

                GetMDBossPhoto_ByAgentCodeInRp _u = await __repository.GetMDBossPhoto_ByAgentCodeIn(new GetMDBossPhoto_ByAgentCodeInRt { pAgentCodeIn = ((MDAgentTripDataList_Month_MDDModel)pData).wAgentCodeIn, pSizeType = 'M' });
                if (_u.wRecordCount > 0) {
                    ((MDAgentTripDataList_Month_MDDModel)pData).wMDBossPhotoImage = LoadImage(_u.wLst.FirstOrDefault().wFileData);
                } else {

                    ((MDAgentTripDataList_Month_MDDModel)pData).wMDBossPhotoImage = defaultImage.Source as BitmapImage;
                }
            }
        }

        private BitmapImage LoadImage(System.Data.Linq.Binary imageBin) {
            BitmapImage wPhoto = null;


            if (imageBin != null) {
                byte[] imageData = imageBin.ToArray();
                if (imageData == null || imageData.Length == 0) return null;
                var image = new BitmapImage();
                using (var mem = new MemoryStream(imageData)) {
                    mem.Position = 0;
                    image.BeginInit();
                    image.CreateOptions = BitmapCreateOptions.PreservePixelFormat;
                    image.CacheOption = BitmapCacheOption.OnLoad;
                    image.UriSource = null;
                    image.StreamSource = mem;
                    image.EndInit();
                }
                wPhoto = image;
            }

            return wPhoto;
        }


    }
}
