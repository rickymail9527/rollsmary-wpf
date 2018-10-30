using CRM.Booking.BookingService;
using CRM.Booking.Provider;
using CRM.Booking.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Booking.ViewModel {
    /// <summary>
    /// 
    /// </summary>
    public class FerryTicketPriceDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketPriceDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IBookingRepository __repository;
        private GetTicketPricingResult _oldTicketPricingResultData;
        #endregion private properties

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                    __ucUpdatedbyVM.PropertyChanged += __ucUpdatedbyVM_PropertyChanged;
                }
                return __ucUpdatedbyVM;
            }
        }

        private void __ucUpdatedbyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcUpdatedbyViewModel" + "_" + e.PropertyName);
        }

        private FerryRouteSuggestionProvider __ferryRouteSuggestionProvider;
        public FerryRouteSuggestionProvider FerryRouteSuggestionProvider {
            get { return __ferryRouteSuggestionProvider ?? (__ferryRouteSuggestionProvider = new FerryRouteSuggestionProvider()); }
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

        private string __createdBy;
        public string CreatedBy {
            get { return this.__createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
            }
        }

        private ObservableCollection<Option> __routeTicketTypeLst;
        public ObservableCollection<Option> RouteTicketTypeLst {
            get { return this.__routeTicketTypeLst; }
            set {
                Set(() => RouteTicketTypeLst, ref __routeTicketTypeLst, value);
            }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this.__routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
            }
        }

        private ObservableCollection<Option> __ferryClassLst;
        public ObservableCollection<Option> FerryClassLst {
            get { return this.__ferryClassLst; }
            set {
                Set(() => FerryClassLst, ref __ferryClassLst, value);
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }
        private ObservableCollection<Option> __statusTicLst;
        public ObservableCollection<Option> StatusTicLst {
            get { return this.__statusTicLst; }
            set {
                Set(() => StatusTicLst, ref __statusTicLst, value);
            }
        }
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private string __VehicleType;
        public string VehicleType {
            get { return this.__VehicleType; }
            set {
                Set(() => VehicleType, ref __VehicleType, value);
            }
        }
        private string __routeName;
        public string RouteName {
            get { return this.__routeName; }
            set {
                Set(() => RouteName, ref __routeName, value);
            }
        }
        private string __ticketTypeName;
        public string TicketTypeName {
            get { return this.__ticketTypeName; }
            set {
                Set(() => TicketTypeName, ref __ticketTypeName, value);
            }
        }

        private bool __isFerry = false;
        public bool IsFerry {
            get { return this.__isFerry; }
            set {
                Set(() => IsFerry, ref __isFerry, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private Option __selectedRoute;
        public Option SelectedRoute {
            get { return this.__selectedRoute; }
            set {
                Set(() => SelectedRoute, ref __selectedRoute, value);
                if (TicketPricingResultData != null) {
                    TicketPricingResultData.wRouteId = value != null ? Convert.ToInt64(value.Key) : 0;
                }
            }
        }
        private Option __selectedTicketType;
        public Option SelectedTicketType {
            get { return this.__selectedTicketType; }
            set {
                Set(() => SelectedTicketType, ref __selectedTicketType, value);
                if (TicketPricingResultData != null) { TicketPricingResultData.wTicketType = value != null ? value.Key : string.Empty; }
            }
        }
        private GetTicketPricingResult __TicketPricingResultData;
        public GetTicketPricingResult TicketPricingResultData {
            get { return __TicketPricingResultData; }
            set {
                Set(() => TicketPricingResultData, ref __TicketPricingResultData, value);
            }
        }

        public FerryTicketPriceDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TICKETPRICINGDTL;
            ModuleTitle = "TICKETPRICINGDTL";
            TitleName = Lang.typeTICKETPRICINGDTL_Core;

            base.Set_ViewModel();
        }

        public async override void Preload() {
            await Task.Factory.StartNew(() => this.FerryRouteSuggestionProvider.LoadData());

            if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.HELICOPTERTICKETPRICEDTL) {
                FunctionCd = ViewModelCode.HELICOPTERTICKETPRICEDTL;
                ModuleTitle = "HELICOPTERTICKETPRICEDTL";
                TitleName = Lang.typeHELICOPTERTICKETPRICEDTL_Core;
                VehicleType = "HELI";
                IsFerry = false;
            } else {
                VehicleType = "FERRY";
                TitleName = Lang.typeFERRYTICKETPRICINGDTL_Core;
                IsFerry = true;
            }

            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsActive = true;
            TicketPricingResultData = new GetTicketPricingResult();
            //這個值為可空類型，不會自動設置默認值0
            TicketPricingResultData.wHandlingFee = 0;
            _oldTicketPricingResultData = new GetTicketPricingResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _oldTicketPricingResultData = (GetTicketPricingResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                TicketPricingResultData.RowID = (ParamIn.bData as GetTicketPricingResult).RowID;
                TicketPricingResultData.wRouteId = (ParamIn.bData as GetTicketPricingResult).wRouteId;
                if (RouteLst != null && RouteLst.Count > 0 && TicketPricingResultData.wRouteId > 0) {
                    SelectedRoute = RouteLst.Where(obj => obj.Key == TicketPricingResultData.wRouteId.ToString()).FirstOrDefault();
                }
                TicketPricingResultData.wIsSpecialPeriod = (ParamIn.bData as GetTicketPricingResult).wIsSpecialPeriod;
                TicketPricingResultData.wCurrCode = (ParamIn.bData as GetTicketPricingResult).wCurrCode;
                TicketPricingResultData.wAmount = (ParamIn.bData as GetTicketPricingResult).wAmount;
                TicketPricingResultData.wCost = (ParamIn.bData as GetTicketPricingResult).wCost;
                TicketPricingResultData.wCharteredAmount = (ParamIn.bData as GetTicketPricingResult).wCharteredAmount;
                TicketPricingResultData.wCharteredCost = (ParamIn.bData as GetTicketPricingResult).wCharteredCost;
                TicketPricingResultData.wCharteredHandlingFee = (ParamIn.bData as GetTicketPricingResult).wCharteredHandlingFee;

                if (IsFerry) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                    TicketPricingResultData.wClassCd = (ParamIn.bData as GetTicketPricingResult).wClassCd;
                    TicketPricingResultData.wTicketType = (ParamIn.bData as GetTicketPricingResult).wTicketType;
                }
                TicketPricingResultData.wHandlingFee = (ParamIn.bData as GetTicketPricingResult).wHandlingFee;
                wStartDate = (ParamIn.bData as GetTicketPricingResult).wStartDt;
                wEndDate = (ParamIn.bData as GetTicketPricingResult).wEndDt;
                if (wEndDate == (DateTime)System.Data.SqlTypes.SqlDateTime.MinValue && TicketPricingResultData.wIsSpecialPeriod != '\0') {
                    wEndDate = DateTime.Now;
                }
                TicketPricingResultData.wStatus = (ParamIn.bData as GetTicketPricingResult).wStatus;

                if (TicketPricingResultData.wStatus.Equals((char)Status.Terminate)) {
                    IsActive = false;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }

                UcUpdatedbyVM.wUpdByCName = (ParamIn.bData as GetTicketPricingResult).wUpdByCName;
                UcUpdatedbyVM.wUpdDt = (ParamIn.bData as GetTicketPricingResult).wUpdDt;
                UcUpdatedbyVM.wCreateDate = (ParamIn.bData as GetTicketPricingResult).wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = (ParamIn.bData as GetTicketPricingResult).wCreatedByCName;

                UcUpdatedbyVM.IsShow = true;

            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {

                TicketPricingResultData.wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                ;
                if (TicketPricingResultData.wCurrCode == null) {
                    TicketPricingResultData.wCurrCode = "HKD";
                }
                TicketPricingResultData.wStatus = 'A';
                UcUpdatedbyVM.IsShow = false;
                _oldTicketPricingResultData.wCurrCode = TicketPricingResultData.wCurrCode;
                _oldTicketPricingResultData.wStatus = TicketPricingResultData.wStatus;
                wStartDate = DateTime.Now;
                wEndDate = DateTime.Now;
            }

            TicketPricingResultData.wCrtDt = DateTime.Now;
            CreatedBy = LoginInfo.wUserId;
            LoadData();
            if (RouteLst != null && RouteLst.Count > 0 && TicketPricingResultData.wRouteId > 0) {
                SelectedRoute = RouteLst.Where(obj => obj.Key == TicketPricingResultData.wRouteId.ToString()).FirstOrDefault();
            }
            if (RouteTicketTypeLst != null && RouteTicketTypeLst.Count > 0 && !string.IsNullOrEmpty(TicketPricingResultData.wTicketType)) {
                SelectedTicketType = RouteTicketTypeLst.Where(obj => obj.Key == TicketPricingResultData.wTicketType).FirstOrDefault();
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(TicketPricingResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

            IsInitState = false;
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            TicketPricingResultData = new GetTicketPricingResult();
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;

            if (IsFerry) {
                if (wStartDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wStartDate)));
                    return false;
                } else if (TicketPricingResultData.wIsSpecialPeriod == 'Y' && wEndDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wEndDate)));
                    return false;
                } else if (TicketPricingResultData.wIsSpecialPeriod == 'Y' && wStartDate > wEndDate) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wTicketPricing, " " + Lang.wStartDate, " " + Lang.wEndDate)));
                    return false;
                } else if (TicketPricingResultData.wRouteId <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wRoute)));
                    return false;
                } else if (string.IsNullOrEmpty(TicketPricingResultData.wClassCd) || TicketPricingResultData.wClassCd.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wFerryClass)));
                    return false;
                } else if (string.IsNullOrEmpty(TicketPricingResultData.wTicketType) || TicketPricingResultData.wTicketType.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.txtFerryTicketType)));
                    return false;
                } else if (string.IsNullOrEmpty(TicketPricingResultData.wCurrCode) || TicketPricingResultData.wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wCurrCode)));
                    return false;
                } else if (TicketPricingResultData.wAmount <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wAmount)));
                    return false;
                } else if (TicketPricingResultData.wStatus == null || TicketPricingResultData.wStatus == '\0') {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wStatus)));
                    return false;
                }
            } else {
                if (wStartDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wStartDate)));
                    return false;
                } else if (TicketPricingResultData.wIsSpecialPeriod == 'Y' && wEndDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wEndDate)));
                    return false;
                } else if (TicketPricingResultData.wIsSpecialPeriod == 'Y' && wStartDate > wEndDate) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wTicketPricing, " " + Lang.wStartDate, " " + Lang.wEndDate)));
                    return false;
                } else if (TicketPricingResultData.wRouteId <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wRoute)));
                    return false;
                } else if (TicketPricingResultData.wAmount < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wAmount)));
                    return false;
                } else if (TicketPricingResultData.wCost < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wCost)));
                    return false;
                } else if (TicketPricingResultData.wStatus == null || TicketPricingResultData.wStatus == '\0') {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTicketPricing, " " + Lang.wStatus)));
                    return false;
                }
            }

            if (wEndDate == null) {
                wEndDate = DateTime.Now;
            }
            if (TicketPricingResultData.wStatus == '\0') {
                TicketPricingResultData.wStatus = 'N';
            }
            return base.Before_SaveCommand();
        }
        private bool ValidateAutoComplete() {
            //航線
            if (SelectedRoute == null) {
                if (!string.IsNullOrWhiteSpace(RouteName) && RouteLst != null && RouteLst.Count > 0) {
                    if (RouteLst.Where(obj => obj.Title == RouteName).ToList().Count == 0) {
                        RouteName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgRouteError);
                        return false;
                    } else {
                        SelectedRoute = RouteLst.Where(dl => dl.Title == RouteName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(RouteName) && (RouteLst == null || RouteLst.Count == 0)) {
                    RouteName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgRouteError);
                    return false;
                }
            }
            //門票類別
            if (SelectedTicketType == null) {
                if (!string.IsNullOrWhiteSpace(TicketTypeName) && RouteTicketTypeLst != null && RouteTicketTypeLst.Count > 0) {
                    if (RouteTicketTypeLst.Where(obj => obj.Title == TicketTypeName).ToList().Count == 0) {
                        TicketTypeName = string.Empty;
                        ShowMessage(DialogType.Warning, Lang.msgTicketTypeError);
                        return false;
                    } else {
                        SelectedTicketType = RouteTicketTypeLst.Where(dl => dl.Title == TicketTypeName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(TicketTypeName) && (RouteTicketTypeLst == null || RouteTicketTypeLst.Count == 0)) {
                    TicketTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, Lang.msgTicketTypeError);
                    return false;
                }
            }
            return true;
        }
        public override void Run_SaveCommand() {
            try {

                List<SetTicketPricingResult> list = new List<SetTicketPricingResult>();
                TicketPricingResultData.wIsSpecialPeriod = TicketPricingResultData.wIsSpecialPeriod == '\0' ? 'N' : TicketPricingResultData.wIsSpecialPeriod;
                list.Add(
                     new SetTicketPricingResult {
                         RowID = TicketPricingResultData.RowID,

                         wRouteId = TicketPricingResultData.wRouteId,
                         wClassCd = TicketPricingResultData.wClassCd,
                         wIsSpecialPeriod = TicketPricingResultData.wIsSpecialPeriod,
                         wCurrCode = TicketPricingResultData.wCurrCode,
                         wAmount = TicketPricingResultData.wAmount,
                         wCost = TicketPricingResultData.wCost,
                         wHandlingFee = TicketPricingResultData.wHandlingFee == null ? 0 : TicketPricingResultData.wHandlingFee,
                         wStartDate = (DateTime)wStartDate,
                         wEndDate = TicketPricingResultData.wIsSpecialPeriod == 'Y' && wEndDate.HasValue ? wEndDate.Value : wStartDate.Value.AddYears(1),
                         wVehicleType = VehicleType,
                         wTicketType = TicketPricingResultData.wTicketType,
                         wStatus = TicketPricingResultData.wStatus,
                         //wCrtDt = TicketPricingResultData.wCrtDt,
                         wCrtDt = DateTime.Now,
                         //wUpdBy = (long)LoginInfo.wUserRid,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                         wCharteredAmount = TicketPricingResultData.wCharteredAmount,
                         wCharteredCost = TicketPricingResultData.wCharteredCost,
                         wCharteredHandlingFee = TicketPricingResultData.wCharteredHandlingFee
                     });

                SetTicketPricingRt rt = new SetTicketPricingRt();
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rt.bIp = LoginInfo.wCurrentIp;
                var returnValue = __repository.SetTicketPricing(rt, ParamIn.bActionType);
                if (!returnValue.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Ticket Price Details", ParamIn.bActionType.ToString(), returnValue.msg));
                } else {
                    if (returnValue.RowId != null && returnValue.RowId > 0) {
                        SetUnitPriceAndCostByRowId((Int64)returnValue.RowId);
                    }
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "TicketPricing Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            //if (!CheckCommand_Enable(CommandLst.SaveCommand))
            //    return base.Before_CloseCommand();
            if (!IsDirty) {
                IsDirty = CompareFerryTicketPriceDtl();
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
                GetTicketPricingResult _rec = _oldTicketPricingResultData;
                List<SetTicketPricingResult> list = new List<SetTicketPricingResult>();
                list.Add(
                    new SetTicketPricingResult {
                        RowID = _rec.RowID,
                        wStatus = _rec.wStatus,
                        wIsSpecialPeriod = _rec.wIsSpecialPeriod
                    });
                SetTicketPricingRt rt = new SetTicketPricingRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bIp = LoginInfo.wCurrentIp;
                __repository.SetTicketPricing(rt, ActionType.DELETE);
                if (__repository.SetTicketPricing(rt, ActionType.DELETE).msg.Equals("OK")) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ticket Price Delete", ex.Message));
            }
        }
        #endregion
        #endregion
        private bool CompareFerryTicketPriceDtl() {

            if (_oldTicketPricingResultData.wStatus.Equals((char)Status.Terminate))
                return false;
            else if (TicketPricingResultData.wAmount != _oldTicketPricingResultData.wAmount)
                return true;
            else if (TicketPricingResultData.wCharteredAmount != _oldTicketPricingResultData.wCharteredAmount)
                return true;
            else if (TicketPricingResultData.wCharteredCost != _oldTicketPricingResultData.wCharteredCost)
                return true;
            else if (TicketPricingResultData.wCharteredHandlingFee != _oldTicketPricingResultData.wCharteredHandlingFee)
                return true;
            else if (TicketPricingResultData.wCost != _oldTicketPricingResultData.wCost)
                return true;
            else if (TicketPricingResultData.wTicketType != _oldTicketPricingResultData.wTicketType)
                return true;
            else if (TicketPricingResultData.wCurrCode != _oldTicketPricingResultData.wCurrCode)
                return true;
            else if (TicketPricingResultData.wHandlingFee != _oldTicketPricingResultData.wHandlingFee)
                return true;
            else if (TicketPricingResultData.wIsSpecialPeriod != _oldTicketPricingResultData.wIsSpecialPeriod)
                return true;
            else if (TicketPricingResultData.wRouteId != _oldTicketPricingResultData.wRouteId)
                return true;
            else if (wStartDate != null && wStartDate != _oldTicketPricingResultData.wStartDt)
                return true;
            else if (TicketPricingResultData.wStatus != _oldTicketPricingResultData.wStatus)
                return true;

            if (TicketPricingResultData.wIsSpecialPeriod == 'Y') {
                if (wEndDate != _oldTicketPricingResultData.wEndDt)
                    return true;
            }

            if (VehicleType == "FERRY") {
                if (TicketPricingResultData.wClassCd != _oldTicketPricingResultData.wClassCd)
                    return true;
                else if (TicketPricingResultData.wTicketType != _oldTicketPricingResultData.wTicketType)
                    return true;
            }

            return false;
        }
        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadData() {
            IsBusy = true;
            try {
                FerryClassLst = Helper.Utils.GetLookupList("FERRY_CLASS");
                CurrencyLst = Helper.Utils.GetLookupList("CURRENCY", false);

                ObservableCollection<Option> _statusList = new ObservableCollection<Option>();
                foreach (Option result in CRMStatusOptionLst.Options)
                    _statusList.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
                StatusLst = _statusList;

                RouteTicketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE");
                if (RouteTicketTypeLst != null && RouteTicketTypeLst.Count > 0) {
                    RouteTicketTypeLst = new ObservableCollection<Option>(RouteTicketTypeLst.Where(obj => obj.Key != "CO"));
                }
                StatusTicLst = Helper.Utils.GetLookupList("FERRY_TICKET_STATUS");

                LoadRouteLst();

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRouteLst() {
            ObservableCollection<Option> routeList = new ObservableCollection<Option>();
            var _u = __repository.GetRoute(new BookingService.GetRouteRt { bPageSize = int.MaxValue, bLangCd = LoginInfo.wUsrSysLang, pStatus = "A", bIp = LoginInfo.wCurrentIp });
            routeList.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wLst?.Length > 0) {
                var _routeLst = new List<GetRoute_BookingResult>();
                var _q = _u.wLst.Where(obj => obj.wVehicle == VehicleType).OrderBy(q => q.wRouteFromCode).ThenBy(q => q.wRouteTo);
                if (_q.Any()) {
                    _routeLst = _q.ToList();
                }

                foreach (var result in _routeLst)
                    if (VehicleType.Equals("FERRY")) {
                        if (result.wIsTwoWay == 'Y')
                            routeList.Add(new Option { Title = result.wRouteFrom + "<->" + result.wRouteTo, Key = result.RowID.ToString() });
                        else
                            routeList.Add(new Option { Title = result.wRouteFrom + "->" + result.wRouteTo, Key = result.RowID.ToString() });
                    } else {
                        routeList.Add(new Option { Title = result.wRouteFrom + " -> " + result.wRouteTo, Key = result.RowID.ToString() });
                    }

            }
            RouteLst = routeList;
        }

        private async void SetUnitPriceAndCostByRowId(Int64 rowId) {
            SetUnitPriceAndCostByRowIdRt rt1 = new SetUnitPriceAndCostByRowIdRt { pRowId = rowId, bIp = LoginInfo.wCurrentIp };
            SetUnitPriceAndCostByRowIdRp rp = await Task.Factory.StartNew(() => __repository.SetUnitPriceAndCostByRowId(rt1, ParamIn.bActionType));
        }
    }
}
