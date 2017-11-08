using DevExpress.Xpf.Scheduler;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
            base.Cleanup();

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<UcMDMonthScheduleStartTimeChangedMessage>(this, OnStartTimeChanged);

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

            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Preload();
        }

        #region commands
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
        private UcMDMonthScheduleViewModel __UcMDMonthScheduleVM;
        public UcMDMonthScheduleViewModel UcMDMonthScheduleVM {
            get {
                if (__UcMDMonthScheduleVM == null) {
                    __UcMDMonthScheduleVM = new UcMDMonthScheduleViewModel();
                }
                return __UcMDMonthScheduleVM;

            }
        }

        private List<MDAgentTripDataList_Month_MDDModel> _MDAgentTripDataList;
        public List<MDAgentTripDataList_Month_MDDModel> MDAgentTripDataList {
            get { return _MDAgentTripDataList; }
            set { Set(() => MDAgentTripDataList, ref _MDAgentTripDataList, value); }
        }

        private DateTime _SelectedDate = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
        public DateTime SelectedDate {
            get { return _SelectedDate; }
            set {
                Set(() => SelectedDate, ref _SelectedDate, value);
                IsShowSelectDate = false;
                LoadData();
            }
        }

        private bool _IsShowSelectDate = false;
        public bool IsShowSelectDate {
            get { return _IsShowSelectDate; }
            set { Set(() => IsShowSelectDate, ref _IsShowSelectDate, value); }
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
        private string _TripType;
        public string TripType {
            get { return _TripType; }
            set { Set(() => TripType, ref _TripType, value); }
        }


        #endregion
        private void onSearchTripListCommand() {
            LoadData();
        }

        private void onPreMonthCommand() {
            SelectedDate = SelectedDate.AddMonths(-1);
            LoadData();
        }

        private void onNextMonthCommand() {
            SelectedDate = SelectedDate.AddMonths(1);
            LoadData();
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
                IsBusy = true;

                DateTime _dateBegin = new DateTime();
                DateTime _dateEnd = new DateTime();
                if (IsFrmCalendar) {
                    Utils.GetCalendarDate(SelectedDate, ref _dateBegin, ref _dateEnd);
                    UcMDMonthScheduleVM.IsFrmCalendar = true;
                    UcMDMonthScheduleVM.StartTime = _dateBegin;
                } else {
                    _dateBegin = UcMDMonthScheduleVM.StartTime;
                    _dateEnd = _dateBegin.AddDays(34);
                }


                GetMDAgentTripList_MonthSchedule_MDDRt _rt = new GetMDAgentTripList_MonthSchedule_MDDRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pTripType = TripType,
                    pFromDate = _dateBegin,
                    pToDate = _dateEnd,
                    pCompNo = LoginInfo.wCompNo,
                    pLineGrp = LoginInfo.wLineGrp
                };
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
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
                UcMDMonthScheduleVM.IsFrmCalendar = false;
                IsFrmCalendar = true;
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

        private void OnSingleDateChanged(UcMDMonthScheduleSingleDateSelectedMessage message) {
            if (message != null) {
                LoadAgentTripList(string.Empty, message.pCurrDate);
            }
        }

        private async void LoadAgentTripList(string yearMth, DateTime? currDate) {
            //String _yearMth = String.Empty;
            //if (!IsSingleDateSelected) {
            //    _yearMth = (SelectedDate == null ? string.Empty : SelectedDate.ToString("yyyyMM"));
            //}
            GetMDAgentTripList_Month_MDDRt _rt = new GetMDAgentTripList_Month_MDDRt() {
                pAgentCodeIn = string.Empty,
                pTripType = string.Empty,
                pYearMth = yearMth,
                pCurrDate = currDate,
                pCompNo = LoginInfo.wCompNo,
                pLineGrp = LoginInfo.wLineGrp
            };

            GetMDAgentTripList_Month_MDDRp _rp = await __repository.GetMDAgentTripList_Month_MDD(_rt);
            if (_rp.msg == "OK") {
                List<MDAgentTripSubDtlList_Month_MDDModel> _dtlLst = new List<MDAgentTripSubDtlList_Month_MDDModel>();
                List<MDAgentTripDataList_Month_MDDModel> _tripDataLst = (from o in _rp.wLst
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
                                                                             wTripDateStrForDtl = o.wTripDateStrForDtl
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
                            }


                        }
                    }

                    List<GetMDAgentTripList_Month_MDDResult> _rowIDLst = (from o in _tripDataLst
                                                                          select new GetMDAgentTripList_Month_MDDResult() {
                                                                              RowID = o.RowID
                                                                          }).ToList();
                    GetMDAgentTripDtlList_Month_MDDRt _dtlRt = new GetMDAgentTripDtlList_Month_MDDRt() {
                        pLst = _rowIDLst.ToArray()
                        //不需要根據日期查詢
                        //pYearMth = yearMth,
                        //pCurrDate = currDate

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
                                           wTitle3 = o.wTitle3
                                       }).ToList();
                        }

                    }

                }

                foreach (MDAgentTripDataList_Month_MDDModel dataItem in _tripDataLst) {
                    if (_dtlLst.Where(r => r.wTripRid == dataItem.RowID).Count() > 0) {
                        dataItem.MDAgentTripSubList = new List<MDAgentTripSubList_Month_MDDModel>();
                        foreach (string date in _dtlLst.Where(r => r.wTripRid == dataItem.RowID).OrderBy(o => o.wStartDateTime).GroupBy(g => g.wStartDateTime.ToShortDateString()).Select(s => s.Key).ToList()) {
                            dataItem.MDAgentTripSubList.Add(new MDAgentTripSubList_Month_MDDModel() { MDAgentTripSubDtlList = _dtlLst.Where(r => r.wTripRid == dataItem.RowID && r.wStartDateTime.ToShortDateString() == date).OrderBy(o => o.wStartDateTime).ToList() });
                        }

                    }

                }

                //}

                MDAgentTripDataList = _tripDataLst;

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                if (MDAgentTripDataList != null) {
                    MDAgentTripDataList.Clear();

                }

            }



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


    }
}
