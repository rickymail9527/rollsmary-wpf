using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.Popup {

    public class PopupScheduleInfoViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupScheduleInfoViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        public PopupScheduleInfoViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPSCHEDULEINFO;
            ModuleTitle = "Uc ScheduleInfo";
            this.TitleName = Lang.typePOPUPSCHEDULEINFO_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData is GetCalendarInfoListResult && ParamIn.bData != null) {
                GetCalendarInfoListResult _parm = (GetCalendarInfoListResult)ParamIn.bData;
                if (ParamIn.bActionType == ActionType.UPDATE) {
                    Schedule = new GetCalendarInfoListResult() {
                        AllDay = _parm.AllDay,
                        RowID = _parm.RowID,
                        wTitle = _parm.wTitle,
                        wRemark = _parm.wRemark,
                        wStartTime = _parm.wStartTime,
                        wEndTime = _parm.wEndTime,
                        wLocation = _parm.wLocation,
                        wAgentCodeIn = _parm.wAgentCodeIn,
                        wAgentCName = _parm.wAgentCName,
                        wAgentCode_Display = _parm.wAgentCode_Display
                    };
                    TkitStart = _parm.wStartTime;
                    TkitEnd = _parm.wEndTime;
                    GetCalendarInfo();
                } else {
                    VisUcAgentVM = Visibility.Collapsed;

                    Schedule = new GetCalendarInfoListResult() {
                        RowID = 0,
                        wStartTime = _parm.wStartTime,
                        wEndTime = _parm.wStartTime,
                        wAgentCodeIn = _parm.wAgentCodeIn,
                        wAgentCName = _parm.wAgentCName,
                        wAgentCode_Display = _parm.wAgentCode_Display
                    };
                    TkitStart = _parm.wStartTime;
                    TkitEnd = _parm.wStartTime;

                    Set_CommandEnable(CommandLst.DelCommand, false);

                }


            }
            base.Preload();
        }


        #region get and setter

        private GetCalendarInfoListResult _Schedule;
        public GetCalendarInfoListResult Schedule {
            get { return _Schedule; }
            set {
                Set(() => Schedule, ref _Schedule, value);
                if (Schedule != null) {
                    TkitStart = _Schedule.wStartTime;
                    TkitEnd = _Schedule.wEndTime;
                    Schedule.PropertyChanged -= Schedule_PropertyChanged;
                    Schedule.PropertyChanged += Schedule_PropertyChanged;
                }
            }
        }

        private List<RollsMary.Share.Models.vwCountryModel> _LocationSource = SysInfo.vwCountry;
        public List<RollsMary.Share.Models.vwCountryModel> LocationSource {
            get { return _LocationSource; }
            set {
                Set(() => LocationSource, ref _LocationSource, value);
            }
        }

        private DateTime _TkitStart;
        public DateTime TkitStart {
            get { return _TkitStart; }
            set {
                Set(() => TkitStart, ref _TkitStart, value);
            }
        }

        private DateTime _TkitEnd;
        public DateTime TkitEnd {
            get { return _TkitEnd; }
            set {
                Set(() => TkitEnd, ref _TkitEnd, value);
            }
        }

        private Visibility _VisUcAgentVM;
        public Visibility VisUcAgentVM {
            get { return _VisUcAgentVM; }
            set { Set(() => VisUcAgentVM, ref _VisUcAgentVM, value); }
        }

        #endregion

        #region public function
        public override bool Before_SaveCommand() {
            if (Schedule.wStartTime == null || Schedule.wEndTime == null) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.global_txtStartDate + "," + Lang.global_txtEndDate);
                return false;
            }

            DateTime? _fromDt = new DateTime(Schedule.wStartTime.Year, Schedule.wStartTime.Month, Schedule.wStartTime.Day, TkitStart.Hour, TkitStart.Minute, TkitStart.Second);
            DateTime? _toDt = new DateTime(Schedule.wEndTime.Year, Schedule.wEndTime.Month, Schedule.wEndTime.Day, TkitEnd.Hour, TkitEnd.Minute, TkitEnd.Second);
            if (_fromDt > _toDt) {
                ShowMessage(DialogType.Caution, Lang.global_msgWarnDateFromLargerThanDateTo);
                return false;
            }

            if (string.IsNullOrEmpty(Schedule.wTitle) || string.IsNullOrEmpty(Schedule.wLocation)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.txtMsgInfoInputMissing);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            ParamIn.bActionType = ActionType.DELETE;
            SaveData();
            base.Run_DelCommand();
        }


        #endregion

        private async void SaveData() {
            Schedule.wStartTime = new DateTime(Schedule.wStartTime.Year, Schedule.wStartTime.Month, Schedule.wStartTime.Day, TkitStart == null ? 0 : TkitStart.Hour, TkitStart == null ? 0 : TkitStart.Minute, TkitStart == null ? 0 : TkitStart.Second);
            Schedule.wEndTime = new DateTime(Schedule.wEndTime.Year, Schedule.wEndTime.Month, Schedule.wEndTime.Day, TkitStart == null ? 0 : TkitEnd.Hour, TkitStart == null ? 0 : TkitEnd.Minute, TkitStart == null ? 0 : TkitEnd.Second);
            Schedule.wType = "REMARK";
            Schedule.wDate = Schedule.wStartTime;
            Schedule.wUpdDt = Utils.Now;
            Schedule.wUpdby = LoginInfo.wUserRid;
            Schedule.wRemark = Schedule.wRemark ?? "";

            List<GetCalendarInfoListResult> _lst = new List<GetCalendarInfoListResult>();
            _lst.Add(Schedule);
            List<GetCalendarInfoResult> _result = _lst.Select(s => s.CastWithPropertyNames<GetCalendarInfoResult>()).ToList();
            _result.ForEach(r => r.RecordState = ParamIn.bActionType == ActionType.INSERT ? "I" : (ParamIn.bActionType == ActionType.UPDATE ? "U" : "D"));
            SetCalendarInfoRt rt = new SetCalendarInfoRt() { pLst = _result.ToArray() };
            try {
                IsBusy = true;
                OnlyMsgRp_Base _rp = await __repository.SetCalendarInfo(rt);
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, ParamIn.bActionType == ActionType.DELETE ? Lang.global_msgDelSuccess : Lang.global_msgSuccess);
                    PopupScheduleInfoMessage _message = new PopupScheduleInfoMessage() { pActionType = ParamIn.bActionType };
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
                    PopupClose(true);

                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgFail + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }


        }


        private void Schedule_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wStartTime":
                case "wEndTime":
                    if (Schedule.wStartTime != null && Schedule.wEndTime != null && TkitStart != null && TkitEnd != null) {
                        DateTime? _fromDt = new DateTime(Schedule.wStartTime.Year, Schedule.wStartTime.Month, Schedule.wStartTime.Day, TkitStart.Hour, TkitStart.Minute, TkitStart.Second);
                        DateTime? _toDt = new DateTime(Schedule.wEndTime.Year, Schedule.wEndTime.Month, Schedule.wEndTime.Day, TkitEnd.Hour, TkitEnd.Minute, TkitEnd.Second);
                        if (_fromDt > _toDt) {
                            if (e.PropertyName == "wStartTime") {
                                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckFmDate, ((DateTime)_toDt).ToString(ConstantString.STR_DATE)));
                            } else {
                                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckToDate, ((DateTime)_fromDt).ToString(ConstantString.STR_DATE)));
                            }
                        }
                    }


                    break;
            }
        }

        public async void GetCalendarInfo() {
            GetCalendarInfoRt _rt = new GetCalendarInfoRt() { pRowID = Schedule.RowID };
            try {
                IsBusy = true;
                GetCalendarInfoRp _rp = await __repository.GetCalendarInfo(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null) {
                        GetCalendarInfoResult _result = _rp.wLst.FirstOrDefault();
                        Schedule.wTitle = _result.wTitle;
                        Schedule.wRemark = _result.wRemark;
                        Schedule.wStartTime = _result.wStartTime;
                        Schedule.wEndTime = _result.wEndTime;
                        Schedule.wLocation = _result.wLocation;
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgError + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

    }
}