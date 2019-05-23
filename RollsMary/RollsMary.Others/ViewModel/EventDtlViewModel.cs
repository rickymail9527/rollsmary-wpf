using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.Others.ViewModel {
    public class EventDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EventDtlViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository __repository;
        private string __currGiftType = "";
        #endregion

        #region Constructor
        public EventDtlViewModel(IOthersRepository repository) {
            __repository = repository;
        }
        #endregion

        #region getters and setters

        private List<GetEventRuleResult> __EventRule_Data;
        public List<GetEventRuleResult> EventRule_Data { get { return __EventRule_Data; } set { Set(() => EventRule_Data, ref __EventRule_Data, value); } }

        private List<GetGift_ByGiftTypeResult> __Gift_Data_All;
        public List<GetGift_ByGiftTypeResult> Gift_Data_All { get { return __Gift_Data_All; } set { Set(() => Gift_Data_All, ref __Gift_Data_All, value); } }

        private List<GetGift_ByGiftTypeResult> __Gift_Data;
        public List<GetGift_ByGiftTypeResult> Gift_Data { get { return __Gift_Data; } set { Set(() => Gift_Data, ref __Gift_Data, value); } }

        private GetEvent_ByRowIDResult __EventData = new GetEvent_ByRowIDResult();
        public GetEvent_ByRowIDResult EventData { get { return __EventData; } set { Set(() => EventData, ref __EventData, value); } }

        private DataList<GetEventDtl_ByEventRidResult> __EventDtl_Data;
        public DataList<GetEventDtl_ByEventRidResult> EventDtl_Data { get { return __EventDtl_Data; } set { Set(() => EventDtl_Data, ref __EventDtl_Data, value); } }

        private DataList<GetEventGift_ByEventRidResult> __EventGift_Data;
        public DataList<GetEventGift_ByEventRidResult> EventGift_Data { get { return __EventGift_Data; } set { Set(() => EventGift_Data, ref __EventGift_Data, value); } }

        private DataList<GetEventGift_ByEventRidResult> __EventGift_Data_Filter;
        public DataList<GetEventGift_ByEventRidResult> EventGift_Data_Filter { get { return __EventGift_Data_Filter; } set { Set(() => EventGift_Data_Filter, ref __EventGift_Data_Filter, value); } }


        private GetEventDtl_ByEventRidResult __SelectedEventDtl;
        public GetEventDtl_ByEventRidResult SelectedEventDtl {
            get { return __SelectedEventDtl; }
            set {
                Set(() => SelectedEventDtl, ref __SelectedEventDtl, value);
                if (value == null) {
                    if (EventDtl_Data.Count() > 0) {
                        SelectedEventDtl = EventDtl_Data.FirstOrDefault();
                        EventGift_Data_Filter = new DataList<GetEventGift_ByEventRidResult>();
                    }

                } else {

                    set_GiftData();

                    if (EventGift_Data_Filter != null) {
                        EventGift_Data_Filter.ItemPropertyChanged -= EventGift_Data_Filter_ItemPropertyChanged;
                    }
                    if (EventGift_Data != null) {
                        EventGift_Data_Filter = new DataList<GetEventGift_ByEventRidResult>(EventGift_Data.Where(q => q.wEventDtlRid == value.tmpRowID));
                    } else {
                        EventGift_Data_Filter = new DataList<GetEventGift_ByEventRidResult>();
                    }

                    EventGift_Data_Filter.ItemPropertyChanged += EventGift_Data_Filter_ItemPropertyChanged;

                    foreach (var item in EventGift_Data_Filter) {
                        item.RecordState = "N";
                    }
                    Load_GiftData(EventRule_Data.Where(q => q.RowID == value.wEventRuleRid).Select(s => s.wGiftType).First());
                }
            }
        }



        private UcDateViewModel __UcDateVM_Start;
        public UcDateViewModel UcDateVM_Start {
            get {
                if (__UcDateVM_Start == null) {
                    __UcDateVM_Start = new UcDateViewModel();
                    __UcDateVM_Start.IsShowDate = true;
                    __UcDateVM_Start.IsShowYear = false;
                    __UcDateVM_Start.IsShowYearMth = false;
                    __UcDateVM_Start.IsShowTime = true;
                    __UcDateVM_Start.IsShowDateText = false;
                    __UcDateVM_Start.wDate = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_Start;
            }
        }

        private UcDateViewModel __UcDateVM_End;
        public UcDateViewModel UcDateVM_End {
            get {
                if (__UcDateVM_End == null) {
                    __UcDateVM_End = new UcDateViewModel();
                    __UcDateVM_End.IsShowDate = true;
                    __UcDateVM_End.IsShowYear = false;
                    __UcDateVM_End.IsShowYearMth = false;
                    __UcDateVM_End.IsShowTime = true;
                    __UcDateVM_End.IsShowDateText = false;
                    __UcDateVM_End.wDate = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_End;
            }
        }

        private UcDateViewModel __UcDateVM_Expire;
        public UcDateViewModel UcDateVM_Expire {
            get {
                if (__UcDateVM_Expire == null) {
                    __UcDateVM_Expire = new UcDateViewModel();
                    __UcDateVM_Expire.IsShowDate = true;
                    __UcDateVM_Expire.IsShowYear = false;
                    __UcDateVM_Expire.IsShowYearMth = false;
                    __UcDateVM_Expire.IsShowTime = true;
                    __UcDateVM_Expire.IsShowDateText = false;
                    __UcDateVM_Expire.wDate = DateTime.UtcNow.AddHours(8);
                }
                return __UcDateVM_Expire;
            }
        }

        #endregion

        #region Command


        private ICommand __DelCommand;
        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Dtl_Data((GetEventDtl_ByEventRidResult)param));
                }
                return __DelCommand;
            }
        }

        private ICommand __AddCommand;
        public ICommand AddCommand {
            get {
                if (__AddCommand == null) {
                    __AddCommand = new RelayCommand(() => Add_Dtl_Data());
                }
                return __AddCommand;
            }
        }

        private ICommand __AddGiftCommand;
        public ICommand AddGiftCommand {
            get {
                if (__AddGiftCommand == null) {
                    __AddGiftCommand = new RelayCommand<object>((param) => Add_Gift_Data((GetGift_ByGiftTypeResult)param));
                }
                return __AddGiftCommand;
            }
        }

        private ICommand __DelGiftCommand;
        public ICommand DelGiftCommand {
            get {
                if (__DelGiftCommand == null) {
                    __DelGiftCommand = new RelayCommand<object>((param) => Del_Gift_Data((GetEventGift_ByEventRidResult)param));
                }
                return __DelGiftCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EVENTDTL;
            SetDtlTitleName(Lang.typeEVENTDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            Load_EventRuleData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                EventData = new GetEvent_ByRowIDResult();
                EventData.wStatus = 'A';

                EventData.wCurDateTime = DateTime.UtcNow.AddHours(8);
                UcDateVM_Start.wTime = new DateTime(0);
                UcDateVM_End.wTime = new DateTime(0);
                UcDateVM_Expire.wTime = new DateTime(0);

                EventData.wDeptRid = SysInfo.Department.Where(q => q.wCode == LoginInfo.wDept).FirstOrDefault().RowID;
            } else {
                Load_EventData();
            }

            Load_EventDtlData();
            Load_EventGiftData();



            base.Preload();
        }

        //Command Function
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(EventData.wName)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            set_GiftData();

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private Function
        private async void Load_EventData() {
            GetEvent_ByRowIDRp _u = await __repository.GetEvent_ByRowIDAsync(new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
            if (_u.msg == "OK") {
                if (_u.wLst == null) {
                    EventData = new GetEvent_ByRowIDResult();
                } else {
                    EventData = _u.wLst;

                    UcDateVM_Start.wDate = EventData.wStartDate;
                    UcDateVM_Start.wTime = EventData.wStartDate;
                    UcDateVM_End.wDate = EventData.wEndDate;
                    UcDateVM_End.wTime = EventData.wEndDate;
                    UcDateVM_Expire.wDate = EventData.wGiftExpireDt;
                    UcDateVM_Expire.wTime = EventData.wGiftExpireDt;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }
        private async void Load_EventDtlData() {
            if (EventDtl_Data != null) {
                EventDtl_Data.ItemPropertyChanged -= EventDtl_Data_ItemPropertyChanged;
            }

            GetEventDtl_ByEventRidRp _u = await __repository.GetEventDtl_ByEventRidAsync(new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
            if (_u.msg == "OK") {

                EventDtl_Data = new DataList<GetEventDtl_ByEventRidResult>(_u.wLst);
                EventDtl_Data.ItemPropertyChanged += EventDtl_Data_ItemPropertyChanged;

            } else {
                EventDtl_Data = new DataList<GetEventDtl_ByEventRidResult>();
                EventDtl_Data.ItemPropertyChanged += EventDtl_Data_ItemPropertyChanged;

                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

            if (ParamIn.bActionType == ActionType.INSERT) {
                Add_Dtl_Data();
            }
        }

        private void EventDtl_Data_ItemPropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wEventRuleRid") {

                GetEventDtl_ByEventRidResult _data = (GetEventDtl_ByEventRidResult)sender;

                GetEventRuleResult _eventRule = EventRule_Data.Where(q => q.RowID == _data.wEventRuleRid).FirstOrDefault();
                _data.wEventRuleDesc = _eventRule.wDesc;
                _data.wGiftType = _eventRule.wGiftType;

                foreach (var item in EventGift_Data.Where(q => q.wEventDtlRid == _data.tmpRowID && q.wGiftType != _eventRule.wGiftType).ToList()) {
                    EventGift_Data.Remove(item);
                }
                if (EventGift_Data_Filter != null) {
                    foreach (var item in EventGift_Data_Filter.Where(q => q.wEventDtlRid == _data.tmpRowID && q.wGiftType != _eventRule.wGiftType).ToList()) {
                        EventGift_Data_Filter.Remove(item);
                    }
                }

                if (SelectedEventDtl == _data) {
                    if (__currGiftType != _eventRule.wGiftType) {
                        Load_GiftData(_eventRule.wGiftType);
                    }
                }

            }
        }

        private async void Load_EventGiftData() {

            GetEventGift_ByEventRidRp _u = await __repository.GetEventGift_ByEventRidAsync(new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
            if (_u.msg == "OK") {
                EventGift_Data = new DataList<GetEventGift_ByEventRidResult>(_u.wLst);

                if (EventDtl_Data.Count() > 0) {
                    if (SelectedEventDtl == null) {
                        SelectedEventDtl = EventDtl_Data.FirstOrDefault();
                    }
                }
            } else {
                EventGift_Data = new DataList<GetEventGift_ByEventRidResult>();
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

        }

        private void EventGift_Data_Filter_ItemPropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wValue":
                    if (EventGift_Data != null) {
                        if (EventGift_Data.Where(q => q.tmpRowID == ((GetEventGift_ByEventRidResult)sender).tmpRowID).Count() > 0) {
                            EventGift_Data.Where(q => q.tmpRowID == ((GetEventGift_ByEventRidResult)sender).tmpRowID).FirstOrDefault().wValue = ((GetEventGift_ByEventRidResult)sender).wValue;
                        }
                    }
                    break;
                case "wQuantity":
                    if (EventGift_Data != null) {
                        if (EventGift_Data.Where(q => q.tmpRowID == ((GetEventGift_ByEventRidResult)sender).tmpRowID).Count() > 0) {
                            EventGift_Data.Where(q => q.tmpRowID == ((GetEventGift_ByEventRidResult)sender).tmpRowID).FirstOrDefault().wQuantity = ((GetEventGift_ByEventRidResult)sender).wQuantity;
                        }
                    }
                    break;
                default:
                    break;
            }
        }

        private void Load_EventRuleData() {
            GetEventRuleRp _u = __repository.GetEventRule();
            if (_u.msg == "OK") {
                EventRule_Data = new List<GetEventRuleResult>(_u.wLst);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }


        private void Load_GiftData(string pGiftType) {
            __currGiftType = pGiftType;
            GetGift_ByGiftTypeRp _u = __repository.GetGift_ByGiftType(new GetGift_ByGiftTypeRt() { pGiftType = pGiftType });
            if (_u.msg == "OK") {
                Gift_Data_All = new List<GetGift_ByGiftTypeResult>(_u.wLst);
                Reload_GiftData();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void Reload_GiftData() {
            Gift_Data = new List<GetGift_ByGiftTypeResult>(Gift_Data_All.Where(q => !EventGift_Data_Filter.Select(s => s.wGiftRid).Contains(q.RowID)));
        }

        private void set_GiftData() {
            if (EventGift_Data_Filter != null) {
                if (EventGift_Data_Filter.GetChange().Count > 0) {
                    foreach (var item in EventGift_Data_Filter.GetChange()) {
                        if (item.RecordState == "I") {
                            if (EventGift_Data.Where(q => q.tmpRowID == item.tmpRowID).Count() == 0) {
                                EventGift_Data.Add(item);
                            } else {
                                GetEventGift_ByEventRidResult tmpEventGift = EventGift_Data.Where(q => q.tmpRowID == item.tmpRowID).FirstOrDefault();

                                tmpEventGift.wValue = item.wValue;
                                tmpEventGift.wQuantity = item.wQuantity;
                            }
                        }
                    }
                }
            }
        }


        private void SaveData() {
            EventData.wUpdBy = base.UpdateUserRid ?? 0;
            EventData.wUpdDt = DateTime.UtcNow.AddHours(8);

            EventData.wStartDate = UcDateVM_Start.wDateTime ?? DateTime.Now;
            EventData.wEndDate = UcDateVM_End.wDateTime ?? DateTime.Now;
            EventData.wGiftExpireDt = UcDateVM_Expire.wDateTime ?? DateTime.Now;

            foreach (var item in EventDtl_Data.GetChange()) {
                item.wUpdBy = base.UpdateUserRid ?? 0;
                item.wUpdDt = DateTime.UtcNow.AddHours(8);
            }

            foreach (var item in EventGift_Data.GetChange()) {
                item.wUpdBy = base.UpdateUserRid ?? 0;
                item.wUpdDt = DateTime.UtcNow.AddHours(8);
            }

            SetProcessEventRp _rtn = __repository.SetProcessEvent(
                new SetProcessEventRt() {
                    pEventData = new List<GetEvent_ByRowIDResult>() { EventData }.ToArray(),
                    pEventDtlData = EventDtl_Data.GetChange().ToArray(),
                    pEventGiftData = EventGift_Data.GetChange().ToArray(),
                    bActionType = ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U'
                }
            );

            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }


        private void Add_Dtl_Data() {

            EventDtl_Data.Add(new GetEventDtl_ByEventRidResult() {
                tmpRowID = EventDtl_Data.Count == 0 ? 1 : EventDtl_Data.OrderByDescending(o => o.tmpRowID).FirstOrDefault().tmpRowID + 1,
                wEventRuleRid = EventRule_Data.FirstOrDefault().RowID,
                wEventRuleDesc = EventRule_Data.FirstOrDefault().wDesc,
                wGiftType = EventRule_Data.FirstOrDefault().wGiftType,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wStatus = 'A',
                wUpdBy = 0,
                wUpdDt = DateTime.UtcNow.AddHours(8),
            });

            if (SelectedEventDtl == null) {
                SelectedEventDtl = EventDtl_Data.FirstOrDefault();
            }
        }
        private void Del_Dtl_Data(GetEventDtl_ByEventRidResult pItem) {
            EventDtl_Data.Remove(pItem);

            foreach (var item in EventGift_Data.Where(q => q.wEventDtlRid == pItem.tmpRowID).ToList()) {
                EventGift_Data.Remove(item);
            }
        }

        private void Add_Gift_Data(GetGift_ByGiftTypeResult pItem) {

            long _tmpRowID = EventGift_Data.Count == 0 ? 1 : EventGift_Data.OrderByDescending(o => o.tmpRowID).FirstOrDefault().tmpRowID + 1;
            if (EventGift_Data_Filter.GetChange().Count() > 0) {
                _tmpRowID = _tmpRowID + EventGift_Data_Filter.GetChange().Count();
            }

            EventGift_Data_Filter.Add(new GetEventGift_ByEventRidResult() {
                tmpRowID = _tmpRowID,
                wEventDtlRid = SelectedEventDtl.tmpRowID,
                wGiftRid = pItem.RowID,
                wGiftName = pItem.wName,
                wValue = pItem.wValue,
                wGiftType = pItem.wGiftType,
                wIsVoid = 'N',
                wStatus = 'A'
            });

            Reload_GiftData();
        }
        private void Del_Gift_Data(GetEventGift_ByEventRidResult pItem) {

            if (EventGift_Data != null) {
                if (EventGift_Data.Where(q => q.tmpRowID == pItem.tmpRowID).Count() > 0) {
                    GetEventGift_ByEventRidResult _eventGiftitem = EventGift_Data.Where(q => q.tmpRowID == pItem.tmpRowID).FirstOrDefault();

                    EventGift_Data.Remove(_eventGiftitem);
                }
            }

            EventGift_Data_Filter.Remove(pItem);

            Reload_GiftData();
        }

        #endregion
    }
}
