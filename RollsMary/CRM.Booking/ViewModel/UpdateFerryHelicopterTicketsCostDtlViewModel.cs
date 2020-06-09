using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace CRM.Booking.ViewModel {
    public class UpdateFerryHelicopterTicketsCostDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UpdateFerryHelicopterTicketsCostDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IBookingRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetUpdateFerryHelicopterTicketsCostResult __oldTicketPriceCostResult = new GetUpdateFerryHelicopterTicketsCostResult { wStatus = 'A' };
        private GetUpdateFerryHelicopterTicketsCostResult __ticketPriceCostResult;
        public GetUpdateFerryHelicopterTicketsCostResult TicketPriceCostResult {
            get { return __ticketPriceCostResult ?? (__ticketPriceCostResult = new GetUpdateFerryHelicopterTicketsCostResult { wStatus = 'A' }); }
            set { Set(() => TicketPriceCostResult, ref __ticketPriceCostResult, value); }
        }

        private ObservableCollection<Option> __ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return __ticketTypeLst; }
            set { Set(() => TicketTypeLst, ref __ticketTypeLst, value); }
        }

        private ObservableCollection<Option> __ferryClassLst;
        public ObservableCollection<Option> FerryClassLst {
            get { return __ferryClassLst; }
            set { Set(() => FerryClassLst, ref __ferryClassLst, value); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __ferryCostWayLst;
        public ObservableCollection<Option> FerryCostWayLst {
            get { return __ferryCostWayLst; }
            set { Set(() => FerryCostWayLst, ref __ferryCostWayLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedTicketType;
        public Option SelectedTicketType {
            get { return __selectedTicketType; }
            set {
                Set(() => SelectedTicketType, ref __selectedTicketType, value);
                TicketType = (value?.Key).IsNull(string.Empty);
            }
        }

        private string __ticketType;
        public string TicketType {
            get { return __ticketType; }
            set { Set(() => TicketType, ref __ticketType, value); }
        }

        private string __costWay;
        public string CostWay {
            get { return __costWay; }
            set {
                Set(() => CostWay, ref __costWay, value);
                if (IsFerry) {
                    switch (value) {
                        case "FT":
                            IsShow = true;
                            IsStartEndDate = true;
                            IsShowMsg = false;
                            IsType3AND4 = false;
                            IsType1 = true;
                            IsShowRoute = true;
                            IsType5 = false;
                            IsTypeCT = false;
                            wSellPrice = 0;
                            wRebatePrice = 0;
                            break;
                        case "NF":
                            IsShow = false;
                            IsStartEndDate = false;
                            IsShowMsg = true;
                            IsType3AND4 = false;
                            IsType1 = false;
                            IsShowRoute = false;
                            IsType5 = false;
                            IsTypeCT = false;
                            wRate = 0;
                            wTax = 0;
                            wSellPrice = 0;
                            wRebatePrice = 0;
                            break;
                        case "ME":
                            IsShow = true;
                            IsStartEndDate = true;
                            IsShowMsg = false;
                            IsType3AND4 = true;
                            IsType1 = false;
                            IsShowRoute = false;
                            IsType5 = false;
                            IsTypeCT = false;
                            wRate = 0;
                            wTax = 0;
                            wSellPrice = 0;
                            wRebatePrice = 0;
                            break;
                        case "DP":
                            IsShow = false;
                            IsStartEndDate = true;
                            IsShowMsg = false;
                            IsType3AND4 = true;
                            IsType1 = false;
                            IsShowRoute = true;
                            IsType5 = true;
                            IsTypeCT = false;
                            wRate = 0;
                            wTax = 0;
                            wRebatePrice = 0;
                            break;
                        case "RR":
                            IsShow = false;
                            IsStartEndDate = true;
                            IsShowMsg = false;
                            IsType3AND4 = false;
                            IsType1 = false;
                            IsShowRoute = false;
                            IsType5 = false;
                            IsTypeCT = true;
                            wSellPrice = 0;
                            wRate = 0;
                            wTax = 0;
                            break;
                        case "0":
                            IsShow = false;
                            IsStartEndDate = false;
                            IsShowMsg = false;
                            IsType3AND4 = false;
                            IsType1 = false;
                            IsShowRoute = false;
                            IsType5 = false;
                            IsTypeCT = false;
                            wRate = 0;
                            wTax = 0;
                            wSellPrice = 0;
                            wRebatePrice = 0;
                            break;
                        default:
                            IsShow = false;
                            IsShowMsg = false;
                            IsType3AND4 = false;
                            IsType1 = false;
                            IsShowRoute = false;
                            IsType5 = false;
                            IsTypeCT = false;
                            wRate = 0;
                            wTax = 0;
                            wSellPrice = 0;
                            wRebatePrice = 0;
                            break;
                    }
                } else {
                    IsShow = false;
                    IsStartEndDate = false;
                    IsType3AND4 = false;
                    IsType5 = false;
                }
            }
        }

        private string __wCurrCode;
        public string wCurrCode {
            get { return __wCurrCode; }
            set { Set(() => wCurrCode, ref __wCurrCode, value); }
        }

        private bool __isStartEndDate;
        public bool IsStartEndDate {
            get { return __isStartEndDate; }
            set { Set(() => IsStartEndDate, ref __isStartEndDate, value); }
        }

        private DateTime? __wStartDate;
        public DateTime? wStartDate {
            get { return __wStartDate; }
            set { Set(() => wStartDate, ref __wStartDate, value); }
        }

        private DateTime? __wEndDate;
        public DateTime? wEndDate {
            get { return __wEndDate == DateTime.MinValue ? null : __wEndDate; }
            set { Set(() => wEndDate, ref __wEndDate, value); }
        }

        private string __requiredMark;
        public string RequiredMark {
            get { return __requiredMark; }
            set { Set(() => RequiredMark, ref __requiredMark, value); }
        }

        private decimal __wSellPrice;
        public decimal wSellPrice {
            get { return __wSellPrice; }
            set { Set(() => wSellPrice, ref __wSellPrice, value); }
        }

        private decimal __wRebatePrice;
        public decimal wRebatePrice {
            get { return __wRebatePrice; }
            set { Set(() => wRebatePrice, ref __wRebatePrice, value); }
        }

        private decimal __wSellAmt;
        public decimal wSellAmt {
            get { return __wSellAmt; }
            set { Set(() => wSellAmt, ref __wSellAmt, value); }
        }

        private decimal __wTax;
        public decimal wTax {
            get { return __wTax; }
            set { Set(() => wTax, ref __wTax, value); }
        }

        private decimal __wRate;
        public decimal wRate {
            get { return __wRate; }
            set { Set(() => wRate, ref __wRate, value); }
        }

        private string __ticketTypeName;
        public string TicketTypeName {
            get { return __ticketTypeName; }
            set { Set(() => TicketTypeName, ref __ticketTypeName, value); }
        }

        private bool __isType1;
        public bool IsType1 {
            get { return __isType1; }
            set { Set(() => IsType1, ref __isType1, value); }
        }

        private bool __isType5;
        public bool IsType5 {
            get { return __isType5; }
            set { Set(() => IsType5, ref __isType5, value); }
        }

        private bool __isType3AND4;
        public bool IsType3AND4 {
            get { return __isType3AND4; }
            set { Set(() => IsType3AND4, ref __isType3AND4, value); }
        }

        private bool __isTypeCT;
        public bool IsTypeCT {
            get { return __isTypeCT; }
            set { Set(() => IsTypeCT, ref __isTypeCT, value); }
        }

        private bool __isShowRoute;
        public bool IsShowRoute {
            get { return __isShowRoute; }
            set { Set(() => IsShowRoute, ref __isShowRoute, value); }
        }

        private bool __isShow;
        public bool IsShow {
            get { return __isShow; }
            set { Set(() => IsShow, ref __isShow, value); }
        }

        private bool __isShowMsg;
        public bool IsShowMsg {
            get { return __isShowMsg; }
            set { Set(() => IsShowMsg, ref __isShowMsg, value); }
        }

        private bool __isFerry;
        public bool IsFerry {
            get { return __isFerry; }
            set { Set(() => IsFerry, ref __isFerry, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public UpdateFerryHelicopterTicketsCostDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UPDATETICKETCOSTSDTL;
            ModuleTitle = "UPDATETICKETCOSTSDTL";
            TitleName = Lang.typeUPDATETICKETSCOSTDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            if (ParamIn?.bFunctionCd == ViewModelCode.UPDATEHELITICKETCOSTS) {
                IsFerry = false;
                RequiredMark = "";
                FunctionCd = ViewModelCode.UPDATEHELITICKETCOSTSDTL;
                ModuleTitle = "UPDATEHELITICKETCOSTSDTL";
            } else {
                IsFerry = true;
                RequiredMark = "*";
                FunctionCd = ViewModelCode.UPDATETICKETCOSTSDTL;
                ModuleTitle = "UPDATETICKETCOSTSDTL";
            }

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                wCurrCode = SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == LoginInfo.wServiceCounterRid)?.wCurrCode;
                wCurrCode = wCurrCode.IsNull("HKD");
                __oldTicketPriceCostResult.wCurrCode = wCurrCode;

            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                __oldTicketPriceCostResult = (GetUpdateFerryHelicopterTicketsCostResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                if (__oldTicketPriceCostResult != null) {
                    TicketPriceCostResult.RowID = __oldTicketPriceCostResult.RowID;
                    TicketPriceCostResult.wRouteID = __oldTicketPriceCostResult.wRouteID;
                    TicketPriceCostResult.wVehicleType = __oldTicketPriceCostResult.wVehicleType;
                    TicketPriceCostResult.wFerryClass = __oldTicketPriceCostResult.wFerryClass;
                    TicketPriceCostResult.wStatus = __oldTicketPriceCostResult.wStatus;

                    wStartDate = __oldTicketPriceCostResult.wStartDate;
                    wEndDate = __oldTicketPriceCostResult.wEndDate;
                    TicketType = __oldTicketPriceCostResult.wTicType;
                    CostWay = __oldTicketPriceCostResult.wCalculateCostWay;
                    wSellAmt = __oldTicketPriceCostResult.wSellingAmt;
                    wRate = __oldTicketPriceCostResult.wRate;
                    wTax = __oldTicketPriceCostResult.wTax;
                    wSellPrice = __oldTicketPriceCostResult.wPrice;
                    wRebatePrice = __oldTicketPriceCostResult.wRebatePrice;
                    wCurrCode = __oldTicketPriceCostResult.wCurrCode;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldTicketPriceCostResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldTicketPriceCostResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldTicketPriceCostResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldTicketPriceCostResult.wUpdByCName;

                    this.IsActive = __oldTicketPriceCostResult.wStatus == 'A';

                    if (!IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            SelectedTicketType = TicketTypeLst?.FirstOrDefault(item => item.Key == TicketType);

            this.IsInitState = false;
            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //船票種類
            if (SelectedTicketType == null && !string.IsNullOrWhiteSpace(TicketTypeName)) {
                SelectedTicketType = TicketTypeLst?.FirstOrDefault(item => item.Title == TicketTypeName);
                if (SelectedTicketType == null) {
                    TicketTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wFerryTicketType));
                    return false;
                }
            }

            if (IsFerry) {
                if (SelectedTicketType == null) {
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, Lang.wFerryTicketType));
                    return false;
                } else if (wStartDate == null && IsStartEndDate && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStartDate));
                    return false;
                } else if (wEndDate == null && IsStartEndDate && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEndDate));
                    return false;
                } else if (wEndDate != null && wStartDate > wEndDate && IsStartEndDate && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, Lang.wEndDate));
                    return false;
                } else if (!IsType3AND4 && wTax < 0 && IsShow && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wTax));
                    return false;
                } else if (TicketPriceCostResult.wRouteID <= 0 && IsShowRoute && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wRoute));
                    return false;
                } else if (IsType3AND4 && wSellAmt <= 0 && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCost));
                    return false;
                } else if (string.IsNullOrWhiteSpace(TicketPriceCostResult.wFerryClass) && !IsType5 && !IsShowMsg && !IsTypeCT) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wTravalClass));
                    return false;
                } else if (string.IsNullOrWhiteSpace(wCurrCode) && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrCode));
                    return false;
                } else if (CostWay == "DP" && wSellPrice < 1 && IsType5 && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wPrice));
                    return false;
                } else if (IsTypeCT && wRebatePrice < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wRebatePrice));
                    return false;
                } else if (CostWay == "NF" && IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.wMsgNoCal, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " ")));
                    return false;
                }
            } else {
                if (wStartDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStartDate));
                    return false;
                } else if (wEndDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEndDate));
                    return false;
                } else if (wEndDate != null && wStartDate > wEndDate) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, Lang.wEndDate));
                    return false;
                } else if (TicketPriceCostResult.wRouteID <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wRoute));
                    return false;
                } else if (wSellAmt <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wSellingPrice));
                    return false;
                } else if (string.IsNullOrWhiteSpace(wCurrCode)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrCode));
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetUpdateFerryHelicopterTicketsCostRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = IsFerry ? new[] {
                        new SetUpdateFerryHelicopterTicketsCostResult {
                            RowID = TicketPriceCostResult.RowID,
                            wRouteID = TicketPriceCostResult.wRouteID,
                            wVehicleType = "FERRY",
                            wStartDate = wStartDate ?? DateTime.MinValue.Date,
                            wEndDate = wEndDate ?? DateTime.MaxValue.Date,
                            wTicketType = TicketType,
                            wClassCd = TicketPriceCostResult.wFerryClass.IsNull(string.Empty),
                            wSellingAmt = IsType3AND4 ? wSellAmt : 0,
                            wTax = wTax,
                            wRate = wRate,
                            wPrice = wSellPrice,
                            wRebatePrice = wRebatePrice,
                            wStatus = TicketPriceCostResult.wStatus,
                            wCalculateCostWay = CostWay,
                            wCurrCode = wCurrCode,
                            wUpdBy = pUpdBy,
                            wUpdDt = DateTime.Now,
                        }
                    } : new[] {
                        new SetUpdateFerryHelicopterTicketsCostResult {
                            RowID = TicketPriceCostResult.RowID,
                            wRouteID = TicketPriceCostResult.wRouteID,
                            wVehicleType = "HELI",
                            wStartDate = wStartDate ?? DateTime.MinValue.Date,
                            wEndDate = wEndDate ?? DateTime.MaxValue.Date,
                            wTicketType = string.Empty,
                            wClassCd = string.Empty,
                            wSellingAmt = wSellAmt,
                            wTax = 0,
                            wRate = 0,
                            wStatus = TicketPriceCostResult.wStatus,
                            wCurrCode = wCurrCode,
                            wUpdBy = pUpdBy,
                            wUpdDt = DateTime.Now
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetUpdateFerryHelicopterTicketsCost(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Update Ticket Cost", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        Run_CloseCommand();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Update Ticket Cost", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTicketPriceCostDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _routeLst = null;
                ObservableCollection<Option> _ticketTypeLst = null;
                ObservableCollection<Option> _ferryClassLst = null;
                ObservableCollection<Option> _ferryCostWayLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _routeLst = this.LoadRouteLst(),
                        () => _ticketTypeLst = IsFerry ? Helper.Utils.GetLookupList("FERRY_TICKET_TYPE") : null,
                        () => _ferryClassLst = IsFerry ? Helper.Utils.GetLookupList("FERRY_CLASS") : null,
                        () => _ferryCostWayLst = IsFerry ? Helper.Utils.GetLookupList("SHIP_TICKET_COSTING", true, false) : null,
                        () => _currencyLst = Helper.Utils.GetLookupList("CURRENCY", false),
                        () => _statusLst = Helper.Utils.GetLookupList("COMMON_STATUS"));
                });

                RouteLst = _routeLst;
                TicketTypeLst = _ticketTypeLst;
                FerryClassLst = _ferryClassLst;
                FerryCostWayLst = _ferryCostWayLst;
                CurrencyLst = _currencyLst;
                StatusLst = _statusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadRouteLst() {
            var _rt = new GetRouteRt {
                pStatus = "",
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoute(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            if (IsFerry) {
                _lst.AddRange(_rp.wLst?.Where(item => string.Compare(item.wVehicle, "ferry", true) == 0).Select(item => new Option { Title = item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));
            } else {
                _lst.AddRange(_rp.wLst?.Where(item => string.Compare(item.wVehicle, "heli", true) == 0).Select(item => new Option { Title = item.wRouteFrom + " to " + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));
            }

            return _lst;
        }

        private bool CompareTicketPriceCostDtl() {
            if (wCurrCode != __oldTicketPriceCostResult.wCurrCode)
                return true;
            else if (wEndDate != __oldTicketPriceCostResult.wEndDate)
                return true;
            else if (TicketPriceCostResult.wFerryClass != __oldTicketPriceCostResult.wFerryClass)
                return true;
            else if (wSellPrice != __oldTicketPriceCostResult.wPrice)
                return true;
            else if (wRate != __oldTicketPriceCostResult.wRate)
                return true;
            else if (TicketPriceCostResult.wRouteID != __oldTicketPriceCostResult.wRouteID)
                return true;
            else if (wSellAmt != __oldTicketPriceCostResult.wSellingAmt)
                return true;
            else if (wStartDate != __oldTicketPriceCostResult.wStartDate)
                return true;
            else if (TicketPriceCostResult.wStatus != __oldTicketPriceCostResult.wStatus)
                return true;
            else if (wTax != __oldTicketPriceCostResult.wTax)
                return true;
            else if (TicketType != __oldTicketPriceCostResult.wTicType)
                return true;
            else if (TicketPriceCostResult.wVehicleType != __oldTicketPriceCostResult.wVehicleType)
                return true;

            return false;
        }
        #endregion
    }
}
