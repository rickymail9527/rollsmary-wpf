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
    public class GiftTranRedemViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GiftTranRedemViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository __repository;
        private string __currGiftType = "";
        private bool __firstLoadEdit = false;
        #endregion

        #region Constructor
        public GiftTranRedemViewModel(IOthersRepository repository) {
            __repository = repository;
        }
        #endregion

        #region getters and setters
        private GetEvent_ByExpireDtResult __SelectedEventData;
        public GetEvent_ByExpireDtResult SelectedEventData {
            get { return __SelectedEventData; }
            set {
                Set(() => SelectedEventData, ref __SelectedEventData, value);
                if (value == null) {
                    if (EventDataLst.Count() > 0) {
                        SelectedEventData = EventDataLst.FirstOrDefault();
                    }
                }
                Load_EventDtlData();
                Load_EventRuleData();
            }
        }

        private GetEventDtl_ByEventRidResult __SelectedEventDtlData;
        public GetEventDtl_ByEventRidResult SelectedEventDtlData {
            get { return __SelectedEventDtlData; }
            set {
                Set(() => SelectedEventDtlData, ref __SelectedEventDtlData, value);
                if (value == null) {
                    GiftTranData = new GetGiftTran_ByAgentCodeInResult();
                    if (EventGiftLst != null) {
                        EventGiftLst = new List<GetEventGift_ByEventDtlRidResult>();
                    }
                    if (GiftTranRedemptionLst != null) {
                        GiftTranRedemptionLst = new DataList<GetGiftTranRedemptionResult>();
                    }
                } else {
                    Load_EventGiftData();
                    if (UcAgentVM.wAgentCodeIn != null) {
                        if (SelectedEventDtlData.RecordState == "N") {
                            CalGiftTran_Agent();
                        } else {
                            Load_GiftTranData();
                        }
                    }
                }
            }
        }

        private List<GetEvent_ByExpireDtResult> __EventDataLst;
        public List<GetEvent_ByExpireDtResult> EventDataLst {
            get { return __EventDataLst; }
            set {
                Set(() => EventDataLst, ref __EventDataLst, value);
            }
        }

        private List<GetEventDtl_ByEventRidResult> __EventDtlLst;
        public List<GetEventDtl_ByEventRidResult> EventDtlLst {
            get { return __EventDtlLst; }
            set {
                Set(() => EventDtlLst, ref __EventDtlLst, value);
                if (value == null) {
                    if (EventDtlLst.Count() > 0) {
                        SelectedEventDtlData = EventDtlLst.FirstOrDefault();
                    }
                } else {

                }
            }
        }

        private List<GetEventGift_ByEventDtlRidResult> __EventGiftLst;
        public List<GetEventGift_ByEventDtlRidResult> EventGiftLst { get { return __EventGiftLst; } set { Set(() => EventGiftLst, ref __EventGiftLst, value); } }

        private List<GetEventRuleResult> __EventRule_Data;
        public List<GetEventRuleResult> EventRule_Data { get { return __EventRule_Data; } set { Set(() => EventRule_Data, ref __EventRule_Data, value); } }

        private DataList<GetGiftTranRedemptionResult> __GiftTranRedemptionLst;
        public DataList<GetGiftTranRedemptionResult> GiftTranRedemptionLst { get { return __GiftTranRedemptionLst; } set { Set(() => GiftTranRedemptionLst, ref __GiftTranRedemptionLst, value); } }

        private DataList<GetGiftTranRedemptionResult> __GiftTranVoidRedemptionLst;
        public DataList<GetGiftTranRedemptionResult> GiftTranVoidRedemptionLst { get { return __GiftTranVoidRedemptionLst; } set { Set(() => GiftTranVoidRedemptionLst, ref __GiftTranVoidRedemptionLst, value); } }


        private GetGiftTran_ByAgentCodeInResult __GiftTranData;
        public GetGiftTran_ByAgentCodeInResult GiftTranData {
            get { return __GiftTranData; }
            set { Set(() => GiftTranData, ref __GiftTranData, value); }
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

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.VisAgentCodeText = System.Windows.Visibility.Collapsed;
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    Load_EventData();
                    break;
            }
        }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    GiftTranData = new GetGiftTran_ByAgentCodeInResult();
                    GiftTranRedemptionLst = new DataList<GetGiftTranRedemptionResult>();
                    if (UcAgentVM.wAgentCode != null && SelectedEventDtlData != null) {
                        if (SelectedEventDtlData.RecordState == "N") {
                            CalGiftTran_Agent();
                        } else {
                            Load_GiftTranData();
                        }
                    }
                    break;
            }
        }

        private string __wEventName;
        public string wEventName {
            get { return __wEventName; }
            set { Set(() => wEventName, ref __wEventName, value); }
        }

        private string __wIsActive = "Y";
        public string wIsActive {
            get { return __wIsActive; }
            set { Set(() => wIsActive, ref __wIsActive, value); }
        }

        private string __wShowExpired = "Y";
        public string wShowExpired {
            get { return __wShowExpired; }
            set { Set(() => wShowExpired, ref __wShowExpired, value); }
        }
        #endregion

        #region Command
        private ICommand __SearchEventCommand;
        public ICommand SearchEventCommand {
            get {
                if (__SearchEventCommand == null) {
                    __SearchEventCommand = new RelayCommand(OnSearchEventCommand);
                }
                return __SearchEventCommand;
            }
        }

        private ICommand __AddGiftCommand;
        public ICommand AddGiftCommand {
            get {
                if (__AddGiftCommand == null) {
                    __AddGiftCommand = new RelayCommand<object>((param) => Add_Gift_Data((GetEventGift_ByEventDtlRidResult)param));
                }
                return __AddGiftCommand;
            }
        }

        private ICommand __DelGiftCommand;
        public ICommand DelGiftCommand {
            get {
                if (__DelGiftCommand == null) {
                    __DelGiftCommand = new RelayCommand<object>((param) => Del_Gift_Data((GetGiftTranRedemptionResult)param));
                }
                return __DelGiftCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.GIFTTRANREDEM;
            SetDtlTitleName(Lang.typeGIFTTRANREDEM_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                if (!string.IsNullOrEmpty(((GiftTranRedemModel)ParamIn).wAgentCodeIn)) {
                    __firstLoadEdit = true;
                    UcAgentVM.wAgentCodeIn = ((GiftTranRedemModel)ParamIn).wAgentCodeIn;
                }
            }
            Load_EventData();

            base.Preload();
        }

        //Command Function
        public override bool Before_SaveCommand() {
            //if (string.IsNullOrEmpty(EventData.wName)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}

            //set_GiftData();

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private Function
        private void OnSearchEventCommand() {
            Load_EventData();
        }

        private async void Load_EventData() {
            GetEvent_ByExpireDtRp _u = await __repository.GetEvent_ByExpireDtAsync(new GetEvent_ByExpireDtRt() {
                pStatus = wIsActive == "Y" ? "A" : "",
                pCheckDate = DateTime.UtcNow.AddHours(8),
                pName = wEventName,
                pShowExpired = wShowExpired,
                bPageSize = 5
            });
            if (_u.msg == "OK" && _u.wLst != null) {
                EventDataLst = _u.wLst.ToList();
                if (ParamIn != null && __firstLoadEdit) {
                    GetEvent_ByExpireDtResult _record = EventDataLst.Where(s => s.RowID == ((GiftTranRedemModel)ParamIn).wEventRid).FirstOrDefault();
                    SelectedEventData = _record;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgErrRecordNotFound + "\n" + _u.msg);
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

        private async void Load_EventDtlData() {
            GetEventDtl_ByEventRidRp _u = await __repository.GetEventDtl_ByEventRidAsync(new GetByRowIdRt() { RowID = SelectedEventData.RowID });
            if (_u.msg == "OK" && _u.wLst != null) {
                EventDtlLst = _u.wLst.ToList();
                if (ParamIn != null && __firstLoadEdit) {
                    GetEventDtl_ByEventRidResult _record = EventDtlLst.Where(s => s.RowID == ((GiftTranRedemModel)ParamIn).wEventDtlRid).FirstOrDefault();
                    SelectedEventDtlData = _record;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgErrRecordNotFound + "\n" + _u.msg);
            }
        }

        //private async void Load_GiftTranData() {
        //    GetGiftTran_ByRowIDRp _u = await __repository.GetGiftTran_ByRowIDAsync(new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
        //    if (_u.msg == "OK" && _u.wLst != null) {
        //        GiftTranData = _u.wLst.FirstOrDefault();
        //        Load_GiftTranRedemData();
        //        Load_EventGiftData();
        //        UcAgentVM.wAgentCodeIn = GiftTranData.wAgentCodeIn;
        //        UcDateVM_End.wDate = GiftTranData.wEndDate;
        //        UcDateVM_Expire.wDate = GiftTranData.wGiftExpireDt;
        //    } else {
        //        ShowMessage(DialogType.Error, Lang.global_msgErrRecordNotFound + "\n" + _u.msg);
        //    }
        //}

        private async void Load_GiftTranData() {
            GetGiftTran_ByAgentCodeInRp _u = await __repository.GetGiftTran_ByAgentCodeInAsync(new GetGiftTran_ByAgentCodeInRt() {
                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                pEventDtlRid = SelectedEventDtlData.RowID
            });
            if (_u.msg == "OK" && _u.wLst.Count() > 0) {
                GiftTranData = _u.wLst.FirstOrDefault();
                Load_GiftTranRedemData();
                //UcDateVM_End.wDate = GiftTranData.wEndDate;
                //UcDateVM_Expire.wDate = GiftTranData.wGiftExpireDt;
            } else {
                GiftTranRedemptionLst = new DataList<GetGiftTranRedemptionResult>();
                ShowMessage(DialogType.Error, Lang.global_msgErrRecordNotFound + "\n" + _u.msg);
            }
        }

        private async void CalGiftTran_Agent() {
            SetCalGiftTran_AgentRp _rtn = __repository.SetCalGiftTran_Agent(
               new SetCalGiftTran_AgentRt() {
                   pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                   pEventDtlRid = SelectedEventDtlData.RowID
               }
           );

            if (_rtn.msg == "OK") {
                //ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //base.Run_CloseCommand();
                Load_GiftTranData();
                SelectedEventDtlData.RecordState = "Y";
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.ErrCode + "\n" + _rtn.msg + "\n" + _rtn);
            }
        }

        private async void Load_GiftTranRedemData() {
            GiftTranVoidRedemptionLst = new DataList<GetGiftTranRedemptionResult>();
            GetGiftTranRedemptionRp _u = await __repository.GetGiftTranRedemptionAsync(new GetGiftTranRedemptionRt() {
                pAgentCodeIn = GiftTranData.wAgentCodeIn, pEventDtlRid = GiftTranData.wEventDtlRid
            });
            if (_u.msg == "OK" && _u.wLst != null) {
                //RemarkDataList = new DataList<GetRemark_PLACEResult>((this.ParamIn as Model.RemarkDataModel).bData as List<GetRemark_PLACEResult>);
                GiftTranRedemptionLst = new DataList<GetGiftTranRedemptionResult>(_u.wLst);
            } else {
                GiftTranRedemptionLst = new DataList<GetGiftTranRedemptionResult>();
            }
        }

        private async void Load_EventGiftData() {

            GetEventGift_ByEventDtlRidRp _u = await __repository.GetEventGift_ByEventDtlRidAsync(new GetByRowIdRt() { RowID = SelectedEventDtlData.RowID });
            if (_u.msg == "OK") {
                EventGiftLst = _u.wLst.ToList();
            } else {
                EventGiftLst = new List<GetEventGift_ByEventDtlRidResult>();
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void SaveData() {
            long _wUpdBy = base.UpdateUserRid ?? 0;
            DateTime _wUpdDt = DateTime.UtcNow.AddHours(8);
            List<GetGiftTranRedemptionResult> _tmpGiftTranRedemptionLst = new List<GetGiftTranRedemptionResult>();

            foreach (GetGiftTranRedemptionResult item in GiftTranRedemptionLst) {
                if (item.RowID == 0) {
                    item.wUpdBy = _wUpdBy;
                    item.wUpdDt = _wUpdDt;
                }
                _tmpGiftTranRedemptionLst.Add(item);
            }
            foreach (GetGiftTranRedemptionResult item in GiftTranVoidRedemptionLst) {
                if (item.RowID == 0) {
                    item.wUpdBy = _wUpdBy;
                    item.wUpdDt = _wUpdDt;
                }
                _tmpGiftTranRedemptionLst.Add(item);
            }

            SetGiftTranRedemptionCentreRp _rtn = __repository.SetGiftTranRedemptionCentre(
                new SetGiftTranRedemptionCentreRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pGiftTranRedemptionData = _tmpGiftTranRedemptionLst.ToArray()
                }
            );

            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.ErrCode + "\n" + _rtn.msg + "\n" + _rtn);
            }
        }

        private void Add_Gift_Data(GetEventGift_ByEventDtlRidResult pItem) {

            //long _tmpRowID = EventGiftLst.Count == 0 ? 1 : EventGiftLst.OrderByDescending(o => o.RowID).FirstOrDefault().tmpRowID + 1;
            //if (EventGift_Data_Filter.GetChange().Count() > 0) {
            //    _tmpRowID = _tmpRowID + EventGift_Data_Filter.GetChange().Count();
            //}

            GiftTranRedemptionLst.Add(new GetGiftTranRedemptionResult() {
                RowID = 0,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wAgentCodeIn = GiftTranData.wAgentCodeIn,
                wEventDtlRid = GiftTranData.wEventDtlRid,
                wGiftName = pItem.wName,
                wGiftRid = pItem.wGiftRid,
                wIsVoid = 'N',
                wUpdBy = 0,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wValue = pItem.wValue
            });

            pItem.wQuantityBal--;
            GiftTranData.wUsedValue += pItem.wValue;
            ReCalGiftTranValueBal();
        }
        private void Del_Gift_Data(GetGiftTranRedemptionResult pItem) {

            if (GiftTranRedemptionLst != null) {
                if (pItem.RowID != 0) {
                    pItem.wIsVoid = 'Y';
                    GiftTranVoidRedemptionLst.Add(pItem);
                }

                //Void時加回EventGift存量
                GetEventGift_ByEventDtlRidResult _tmpEventGift = new GetEventGift_ByEventDtlRidResult();
                _tmpEventGift = EventGiftLst.Where(s => s.wGiftRid == pItem.wGiftRid).FirstOrDefault();
                _tmpEventGift.wQuantityBal++;

                //Void時加回Points
                GiftTranData.wUsedValue -= pItem.wValue;
                ReCalGiftTranValueBal();

                GiftTranRedemptionLst.Remove(pItem);
            }
        }

        private void ReCalGiftTranValueBal() {
            GiftTranData.wBalValue = GiftTranData.wGotValue - GiftTranData.wUsedValue;
        }

        #endregion
    }
}
