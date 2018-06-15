using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcMonthScheduleViewModel : ViewModelBase {

        public override void Cleanup() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthSchedulerDblClickSelectedMessage>(this, OnDoubleSelectionChangedData);

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMonthScheduleViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        public UcMonthScheduleViewModel() {
            DoubleSelectChangedRegisterMessage();
            PopupReturnRegisterMessage();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCMONTHSCHEDULE;
            ModuleTitle = "Uc MonthSchedule";

        }

        #region getter and setter 

        private ObservableCollection<GetCalendarInfoListResult> _ScheduleLst;
        public ObservableCollection<GetCalendarInfoListResult> ScheduleLst {
            get { return _ScheduleLst; }
            set { Set(() => ScheduleLst, ref _ScheduleLst, value); }
        }

        private bool _ShowBorder;
        public bool ShowBorder {
            get { return _ShowBorder; }
            set { Set(() => ShowBorder, ref _ShowBorder, value); }
        }

        private DateTime _StartTime = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
        /// <summary>
        /// 控件顯示的月份
        /// </summary>
        public DateTime StartTime {
            get { return _StartTime; }
            set {
                Set(() => StartTime, ref _StartTime, value);
                if (StartTime != null) {
                    LoadScheduleLst();
                }
            }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set { Set(() => wAgentCodeIn, ref _wAgentCodeIn, value); }
        }

        private bool _IsCalendarFormat;
        public bool IsCalendarFormat {
            get { return _IsCalendarFormat; }
            set { Set(() => IsCalendarFormat, ref _IsCalendarFormat, value); }
        }
        #endregion

        #region private function

        private void Pop_Page(object o) {

        }

        private async void LoadScheduleLst() {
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
            GetCalendarInfoListRt _rt = new GetCalendarInfoListRt() { pAgentCodeIn = wAgentCodeIn, pFromDate = _dateBegin, pToDate = _dateEnd, bUserLineGrp = LoginInfo.wLineGrp };
            GetCalendarInfoListRp _rp = await __repository.GetCalendarInfoList(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wLst != null) {
                    ScheduleLst = new ObservableCollection<GetCalendarInfoListResult>(_rp.wLst);
                }
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgError + _rp.msg);
            }
        }


        private void DoubleSelectChangedRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthSchedulerDblClickSelectedMessage>(this, OnDoubleSelectionChangedData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<MthSchedulerDblClickSelectedMessage>(this, OnDoubleSelectionChangedData);
        }

        private void OnDoubleSelectionChangedData(object param) {
            if (param != null && param is MthSchedulerDblClickSelectedMessage) {
                MthSchedulerDblClickSelectedMessage _message = (MthSchedulerDblClickSelectedMessage)param;
                _message.model.wAgentCodeIn = wAgentCodeIn;
                _message.model.wAgentCode_Display = ScheduleLst.Select(s => s.wAgentCode_Display).FirstOrDefault();
                _message.model.wAgentCName = ScheduleLst.Select(s => s.wAgentCName).FirstOrDefault();
                CreatePopup(typeof(PopupScheduleInfoView), "UCSCHEDULEINFO_POPUP", new ModelBase() { bData = _message.model, bFunctionCd = "UCSCHEDULEINFOVIEW_POPUP", bActionType = _message.pActionType == "I" ? ActionType.INSERT : ActionType.UPDATE }, true, ActionType.INSERT);
            }
        }

        private void PopupReturnRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<PopupScheduleInfoMessage>(this, OnLoadData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<PopupScheduleInfoMessage>(this, OnLoadData);
        }


        private void OnLoadData(PopupScheduleInfoMessage meaage) {
            LoadScheduleLst();
        }
        #endregion

    }
}
