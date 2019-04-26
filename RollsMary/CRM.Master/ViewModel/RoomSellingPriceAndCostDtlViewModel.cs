using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class RoomSellingPriceAndCostDtlViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomSellingPriceAndCostDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository __repository;
        private GetHotelRoomPricingResult _oldHotelRoomPricingResult;
        #endregion private properties

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return this.__hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
            }
        }
        private Provider.HotelRoomSuggestionProvider __hotelroomProvider;
        public Provider.HotelRoomSuggestionProvider HotelroomProvider {
            get { return __hotelroomProvider; }
            set { Set<Provider.HotelRoomSuggestionProvider>(() => HotelroomProvider, ref __hotelroomProvider, value); }
        }

        private ObservableCollection<Option> __roomLst;
        public ObservableCollection<Option> RoomLst {
            get { return this.__roomLst; }
            set {
                Set(() => RoomLst, ref __roomLst, value);
                this.HotelroomProvider = new Provider.HotelRoomSuggestionProvider(value?.Select(roomLst => new Option { Key = roomLst.Key, Title = roomLst.Title }).ToList());
            }
        }
        private Option __selectedHotelRoom;
        public Option SelectedHotelRoom {
            get { return this.__selectedHotelRoom; }
            set {
                Set(() => SelectedHotelRoom, ref __selectedHotelRoom, value);
                RoomId = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private ObservableCollection<Option> __currencyList;
        public ObservableCollection<Option> CurrencyList {
            get { return this.__currencyList; }
            set {
                Set(() => CurrencyList, ref __currencyList, value);
            }
        }

        private long __hotelId;
        public long HotelId {
            get { return this.__hotelId; }
            set {
                Set(() => HotelId, ref __hotelId, value);
                LoadRoomDropDown();
                RaisePropertyChanged("RoomId");
            }
        }

        private long __roomId;
        public long RoomId {
            get { return this.__roomId; }
            set {
                Set(() => RoomId, ref __roomId, value);
            }
        }
        private bool __isEnableEdit;
        public bool IsEnableEdit {
            get { return this.__isEnableEdit; }
            set {
                Set(() => IsEnableEdit, ref __isEnableEdit, value);
            }
        }


        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    LoadStatus();
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });
                }
                return __spvm;
            }
        }

        private string __createdBy;
        public string CreatedBy {
            get { return this.__createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        private string __roomName;
        public string RoomName {
            get { return this.__roomName; }
            set {
                Set(() => RoomName, ref __roomName, value);
            }
        }
        private string __hotelName;
        public string HotelName {
            get { return this.__hotelName; }
            set {
                Set(() => HotelName, ref __hotelName, value);
            }
        }
        private bool __isEnableRoom;
        public bool IsEnableRoom {
            get { return this.__isEnableRoom; }
            set {
                Set(() => IsEnableRoom, ref __isEnableRoom, value);
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private GetHotelRoomPricingResult _HotelRoomPricingResult;
        public GetHotelRoomPricingResult HotelRoomPricingResult {
            get { return _HotelRoomPricingResult; }
            set {
                Set(() => HotelRoomPricingResult, ref _HotelRoomPricingResult, value);
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private DateTime? __wStartDate;
        public DateTime? wStartDate {
            get { return this.__wStartDate; }
            set {
                Set(() => wStartDate, ref __wStartDate, value);
            }
        }
        private DateTime? __wEndDate;
        public DateTime? wEndDate {
            get { return this.__wEndDate; }
            set {
                Set(() => wEndDate, ref __wEndDate, value);
            }
        }

        private bool __wIsSPeriod;
        public bool wIsSPeriod {
            get { return this.__wIsSPeriod; }
            set {
                Set(() => wIsSPeriod, ref __wIsSPeriod, value);
            }
        }
        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        private Option __selectedHotel;
        public Option SelectedHotel {
            get {
                return __selectedHotel;
            }
            set {
                Set(() => SelectedHotel, ref __selectedHotel, value);
                HotelId = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }
        public RoomSellingPriceAndCostDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTDTL;
            ModuleTitle = "ROOMSELLINGPRICEANDCOSTDTL";
            TitleName = Lang.typeROOMSELLINGPRICEANDCOSTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            HotelRoomPricingResult = new GetHotelRoomPricingResult();
            _oldHotelRoomPricingResult = new GetHotelRoomPricingResult();
            LoadHotelDropDown();
            LoadStatus();
            HotelRoomPricingResult.wStatus = (char)Status.Active;
            IsActive = true;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                IsEnableEdit = false;
                GetHotelRoomPricingResult _hotelRoomPricingResult = ParamIn.bData as GetHotelRoomPricingResult;
                _oldHotelRoomPricingResult = ParamIn.bData as GetHotelRoomPricingResult;
                if (_hotelRoomPricingResult != null) {
                    if (_hotelRoomPricingResult.wStatus.Equals((char)Status.Terminate)) {
                        IsActive = false;
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    HotelId = _hotelRoomPricingResult.wHotelRid;
                    HotelRoomPricingResult.RowID = _hotelRoomPricingResult.RowID;
                    HotelRoomPricingResult.wCrtBy = _hotelRoomPricingResult.wCrtBy;
                    HotelRoomPricingResult.wCrtDt = _hotelRoomPricingResult.wCrtDt;
                    HotelRoomPricingResult.wCurrCode = _hotelRoomPricingResult.wCurrCode;
                    HotelRoomPricingResult.wHotelName = _hotelRoomPricingResult.wHotelName;
                    HotelRoomPricingResult.wMonBreakfastPrice = _hotelRoomPricingResult.wMonBreakfastPrice;
                    HotelRoomPricingResult.wMonRoomCost = _hotelRoomPricingResult.wMonRoomCost;
                    HotelRoomPricingResult.wMonRoomPrice = _hotelRoomPricingResult.wMonRoomPrice;
                    HotelRoomPricingResult.wMonExtraBedPrice = _hotelRoomPricingResult.wMonExtraBedPrice;
                    HotelRoomPricingResult.wTueBreakfastPrice = _hotelRoomPricingResult.wTueBreakfastPrice;
                    HotelRoomPricingResult.wTueRoomCost = _hotelRoomPricingResult.wTueRoomCost;
                    HotelRoomPricingResult.wTueRoomPrice = _hotelRoomPricingResult.wTueRoomPrice;
                    HotelRoomPricingResult.wTueExtraBedPrice = _hotelRoomPricingResult.wTueExtraBedPrice;
                    HotelRoomPricingResult.wWedBreakfastPrice = _hotelRoomPricingResult.wWedBreakfastPrice;
                    HotelRoomPricingResult.wWedRoomCost = _hotelRoomPricingResult.wWedRoomCost;
                    HotelRoomPricingResult.wWedRoomPrice = _hotelRoomPricingResult.wWedRoomPrice;
                    HotelRoomPricingResult.wWedExtraBedPrice = _hotelRoomPricingResult.wWedExtraBedPrice;
                    HotelRoomPricingResult.wThuBreakfastPrice = _hotelRoomPricingResult.wThuBreakfastPrice;
                    HotelRoomPricingResult.wThuRoomCost = _hotelRoomPricingResult.wThuRoomCost;
                    HotelRoomPricingResult.wThuRoomPrice = _hotelRoomPricingResult.wThuRoomPrice;
                    HotelRoomPricingResult.wThuExtraBedPrice = _hotelRoomPricingResult.wThuExtraBedPrice;
                    HotelRoomPricingResult.wFriBreakfastPrice = _hotelRoomPricingResult.wFriBreakfastPrice;
                    HotelRoomPricingResult.wFriRoomCost = _hotelRoomPricingResult.wFriRoomCost;
                    HotelRoomPricingResult.wFriRoomPrice = _hotelRoomPricingResult.wFriRoomPrice;
                    HotelRoomPricingResult.wFriExtraBedPrice = _hotelRoomPricingResult.wFriExtraBedPrice;
                    HotelRoomPricingResult.wSatBreakfastPrice = _hotelRoomPricingResult.wSatBreakfastPrice;
                    HotelRoomPricingResult.wSatRoomCost = _hotelRoomPricingResult.wSatRoomCost;
                    HotelRoomPricingResult.wSatRoomPrice = _hotelRoomPricingResult.wSatRoomPrice;
                    HotelRoomPricingResult.wSatExtraBedPrice = _hotelRoomPricingResult.wSatExtraBedPrice;
                    HotelRoomPricingResult.wSunBreakfastPrice = _hotelRoomPricingResult.wSunBreakfastPrice;
                    HotelRoomPricingResult.wSunRoomCost = _hotelRoomPricingResult.wSunRoomCost;
                    HotelRoomPricingResult.wSunRoomPrice = _hotelRoomPricingResult.wSunRoomPrice;
                    HotelRoomPricingResult.wSunExtraBedPrice = _hotelRoomPricingResult.wSunExtraBedPrice;
                    HotelRoomPricingResult.wHotelName = _hotelRoomPricingResult.wHotelName;
                    HotelRoomPricingResult.wRecordCount = _hotelRoomPricingResult.wRecordCount;
                    HotelRoomPricingResult.wSeqNo = _hotelRoomPricingResult.wSeqNo;
                    HotelRoomPricingResult.wStatus = _hotelRoomPricingResult.wStatus;
                    wStartDate = _hotelRoomPricingResult.wStartDt;
                    wEndDate = _hotelRoomPricingResult.wEndDt;
                    wIsSPeriod = _hotelRoomPricingResult.wIsSpecialDate == 'Y';
                    HotelRoomPricingResult.wUpdBy = _hotelRoomPricingResult.wUpdBy;
                    HotelRoomPricingResult.wUpdDt = _hotelRoomPricingResult.wUpdDt;
                    RoomId = _hotelRoomPricingResult.wHotelRoomRid;
                    TitleName = string.Format("{0} - {1} - {2}", HotelRoomPricingResult.wHotelName, HotelRoomPricingResult.wHotelName, ((DateTime)wStartDate).ToShortDateString());

                    UcUpdatedbyVM.wUpdByCName = _hotelRoomPricingResult.wUpdByCName;
                    UcUpdatedbyVM.wUpdDt = _hotelRoomPricingResult.wUpdDt;
                    UcUpdatedbyVM.wCreateDate = _hotelRoomPricingResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = _hotelRoomPricingResult.wCreatedByCName;
                    UcUpdatedbyVM.IsShow = true;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsEnableEdit = true;
                ObservableCollection<GetHotelRoomPricingResult> record = ParamIn.bData as ObservableCollection<GetHotelRoomPricingResult>;
                if (record != null && record.Count > 0)
                    HotelRoomPricingResult.wSeqNo = record.Max(obj => obj.wSeqNo) + 1;// (from obj in record select obj.wSeqNo).fir
                else {
                    HotelRoomPricingResult.wSeqNo = 1;
                }
                HotelRoomPricingResult.wCurrCode = "HKD";
                HotelRoomPricingResult.wStatus = 'A';
                _oldHotelRoomPricingResult.wCurrCode = HotelRoomPricingResult.wCurrCode;
                _oldHotelRoomPricingResult.wStatus = HotelRoomPricingResult.wStatus;
                _oldHotelRoomPricingResult.wSeqNo = HotelRoomPricingResult.wSeqNo;
                _oldHotelRoomPricingResult.wIsSpecialDate = 'N';
                wStartDate = DateTime.Now;
                wEndDate = DateTime.Now;
            }
            //HotelResultData.wCrtDt = DateTime.Now;

            LoadCurrencyDropDown();
            CreatedBy = LoginInfo.wUserId;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(HotelRoomPricingResult.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(HotelRoomPricingResult.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            HotelRoomPricingResult = new GetHotelRoomPricingResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (!wIsSPeriod) {
                wEndDate = null;
            }
            //酒店名稱
            if (SelectedHotel == null) {
                if (!string.IsNullOrWhiteSpace(HotelName) && HotelLst != null && HotelLst.Count > 0) {
                    if (HotelLst.Where(obj => obj.Title == HotelName).ToList().Count == 0) {
                        HotelName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotelName)));
                        return false;
                    } else {
                        SelectedHotel = HotelLst.Where(dl => dl.Title == HotelName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(HotelName) && (HotelLst == null || HotelLst.Count == 0)) {
                    HotelName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wHotelName)));
                    return false;
                }
            }
            //房間類型
            if (SelectedHotelRoom == null) {
                if (!string.IsNullOrWhiteSpace(RoomName) && RoomLst != null && RoomLst.Count > 0) {
                    if (RoomLst.Where(obj => obj.Title == RoomName).ToList().Count == 0) {
                        RoomName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtRoom)));
                        return false;
                    } else {
                        SelectedHotelRoom = RoomLst.Where(dl => dl.Title == RoomName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RoomName) && (RoomLst == null || RoomLst.Count == 0)) {
                    RoomName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.txtRoom)));
                    return false;
                }
            }
            if (!(HotelId > 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wHotelName));
                return false;
            } else if (!(RoomId > 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtRoom));
                return false;
            } else if (string.IsNullOrWhiteSpace(wStartDate.ToString())) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStartDate));
                return false;
            } else if ((wIsSPeriod) && (string.IsNullOrWhiteSpace(wEndDate.ToString()))) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEndDate));
                return false;
            } else if ((wIsSPeriod) && (DateTime.Compare((DateTime)wStartDate, (DateTime)wEndDate) > 0)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, Lang.wStartDate));
                return false;
            } else if (string.IsNullOrWhiteSpace(HotelRoomPricingResult.wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.msgCurrencyError));
                return false;
            }

            if (wIsSPeriod) {
                GetHotelRoomPricingResult getHotelRoomPricingResult = GetRecord();
                if (getHotelRoomPricingResult != null) {
                    ShowMessage(DialogType.Caution, string.Format("{0} : {1}  -  {2} {3} {0} : {4}  -  {5} {6}", Lang.wSpecialPeriod,
                       getHotelRoomPricingResult.wStartDt.ToShortDateString(), ((DateTime)getHotelRoomPricingResult.wEndDt).ToShortDateString(), Lang.wAnd,
                       ((DateTime)wStartDate).ToShortDateString(), ((DateTime)wEndDate).ToShortDateString(),
                       Lang.global_msgInfoCannotBeExistedAtTheSameTime));
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }

        private GetHotelRoomPricingResult GetRecord() {
            GetHotelRoomPricingRt _rt = new GetHotelRoomPricingRt() {
                pwStatus = ' ',
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelRoomPricingRp _u = __repository.GetHotelRoomPricing(_rt);
            if (_u != null && _u.wLst.Length > 0) {
                return (_u.wLst.FirstOrDefault(hr => hr.wHotelRoomRid == RoomId && hr.wIsSpecialDate == 'Y' && hr.wStatus == 'A' &&
                DateTime.Compare(hr.wStartDt, (DateTime)wEndDate) <= 0 && DateTime.Compare((DateTime)hr.wEndDt, (DateTime)wStartDate) >= 0
                && hr.RowID != HotelRoomPricingResult.RowID));
            }
            return null;
        }

        public override void Run_SaveCommand() {
            try {
                if (wEndDate != null)
                    HotelRoomPricingResult.wEndDt = (DateTime)wEndDate;

                List<SetHotelRoomPricingResult> list = new List<SetHotelRoomPricingResult>();
                list.Add(
                     new SetHotelRoomPricingResult {
                         RowID = HotelRoomPricingResult.RowID,
                         wHotelRoomRid = RoomId,
                         wCrtBy = HotelRoomPricingResult.wCrtBy,
                         wCrtDt = HotelRoomPricingResult.wCrtDt,
                         wCurrCode = HotelRoomPricingResult.wCurrCode,
                         wEndDate = HotelRoomPricingResult.wEndDt,
                         wStartDate = (DateTime)wStartDate,
                         wMonBreakfastPrice = HotelRoomPricingResult.wMonBreakfastPrice,
                         wMonRoomCost = HotelRoomPricingResult.wMonRoomCost,
                         wMonRoomPrice = HotelRoomPricingResult.wMonRoomPrice,
                         wMonExtraBedPrice = HotelRoomPricingResult.wMonExtraBedPrice,
                         wTueBreakfastPrice = HotelRoomPricingResult.wTueBreakfastPrice,
                         wTueRoomCost = HotelRoomPricingResult.wTueRoomCost,
                         wTueRoomPrice = HotelRoomPricingResult.wTueRoomPrice,
                         wTueExtraBedPrice = HotelRoomPricingResult.wTueExtraBedPrice,
                         wWedBreakfastPrice = HotelRoomPricingResult.wWedBreakfastPrice,
                         wWedRoomCost = HotelRoomPricingResult.wWedRoomCost,
                         wWedRoomPrice = HotelRoomPricingResult.wWedRoomPrice,
                         wWedExtraBedPrice = HotelRoomPricingResult.wWedExtraBedPrice,
                         wThuBreakfastPrice = HotelRoomPricingResult.wThuBreakfastPrice,
                         wThuRoomCost = HotelRoomPricingResult.wThuRoomCost,
                         wThuRoomPrice = HotelRoomPricingResult.wThuRoomPrice,
                         wThuExtraBedPrice = HotelRoomPricingResult.wThuExtraBedPrice,
                         wFriBreakfastPrice = HotelRoomPricingResult.wFriBreakfastPrice,
                         wFriRoomCost = HotelRoomPricingResult.wFriRoomCost,
                         wFriRoomPrice = HotelRoomPricingResult.wFriRoomPrice,
                         wFriExtraBedPrice = HotelRoomPricingResult.wFriExtraBedPrice,
                         wSatBreakfastPrice = HotelRoomPricingResult.wSatBreakfastPrice,
                         wSatRoomCost = HotelRoomPricingResult.wSatRoomCost,
                         wSatRoomPrice = HotelRoomPricingResult.wSatRoomPrice,
                         wSatExtraBedPrice = HotelRoomPricingResult.wSatExtraBedPrice,
                         wSunBreakfastPrice = HotelRoomPricingResult.wSunBreakfastPrice,
                         wSunRoomCost = HotelRoomPricingResult.wSunRoomCost,
                         wSunRoomPrice = HotelRoomPricingResult.wSunRoomPrice,
                         wSunExtraBedPrice = HotelRoomPricingResult.wSunExtraBedPrice,
                         wSeqNo = HotelRoomPricingResult.wSeqNo,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                         wStatus = HotelRoomPricingResult.wStatus,
                         wIsSpecialDate = wIsSPeriod ? 'Y' : 'N'
                     });

                SetHotelRoomPricingRt _rt = new SetHotelRoomPricingRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = list.ToArray();
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetHotelRoomPricing(_rt, ParamIn.bActionType);
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRoomSellingPriceAndCost();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetHotelRoomPricingResult result = _oldHotelRoomPricingResult;
                List<SetHotelRoomPricingResult> list = new List<SetHotelRoomPricingResult>();
                list.Add(
                    new SetHotelRoomPricingResult {
                        RowID = result.RowID,
                        wHotelRoomRid = result.wHotelRoomRid,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wIsSpecialDate = result.wIsSpecialDate,
                        wStatus = result.wStatus
                    });
                SetHotelRoomPricingRt rt = new SetHotelRoomPricingRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetHotelRoomPricing(rt, ActionType.DELETE);
                if (__repository.SetHotelRoomPricing(rt, ActionType.DELETE).msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "HotelRoomPrice Delete", ex.Message));
            }
        }
        #endregion
        #endregion
        private bool CompareRoomSellingPriceAndCost() {
            char IsSpecialPeriod = wIsSPeriod == true ? 'Y' : 'N';
            if (HotelRoomPricingResult.wCurrCode != _oldHotelRoomPricingResult.wCurrCode)
                return true;
            if (HotelId != _oldHotelRoomPricingResult.wHotelRid)
                return true;
            if (RoomId != _oldHotelRoomPricingResult.wHotelRoomRid)
                return true;
            else if (IsSpecialPeriod != _oldHotelRoomPricingResult.wIsSpecialDate)
                return true;
            else if (HotelRoomPricingResult.wStatus != _oldHotelRoomPricingResult.wStatus)
                return true;
            else if (wStartDate != null && wStartDate != _oldHotelRoomPricingResult.wStartDt)
                return true;
            else if (HotelRoomPricingResult.wMonRoomPrice != _oldHotelRoomPricingResult.wMonRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wMonBreakfastPrice != _oldHotelRoomPricingResult.wMonBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wMonRoomCost != _oldHotelRoomPricingResult.wMonRoomCost)
                return true;

            else if (HotelRoomPricingResult.wThuBreakfastPrice != _oldHotelRoomPricingResult.wThuBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wThuRoomCost != _oldHotelRoomPricingResult.wThuRoomCost)
                return true;
            else if (HotelRoomPricingResult.wThuRoomPrice != _oldHotelRoomPricingResult.wThuRoomPrice)
                return true;

            else if (HotelRoomPricingResult.wTueBreakfastPrice != _oldHotelRoomPricingResult.wTueBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wTueRoomCost != _oldHotelRoomPricingResult.wTueRoomCost)
                return true;
            else if (HotelRoomPricingResult.wTueRoomPrice != _oldHotelRoomPricingResult.wTueRoomPrice)
                return true;

            else if (HotelRoomPricingResult.wWedBreakfastPrice != _oldHotelRoomPricingResult.wWedBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wWedRoomCost != _oldHotelRoomPricingResult.wWedRoomCost)
                return true;
            else if (HotelRoomPricingResult.wWedRoomPrice != _oldHotelRoomPricingResult.wWedRoomPrice)
                return true;

            else if (HotelRoomPricingResult.wFriBreakfastPrice != _oldHotelRoomPricingResult.wFriBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wFriRoomCost != _oldHotelRoomPricingResult.wFriRoomCost)
                return true;
            else if (HotelRoomPricingResult.wFriRoomPrice != _oldHotelRoomPricingResult.wFriRoomPrice)
                return true;

            else if (HotelRoomPricingResult.wSatBreakfastPrice != _oldHotelRoomPricingResult.wSatBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wSatRoomCost != _oldHotelRoomPricingResult.wSatRoomCost)
                return true;
            else if (HotelRoomPricingResult.wSatRoomPrice != _oldHotelRoomPricingResult.wSatRoomPrice)
                return true;

            else if (HotelRoomPricingResult.wSunBreakfastPrice != _oldHotelRoomPricingResult.wSunBreakfastPrice)
                return true;
            else if (HotelRoomPricingResult.wSunRoomCost != _oldHotelRoomPricingResult.wSunRoomCost)
                return true;
            else if (HotelRoomPricingResult.wSunRoomPrice != _oldHotelRoomPricingResult.wSunRoomPrice)
                return true;
            else if (HotelRoomPricingResult.wMonExtraBedPrice != _oldHotelRoomPricingResult.wMonExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wTueExtraBedPrice != _oldHotelRoomPricingResult.wTueExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wWedExtraBedPrice != _oldHotelRoomPricingResult.wWedExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wThuExtraBedPrice != _oldHotelRoomPricingResult.wThuExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wFriExtraBedPrice != _oldHotelRoomPricingResult.wFriExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wSatExtraBedPrice != _oldHotelRoomPricingResult.wSatExtraBedPrice)
                return true;
            else if (HotelRoomPricingResult.wSunExtraBedPrice != _oldHotelRoomPricingResult.wSunExtraBedPrice)
                return true;

            return false;
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRoomDropDown() {
            if (HotelId > 0) {
                ObservableCollection<Option> _roomLst = new ObservableCollection<Option>();
                List<GetHotelRoom_MasterResult> _hotelRoomLst = new List<GetHotelRoom_MasterResult>();
                _roomLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetHotelRoomRt _rt = new GetHotelRoomRt() {
                    pStatus = 'A',
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = 1,
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                };
                GetHotelRoomRp _u = __repository.GetHotelRoom(_rt);
                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    _hotelRoomLst = _u.wLst.Where(hr => hr.wHotelRid == HotelId).ToList();
                    foreach (GetHotelRoom_MasterResult item in _hotelRoomLst) {
                        _roomLst.Add(new Option { Title = item.wHotelEname + " - " + item.wName, Key = item.RowID.ToString() });
                    }
                    RoomLst = _roomLst;
                    if (RoomLst.Count > 0) {
                        IsEnableRoom = IsEnableEdit;
                    }
                    if (RoomId > 0 && RoomLst != null && RoomLst.Count > 0)
                        SelectedHotelRoom = RoomLst.Where(obj => obj.Key == RoomId.ToString()).FirstOrDefault();
                }
            }
        }

        private async void LoadHotelDropDown() {
            ObservableCollection<Option> _hotelLst = new ObservableCollection<Option>();
            _hotelLst.Add(new Option { Title = string.Empty, Key = "0" });
            GetHotelRt _rt = new GetHotelRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelRp _u = await __repository.GetHotelAsync(_rt);

            if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                foreach (GetHotel_MasterResult item in _u.wLst) {
                    _hotelLst.Add(new Option { Title = item.wHotelCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
                HotelLst = new ObservableCollection<Option>(from i in _hotelLst orderby i.Title select i);
            }
            if (HotelLst != null && HotelLst.Count > 0 && HotelId > 0) {
                SelectedHotel = HotelLst.Where(obj => obj.Key == HotelId.ToString()).FirstOrDefault();
            }
        }

        private void LoadCurrencyDropDown() {
            ObservableCollection<Option> _curencyList = new ObservableCollection<Option>();
            GetHotelRoomPricingRt _rt = new GetHotelRoomPricingRt() { bIp = LoginInfo.wCurrentIp };
            _curencyList.Add(new Option { Title = string.Empty, Key = "0" });
            CurrencyLst = Helper.Utils.GetLookupList("CURRENCY", false);
        }


    }
}
