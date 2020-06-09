using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace CRM.Booking.ViewModel {
    public class FerryTicketPriceDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketPriceDtlViewModel>(TypeKey);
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

        private GetTicketPricingLstResult __oldTicketPriceResult = new GetTicketPricingLstResult { wStatus = 'A', wHandlingFee = 0 };
        private GetTicketPricingLstResult __ticketPriceResult;
        public GetTicketPricingLstResult TicketPriceResult {
            get { return __ticketPriceResult ?? (__ticketPriceResult = new GetTicketPricingLstResult { wStatus = 'A', wHandlingFee = 0 }); }
            set { Set(() => TicketPriceResult, ref __ticketPriceResult, value); }
        }

        private ObservableCollection<Option> __routeTicketTypeLst;
        public ObservableCollection<Option> RouteTicketTypeLst {
            get { return __routeTicketTypeLst; }
            set { Set(() => RouteTicketTypeLst, ref __routeTicketTypeLst, value); }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return __routeLst; }
            set { Set(() => RouteLst, ref __routeLst, value); }
        }

        private ObservableCollection<Option> __ferryClassLst;
        public ObservableCollection<Option> FerryClassLst {
            get { return __ferryClassLst; }
            set { Set(() => FerryClassLst, ref __ferryClassLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private Option __selectedRoute;
        public Option SelectedRoute {
            get { return __selectedRoute; }
            set {
                Set(() => SelectedRoute, ref __selectedRoute, value);
                TicketPriceResult.wRouteId = (value?.Key).TryParse<long>();
            }
        }

        private Option __selectedTicketType;
        public Option SelectedTicketType {
            get { return __selectedTicketType; }
            set {
                Set(() => SelectedTicketType, ref __selectedTicketType, value);
                TicketPriceResult.wTicketType = (value?.Key).IsNull(string.Empty);
            }
        }

        private DateTime? __wStartDate = DateTime.Today;
        public DateTime? wStartDate {
            get { return __wStartDate; }
            set { Set(() => wStartDate, ref __wStartDate, value); }
        }

        private DateTime? __wEndDate = DateTime.Today;
        public DateTime? wEndDate {
            get { return __wEndDate; }
            set { Set(() => wEndDate, ref __wEndDate, value); }
        }

        private string __vehicleType;
        public string VehicleType {
            get { return __vehicleType; }
            set { Set(() => VehicleType, ref __vehicleType, value); }
        }

        private string __routeName;
        public string RouteName {
            get { return __routeName; }
            set { Set(() => RouteName, ref __routeName, value); }
        }

        private string __ticketTypeName;
        public string TicketTypeName {
            get { return __ticketTypeName; }
            set { Set(() => TicketTypeName, ref __ticketTypeName, value); }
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

        #region CONTRUCTOR
        public FerryTicketPriceDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TICKETPRICINGDTL;
            ModuleTitle = "TICKETPRICINGDTL";
            TitleName = Lang.typeFERRYTICKETPRICINGDTL_Core;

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

            if (ParamIn?.bFunctionCd != ViewModelCode.HELICOPTERTICKETPRICEDTL) {
                IsFerry = true;
                VehicleType = "FERRY"; // Ferry

                FunctionCd = ViewModelCode.TICKETPRICINGDTL;
                ModuleTitle = "TICKETPRICINGDTL";
                TitleName = Lang.typeFERRYTICKETPRICINGDTL_Core;
            } else {
                IsFerry = false;
                VehicleType = "HELI"; // Heli

                FunctionCd = ViewModelCode.HELICOPTERTICKETPRICEDTL;
                ModuleTitle = "HELICOPTERTICKETPRICEDTL";
                TitleName = Lang.typeHELICOPTERTICKETPRICEDTL_Core;
            }

            await this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.INSERT) {
                TicketPriceResult.wCurrCode = SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == LoginInfo.wServiceCounterRid)?.wCurrCode;
                TicketPriceResult.wCurrCode = TicketPriceResult.wCurrCode.IsNull("HKD");
                __oldTicketPriceResult.wCurrCode = TicketPriceResult.wCurrCode;

            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                __oldTicketPriceResult = (GetTicketPricingLstResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                if (__oldTicketPriceResult != null) {
                    __oldTicketPriceResult.wClassCd = __oldTicketPriceResult.wClassCd.IsNull(string.Empty);
                    __oldTicketPriceResult.wTicketType = __oldTicketPriceResult.wTicketType.IsNull(string.Empty);

                    TicketPriceResult.RowID = __oldTicketPriceResult.RowID;
                    TicketPriceResult.wRouteId = __oldTicketPriceResult.wRouteId;
                    TicketPriceResult.wIsSpecialPeriod = __oldTicketPriceResult.wIsSpecialPeriod;
                    TicketPriceResult.wCurrCode = __oldTicketPriceResult.wCurrCode;
                    TicketPriceResult.wAmount = __oldTicketPriceResult.wAmount;
                    TicketPriceResult.wCost = __oldTicketPriceResult.wCost;
                    TicketPriceResult.wCharteredAmount = __oldTicketPriceResult.wCharteredAmount;
                    TicketPriceResult.wCharteredCost = __oldTicketPriceResult.wCharteredCost;
                    TicketPriceResult.wCharteredHandlingFee = __oldTicketPriceResult.wCharteredHandlingFee;
                    TicketPriceResult.wHandlingFee = __oldTicketPriceResult.wHandlingFee;
                    TicketPriceResult.wStatus = __oldTicketPriceResult.wStatus;
                    TicketPriceResult.wClassCd = __oldTicketPriceResult.wClassCd;
                    TicketPriceResult.wTicketType = __oldTicketPriceResult.wTicketType;

                    wStartDate = __oldTicketPriceResult.wStartDt;
                    wEndDate = __oldTicketPriceResult.wEndDt;

                    UcUpdatedbyVM.IsShow = true;
                    UcUpdatedbyVM.wCreateDate = __oldTicketPriceResult.wCrtDt;
                    UcUpdatedbyVM.wCreatedByCName = __oldTicketPriceResult.wCreatedByCName;
                    UcUpdatedbyVM.wUpdDt = __oldTicketPriceResult.wUpdDt;
                    UcUpdatedbyVM.wUpdByCName = __oldTicketPriceResult.wUpdByCName;

                    IsActive = __oldTicketPriceResult.wStatus == 'A';

                    if (!IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            SelectedRoute = RouteLst?.FirstOrDefault(item => item.Key == TicketPriceResult.wRouteId.ToString());
            SelectedTicketType = RouteTicketTypeLst?.FirstOrDefault(item => item.Key == TicketPriceResult.wTicketType);

            this.IsInitState = false;
            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete())
                return false;

            if (IsFerry) {
                if (wStartDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStartDate));
                    return false;
                } else if (TicketPriceResult.wIsSpecialPeriod == 'Y' && wEndDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEndDate));
                    return false;
                } else if (TicketPriceResult.wIsSpecialPeriod == 'Y' && wStartDate > wEndDate) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wStartDate, " ", Lang.wEndDate)));
                    return false;
                } else if (TicketPriceResult.wRouteId <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wRoute));
                    return false;
                } else if (string.IsNullOrWhiteSpace(TicketPriceResult.wClassCd)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wFerryClass));
                    return false;
                } else if (string.IsNullOrWhiteSpace(TicketPriceResult.wTicketType)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtFerryTicketType));
                    return false;
                } else if (string.IsNullOrWhiteSpace(TicketPriceResult.wCurrCode)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrCode));
                    return false;
                } else if (TicketPriceResult.wAmount <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAmount));
                    return false;
                } else if (!new[] { 'A', 'T' }.Contains(TicketPriceResult.wStatus)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStatus));
                    return false;
                }
            } else {
                if (wStartDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStartDate));
                    return false;
                } else if (TicketPriceResult.wIsSpecialPeriod == 'Y' && wEndDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wEndDate));
                    return false;
                } else if (TicketPriceResult.wIsSpecialPeriod == 'Y' && wStartDate > wEndDate) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wStartDate, " ", Lang.wEndDate)));
                    return false;
                } else if (TicketPriceResult.wRouteId <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wRoute));
                    return false;
                } else if (TicketPriceResult.wAmount < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAmount));
                    return false;
                } else if (TicketPriceResult.wCost < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCost));
                    return false;
                } else if (!new[] { 'A', 'T' }.Contains(TicketPriceResult.wStatus)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStatus));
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

                    TicketPriceResult.wIsSpecialPeriod = TicketPriceResult.wIsSpecialPeriod == 'Y' ? 'Y' : 'N';

                    var _rt = new SetTicketPricingRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[] {
                        new SetTicketPricingResult {
                             RowID = TicketPriceResult.RowID,
                             wRouteId = TicketPriceResult.wRouteId,
                             wClassCd = TicketPriceResult.wClassCd,
                             wIsSpecialPeriod = TicketPriceResult.wIsSpecialPeriod,
                             wCurrCode = TicketPriceResult.wCurrCode,
                             wAmount = TicketPriceResult.wAmount,
                             wCost = TicketPriceResult.wCost,
                             wHandlingFee = TicketPriceResult.wHandlingFee.GetValueOrDefault(),
                             wStartDate = wStartDate.Value,
                             wEndDate = TicketPriceResult.wIsSpecialPeriod == 'Y' && wEndDate.HasValue ? wEndDate.Value : wStartDate.Value.AddYears(1),
                             wVehicleType = VehicleType,
                             wTicketType = TicketPriceResult.wTicketType,
                             wCharteredAmount = TicketPriceResult.wCharteredAmount,
                             wCharteredCost = TicketPriceResult.wCharteredCost,
                             wCharteredHandlingFee = TicketPriceResult.wCharteredHandlingFee,
                             wStatus = TicketPriceResult.wStatus,
                             wCrtBy = pUpdBy,
                             wCrtDt = DateTime.Now,
                             wUpdBy = pUpdBy,
                             wUpdDt = DateTime.Now
                         }
                    };

                    var _rp = await Task.Run(() => __repository.SetTicketPricing(_rt, ParamIn.bActionType));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Ticket Price", ParamIn.bActionType.ToString(), _rp.msg));
                    } else {
                        await Task.Run(() => _rp.RowId > 0 ? __repository.SetUnitPriceAndCostByRowId(new SetUnitPriceAndCostByRowIdRt { pRowId = _rp.RowId.Value, bIp = LoginInfo.wCurrentIp }, ParamIn.bActionType) : null);

                        Run_CloseCommand();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Ticket Price", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareTicketPriceDtl();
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
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _routeLst = null;
                ObservableCollection<Option> _ferryClassLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _routeTicketTypeLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _statusLst = this.LoadStatusLst(),
                        () => _routeLst = this.LoadRouteLst(),
                        () => _routeTicketTypeLst = this.LoadRouteTicketTypeLst(),
                        () => _ferryClassLst = Helper.Utils.GetLookupList("FERRY_CLASS"),
                        () => _currencyLst = Helper.Utils.GetLookupList("CURRENCY", false));
                });

                this.StatusLst = _statusLst;
                this.RouteLst = _routeLst;
                this.FerryClassLst = _ferryClassLst;
                this.CurrencyLst = _currencyLst;
                this.RouteTicketTypeLst = _routeTicketTypeLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadStatusLst() {
            var _lst = new ObservableCollection<Option> { };
            _lst.AddRange(CRMStatusOptionLst.Options.Select(item => new Option { Title = item.Title, Key = item.Key }));

            return _lst;
        }

        private ObservableCollection<Option> LoadRouteTicketTypeLst() {
            var _lst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE").Where(item => item.Key != "CO" && item.Key != "CT");

            return new ObservableCollection<Option>(_lst);
        }

        private ObservableCollection<Option> LoadRouteLst() {
            var _rt = new GetRouteRt {
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoute(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(_rp.wLst?.Where(item => item.wVehicle == VehicleType).Select(item => {
                if (VehicleType == "FERRY") {
                    return new Option { Title = item.wRouteFrom + (item.wIsTwoWay == 'Y' ? "<->" : "->") + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' };
                } else {
                    return new Option { Title = item.wRouteFrom + " -> " + item.wRouteTo, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' };
                }
            }));

            return _lst;
        }

        private bool ValidateAutoComplete() {
            //航線
            if (SelectedRoute == null && !string.IsNullOrWhiteSpace(RouteName)) {
                SelectedRoute = RouteLst.FirstOrDefault(item => item.Title == RouteName);
                if (SelectedRoute == null) {
                    RouteName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteError);
                    return false;
                }
            }
            //門票類別
            if (SelectedTicketType == null && !string.IsNullOrWhiteSpace(TicketTypeName)) {
                SelectedTicketType = RouteTicketTypeLst.FirstOrDefault(item => item.Title == TicketTypeName);
                if (SelectedTicketType == null) {
                    TicketTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgTicketTypeError);
                    return false;
                }
            }

            return true;
        }

        private bool CompareTicketPriceDtl() {
            if (TicketPriceResult.wAmount != __oldTicketPriceResult.wAmount)
                return true;
            else if (TicketPriceResult.wCharteredAmount != __oldTicketPriceResult.wCharteredAmount)
                return true;
            else if (TicketPriceResult.wCharteredCost != __oldTicketPriceResult.wCharteredCost)
                return true;
            else if (TicketPriceResult.wCharteredHandlingFee != __oldTicketPriceResult.wCharteredHandlingFee)
                return true;
            else if (TicketPriceResult.wCost != __oldTicketPriceResult.wCost)
                return true;
            else if (TicketPriceResult.wTicketType != __oldTicketPriceResult.wTicketType)
                return true;
            else if (TicketPriceResult.wCurrCode != __oldTicketPriceResult.wCurrCode)
                return true;
            else if (TicketPriceResult.wHandlingFee != __oldTicketPriceResult.wHandlingFee)
                return true;
            else if (TicketPriceResult.wIsSpecialPeriod != __oldTicketPriceResult.wIsSpecialPeriod)
                return true;
            else if (TicketPriceResult.wRouteId != __oldTicketPriceResult.wRouteId)
                return true;
            else if (wStartDate != null && wStartDate != __oldTicketPriceResult.wStartDt)
                return true;
            else if (TicketPriceResult.wStatus != __oldTicketPriceResult.wStatus)
                return true;

            if (TicketPriceResult.wIsSpecialPeriod == 'Y') {
                if (wEndDate != __oldTicketPriceResult.wEndDt)
                    return true;
            }

            if (VehicleType == "FERRY") {
                if (TicketPriceResult.wClassCd != __oldTicketPriceResult.wClassCd)
                    return true;
                else if (TicketPriceResult.wTicketType != __oldTicketPriceResult.wTicketType)
                    return true;
            }

            return false;
        }
        #endregion
    }
}
