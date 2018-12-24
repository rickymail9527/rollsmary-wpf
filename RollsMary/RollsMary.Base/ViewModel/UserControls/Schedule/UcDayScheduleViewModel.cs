using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcDayScheduleViewModel : ViewModelBase {

        public override void Cleanup() {

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<DaySchedulerDblClickSelectedMessage>(this, OnDoubleClickSelectedChangedData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthSchedulerSelectionChangedMessage>(this, OnSelectionChangedData);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDayScheduleViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        public UcDayScheduleViewModel() {
            DoubleClickSelectChangedRegisterMessage();
            SelectChangedRegisterMessage();
            PopupReturnRegisterMessage();

        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDAYSCHEDULE;
            ModuleTitle = "Uc DaySchedule";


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

        private DateTime _StartTime;
        public DateTime StartTime {
            get { return _StartTime; }
            set { Set(() => StartTime, ref _StartTime, value); }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set { Set(() => wAgentCodeIn, ref _wAgentCodeIn, value); }
        }
        private string _wAgentCode_Display;
        public string wAgentCode_Display {
            get { return _wAgentCode_Display; }
            set { Set(() => wAgentCode_Display, ref _wAgentCode_Display, value); }
        }

        private string _wAgentCName;
        public string wAgentCName {
            get { return _wAgentCName; }
            set { Set(() => wAgentCName, ref _wAgentCName, value); }
        }


        #endregion

        #region ICommand
        private ICommand _AddCommand;
        public ICommand AddCommand {
            get {
                if (_AddCommand == null) {
                    _AddCommand = new RelayCommand(OnAddCommand);
                }
                return _AddCommand;
            }
        }
        #endregion

        #region private function
        private void PopupReturnRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<PopupScheduleInfoMessage>(this, OnLoadData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<PopupScheduleInfoMessage>(this, OnLoadData);

        }

        private void DoubleClickSelectChangedRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<DaySchedulerDblClickSelectedMessage>(this, OnDoubleClickSelectedChangedData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<DaySchedulerDblClickSelectedMessage>(this, OnDoubleClickSelectedChangedData);
        }

        private void OnDoubleClickSelectedChangedData(object param) {
            if (param != null && param is DaySchedulerDblClickSelectedMessage) {
                DaySchedulerDblClickSelectedMessage _message = (DaySchedulerDblClickSelectedMessage)param;
                _message.model.wAgentCodeIn = wAgentCodeIn;
                _message.model.wAgentCode_Display = wAgentCode_Display;
                _message.model.wAgentCName = wAgentCName;
                CreatePopup(typeof(PopupScheduleInfoView), "UCSCHEDULEINFO_POPUP", new ModelBase() { bData = _message.model, bFunctionCd = "UCSCHEDULEINFOVIEW_POPUP", bActionType = _message.pActionType == "I" ? ActionType.INSERT : ActionType.UPDATE }, true, ActionType.INSERT);

            }
        }

        private void SelectChangedRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthSchedulerSelectionChangedMessage>(this, OnSelectionChangedData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<MthSchedulerSelectionChangedMessage>(this, OnSelectionChangedData);
        }

        private void OnSelectionChangedData(object param) {
            if (param != null && param is MthSchedulerSelectionChangedMessage) {
                MthSchedulerSelectionChangedMessage _message = (MthSchedulerSelectionChangedMessage)param;
                StartTime = _message.wStartDate;
                LoadScheduleLst();
            }
        }

        private void OnAddCommand() {
            GetCalendarInfoListResult _model = new Base.BaseService.GetCalendarInfoListResult();
            _model.wStartTime = StartTime;
            _model.wEndTime = StartTime;
            _model.wAgentCodeIn = wAgentCodeIn;
            _model.wAgentCode_Display = ScheduleLst.Select(s => s.wAgentCode_Display).FirstOrDefault(); ;
            _model.wAgentCName = ScheduleLst.Select(s => s.wAgentCName).FirstOrDefault();
            CreatePopup(typeof(Base.View.Popup.PopupScheduleInfoView), "UCSCHEDULEINFO_POPUP", new ModelBase() { bData = _model, bFunctionCd = "UCSCHEDULEINFOVIEW_POPUP", bActionType = ActionType.INSERT }, true, ActionType.INSERT);
        }

        #endregion

        #region public function
        public async void LoadScheduleLst() {
            GetCalendarInfoByDateRt _rt = new GetCalendarInfoByDateRt() { pAgentCodeIn = wAgentCodeIn, pDate = StartTime };
            GetCalendarInfoByDateRp _rp = await __repository.GetCalendarInfoByDate(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wLst != null) {
                    ScheduleLst = new ObservableCollection<GetCalendarInfoListResult>(_rp.wLst.ToList().Select(s => s.CastWithPropertyNames<GetCalendarInfoListResult>()).ToList());
                } else {
                    if (ScheduleLst != null) {
                        ScheduleLst.Clear();
                    }
                }
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgError + _rp.msg);
            }

        }

        private void OnLoadData(PopupScheduleInfoMessage meaage) {
            LoadScheduleLst();
        }
        #endregion


    }



}

