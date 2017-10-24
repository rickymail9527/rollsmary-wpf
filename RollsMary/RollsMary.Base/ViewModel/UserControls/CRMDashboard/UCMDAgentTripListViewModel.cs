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
using System.Linq;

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
            LoadData();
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
                                                     wTitle = o.wAgentCnt == null ? string.Empty : o.wAgentCnt.ToString(),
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
        }

        private void OnStartTimeChanged(UcMDMonthScheduleStartTimeChangedMessage message) {
            if (message != null) {
                IsFrmCalendar = false;
                SelectedDate = message.pStartTime;
            }
        }

    }
}
