using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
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
    public class UpdateFerryHelicopterTicketsCostDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcDateVM != null) {
                _UcDateVM.PropertyChanged -= _UcDateVM_PropertyChanged;
                _UcDateVM.Cleanup();
            }
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UpdateFerryHelicopterTicketsCostDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IBookingRepository __repository;
        private GetUpdateFerryHelicopterTicketsCostResult _oldUpdateFerryHelicopterTicketsCostResultData;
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

        public string _wCurrCode;
        public string wCurrCode {
            get {
                return this._wCurrCode;
            }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);

            }
        }
        private ObservableCollection<Option> __ferryClassLst;
        public ObservableCollection<Option> FerryClassLst {
            get { return this.__ferryClassLst; }
            set {
                Set(() => FerryClassLst, ref __ferryClassLst, value);
            }
        }

        private ObservableCollection<Option> __routeLst;
        public ObservableCollection<Option> RouteLst {
            get { return this.__routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
            }
        }

        private ObservableCollection<Option> __ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return this.__ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref __ticketTypeLst, value);
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private ObservableCollection<Option> __ferryCostWayLst;
        public ObservableCollection<Option> FerryCostWayLst {
            get { return this.__ferryCostWayLst; }
            set {
                Set(() => FerryCostWayLst, ref __ferryCostWayLst, value);
            }
        }

        private string __ticketType;
        public string TicketType {
            get { return this.__ticketType; }
            set {
                Set(() => TicketType, ref __ticketType, value);
                //if (IsFerry) {
                //    switch (TicketType) {
                //        case "ST":
                //            IsShow = true;
                //            IsStartEndDate = true;
                //            IsShowMsg = false;
                //            IsType3AND4 = false;
                //            IsType1 = true;
                //            IsType5 = false;
                //            IsTypeCT = false;
                //            wSellPrice = 0;
                //            wRebatePrice = 0;
                //            break;
                //        case "T":
                //            IsShow = false;
                //            IsStartEndDate = false;
                //            IsShowMsg = true;
                //            IsType3AND4 = false;
                //            IsType1 = false;
                //            IsType5 = false;
                //            IsTypeCT = false;
                //            wRate = 0;
                //            wTax = 0;
                //            wSellPrice = 0;
                //            wRebatePrice = 0;
                //            break;
                //        case "SC":
                //            IsShow = true;
                //            IsStartEndDate = true;
                //            IsShowMsg = false;
                //            IsType3AND4 = true;
                //            IsType1 = false;
                //            IsType5 = false;
                //            IsTypeCT = false;
                //            wRate = 0;
                //            wTax = 0;
                //            wSellPrice = 0;
                //            wRebatePrice = 0;
                //            break;
                //        case "L":
                //            IsShow = true;
                //            IsStartEndDate = true;
                //            IsShowMsg = false;
                //            IsType3AND4 = true;
                //            IsType1 = false;
                //            IsType5 = false;
                //            IsTypeCT = false;
                //            wRate = 0;
                //            wTax = 0;
                //            wSellPrice = 0;
                //            wRebatePrice = 0;
                //            break;
                //        case "CO":
                //            IsShow = false;
                //            IsStartEndDate = true;
                //            IsShowMsg = false;
                //            IsType3AND4 = true;
                //            IsType1 = false;
                //            IsType5 = true;
                //            IsTypeCT = false;
                //            wRate = 0;
                //            wTax = 0;
                //            wRebatePrice = 0;
                //            break;
                //        case "CT":
                //            IsShow = false;
                //            IsStartEndDate = true;
                //            IsShowMsg = false;
                //            IsType3AND4 = false;
                //            IsType1 = false;
                //            IsType5 = false;
                //            IsTypeCT = true;
                //            wSellPrice = 0;
                //            wRate = 0;
                //            wTax = 0;
                //            break;
                //        case "0":
                //            IsShow = false;
                //            IsStartEndDate = false;
                //            IsShowMsg = false;
                //            IsType3AND4 = false;
                //            IsType1 = false;
                //            IsType5 = false;
                //            IsTypeCT = false;
                //            wRate = 0;
                //            wTax = 0;
                //            wSellPrice = 0;
                //            wRebatePrice = 0;
                //            break;
                //        default:
                //            IsShow = false;
                //            IsShowMsg = false;
                //            IsType3AND4 = false;
                //            IsType1 = false;
                //            IsType5 = false;
                //            IsTypeCT = false;
                //            wRate = 0;
                //            wTax = 0;
                //            wSellPrice = 0;
                //            wRebatePrice = 0;
                //            break;
                //    }
                //} else {
                //    IsShow = false;
                //    IsStartEndDate = false;
                //    IsType3AND4 = false;
                //    IsType5 = false;
                //}

            }
        }

        private string __costWay;
        public string CostWay {
            get { return __costWay; }
            set {
                Set(() => CostWay, ref __costWay, value);
                if (IsFerry) {
                    switch (CostWay) {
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

        private bool __isFerry = false;
        public bool IsFerry {
            get { return this.__isFerry; }
            set {
                Set(() => IsFerry, ref __isFerry, value);
            }
        }

        private bool __isStartEndDate = false;
        public bool IsStartEndDate {
            get { return this.__isStartEndDate; }
            set {
                Set(() => IsStartEndDate, ref __isStartEndDate, value);
            }
        }

        private bool __isType5 = false;
        public bool IsType5 {
            get { return this.__isType5; }
            set {
                Set(() => IsType5, ref __isType5, value);
            }
        }

        private bool __isTypeCT = false;
        public bool IsTypeCT {
            get { return this.__isTypeCT; }
            set {
                Set(() => IsTypeCT, ref __isTypeCT, value);
            }
        }

        private bool _IsShow;
        public bool IsShow {
            get { return this._IsShow; }
            set {
                Set(() => IsShow, ref _IsShow, value);
            }
        }

        public bool __isShowMsg;
        public bool IsShowMsg {
            get { return this.__isShowMsg; }
            set {
                Set(() => IsShowMsg, ref __isShowMsg, value);
            }
        }

        private DateTime? _wStartDate;
        public DateTime? wStartDate {
            get { return this._wStartDate; }
            set {
                Set(() => wStartDate, ref _wStartDate, value);
            }
        }

        private DateTime? _wEndDate;
        public DateTime? wEndDate {
            get {
                if (this._wEndDate == System.Data.SqlTypes.SqlDateTime.MaxValue.Value.Date) {
                    return null;
                }
                return this._wEndDate;
            }
            set {
                Set(() => wEndDate, ref _wEndDate, value);
            }
        }

        private string __requiredMark;
        public string RequiredMark {
            get { return this.__requiredMark; }
            set {
                Set(() => RequiredMark, ref __requiredMark, value);
            }
        }

        private decimal __wSellPrice;
        public decimal wSellPrice {
            get { return this.__wSellPrice; }
            set {
                Set(() => wSellPrice, ref __wSellPrice, value);
            }
        }

        private decimal __wRebatePrice;
        public decimal wRebatePrice {
            get { return this.__wRebatePrice; }
            set {
                Set(() => wRebatePrice, ref __wRebatePrice, value);
            }
        }

        private decimal __wSellAmt;
        public decimal wSellAmt {
            get { return this.__wSellAmt; }
            set {
                Set(() => wSellAmt, ref __wSellAmt, value);
            }
        }

        private decimal __wTax;
        public decimal wTax {
            get { return this.__wTax; }
            set {
                Set(() => wTax, ref __wTax, value);
                //CalculateCost();
            }
        }

        private decimal __wRate;
        public decimal wRate {
            get { return this.__wRate; }
            set {
                Set(() => wRate, ref __wRate, value);
                //CalculateCost();
            }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                    _UcDateVM.IsShowYear = false;
                    _UcDateVM.IsShowYearMth = false;
                    _UcDateVM.IsShowDateText = false;
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.IsShowTime = true;
                    _UcDateVM.wDate = DateTime.Now;
                    _UcDateVM.wTime = DateTime.Now;
                }
                return _UcDateVM;
            }
            set {
                Set(() => UcDateVM, ref _UcDateVM, value);
            }
        }

        private void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcDateViewModel" + "_" + e.PropertyName);
        }

        private string __createdBy;
        public string CreatedBy {
            get { return this.__createdBy; }
            set {
                Set(() => CreatedBy, ref __createdBy, value);
                RaisePropertyChanged("CreatedBy");
            }
        }
        private string __ticketTypeName;
        public string TicketTypeName {
            get { return this.__ticketTypeName; }
            set {
                Set(() => TicketTypeName, ref __ticketTypeName, value);
            }
        }
        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private bool __isType3AND4;
        public bool IsType3AND4 {
            get { return this.__isType3AND4; }
            set {
                Set(() => IsType3AND4, ref __isType3AND4, value);
            }
        }
        private bool __isType1;
        public bool IsType1 {
            get { return this.__isType1; }
            set {
                Set(() => IsType1, ref __isType1, value);
            }
        }

        private bool __isShowRoute;
        public bool IsShowRoute {
            get { return this.__isShowRoute; }
            set {
                Set(() => IsShowRoute, ref __isShowRoute, value);
            }
        }

        private Option __selectedTicketType;
        public Option SelectedTicketType {
            get { return this.__selectedTicketType; }
            set {
                Set(() => SelectedTicketType, ref __selectedTicketType, value);
                TicketType = value != null ? value.Key : string.Empty;
            }
        }

        private GetUpdateFerryHelicopterTicketsCostResult __UpdateFerryHelicopterTicketsCostResultData;
        public GetUpdateFerryHelicopterTicketsCostResult UpdateFerryHelicopterTicketsCostResultData {
            get { return __UpdateFerryHelicopterTicketsCostResultData; }
            set {
                Set(() => UpdateFerryHelicopterTicketsCostResultData, ref __UpdateFerryHelicopterTicketsCostResultData, value);
            }
        }

        public UpdateFerryHelicopterTicketsCostDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UPDATETICKETCOSTSDTL;
            ModuleTitle = "UPDATETICKETCOSTSDTL";
            TitleName = Lang.typeUPDATETICKETSCOSTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.UPDATEHELITICKETCOSTS) {
                SetDataForHeli();
            } else {
                SetDataForFerry();
            }

            _oldUpdateFerryHelicopterTicketsCostResultData = new GetUpdateFerryHelicopterTicketsCostResult();
            CreatedBy = LoginInfo.wUserId;
            wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault(); ;
            if (wCurrCode == null) {
                wCurrCode = "HKD";
            }
            _oldUpdateFerryHelicopterTicketsCostResultData.wCurrCode = wCurrCode;

            List<Task> _taskList = new List<Task>();
            _taskList.Add(Task.Factory.StartNew(() => LoadData()));

            IsActive = true;
            UpdateFerryHelicopterTicketsCostResultData = new GetUpdateFerryHelicopterTicketsCostResult();
            UpdateFerryHelicopterTicketsCostResultData.wStatus = (char)Status.Active;
            _oldUpdateFerryHelicopterTicketsCostResultData.wStatus = UpdateFerryHelicopterTicketsCostResultData.wStatus;
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                GetUpdateFerryHelicopterTicketsCostResult _paramInData = (ParamIn.bData as GetUpdateFerryHelicopterTicketsCostResult);
                _oldUpdateFerryHelicopterTicketsCostResultData = (GetUpdateFerryHelicopterTicketsCostResult)RollsMary.Share.Utils.CloneObject(_paramInData);

                UpdateFerryHelicopterTicketsCostResultData.RowID = _paramInData.RowID;
                wStartDate = _paramInData.wStartDate;
                wEndDate = _paramInData.wEndDate;
                TicketType = _paramInData.wTicType;
                if (TicketTypeLst != null && TicketTypeLst.Count > 0 && TicketType != null) {
                    SelectedTicketType = TicketTypeLst.Where(obj => obj.Key == TicketType).FirstOrDefault();
                }
                UpdateFerryHelicopterTicketsCostResultData.wRouteID = _paramInData.wRouteID;
                UpdateFerryHelicopterTicketsCostResultData.wVehicleType = _paramInData.wVehicleType;
                UpdateFerryHelicopterTicketsCostResultData.wFerryClass = _paramInData.wFerryClass;
                CostWay = _paramInData.wCalculateCostWay;
                wSellAmt = _paramInData.wSellingAmt;
                wRate = _paramInData.wRate;
                wTax = _paramInData.wTax;
                wSellPrice = _paramInData.wPrice;
                wRebatePrice = _paramInData.wRebatePrice;
                wCurrCode = _paramInData.wCurrCode;
                UcUpdatedbyVM.wUpdByCName = _paramInData.wUpdByCName;
                UcUpdatedbyVM.wUpdDt = _paramInData.wUpdDt;
                UcUpdatedbyVM.wCreateDate = _paramInData.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = _paramInData.wCreatedByCName;

                UpdateFerryHelicopterTicketsCostResultData.wStatus = _paramInData.wStatus;
                if (UpdateFerryHelicopterTicketsCostResultData.wStatus.Equals((char)Status.Terminate)) {
                    IsActive = false;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
                UcUpdatedbyVM.IsShow = true;

            } else {
                TicketType = "";
                wCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault(); ;
                if (wCurrCode == null) {
                    wCurrCode = "HKD";
                }
                //wCurrCode = "HKD";
                _oldUpdateFerryHelicopterTicketsCostResultData.wCurrCode = wCurrCode;
            }

            Task.WaitAll(_taskList.ToArray());
            IsInitState = false;
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            UpdateFerryHelicopterTicketsCostResultData = new GetUpdateFerryHelicopterTicketsCostResult();
            base.Run_ResetCommand();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //船票種類
            if (SelectedTicketType == null) {
                if (!string.IsNullOrWhiteSpace(TicketTypeName) && TicketTypeLst != null && TicketTypeLst.Count > 0) {
                    if (TicketTypeLst.Where(obj => obj.Title == TicketTypeName).ToList().Count == 0) {
                        TicketTypeName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wFerryTicketType)));
                        return false;
                    } else {
                        SelectedTicketType = TicketTypeLst.Where(dl => dl.Title == TicketTypeName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(TicketTypeName) && (TicketTypeLst == null || TicketTypeLst.Count == 0)) {
                    TicketTypeName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wFerryTicketType)));
                    return false;
                }
            }
            if (IsFerry) {
                if (SelectedTicketType == null) {
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wFerryTicketType)));
                    return false;
                } else if (wStartDate == null && IsStartEndDate && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wStartDate)));
                    return false;
                } else if (wEndDate == null && IsStartEndDate && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wEndDate)));
                    return false;
                } else if (wEndDate != null && wStartDate > wEndDate && IsStartEndDate && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wEndDate)));
                    return false;
                }
                //else if (!IsType3AND4 && wRate <= 0 && IsShow && !IsShowMsg) {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wRate)));
                //    return false;
                //}
                else if (!IsType3AND4 && wTax < 0 && IsShow && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wTax)));
                    return false;
                } else if (UpdateFerryHelicopterTicketsCostResultData.wRouteID <= 0 && IsShowRoute && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wRoute)));
                    return false;
                } else if (IsType3AND4 && wSellAmt <= 0 && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wCost)));
                    return false;
                } else if ((string.IsNullOrEmpty(UpdateFerryHelicopterTicketsCostResultData.wFerryClass) || UpdateFerryHelicopterTicketsCostResultData.wFerryClass.Trim() == "") && !IsType5 && !IsShowMsg && !IsTypeCT) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wTravalClass)));
                    return false;
                } else if (string.IsNullOrEmpty(wCurrCode) || wCurrCode.Trim() == "" && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wCurrCode)));
                    return false;
                } else if (TicketType == "CO" && wSellPrice < 1 && IsType5 && !IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wPrice)));
                    return false;
                } else if (IsTypeCT && wRebatePrice < 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wRebatePrice)));
                    return false;
                } else if (TicketType == "T" && IsShowMsg) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.wMsgNoCal, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " ")));
                    return false;
                }
            } else {
                if (wStartDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wStartDate)));
                    return false;
                } else if (wEndDate == null) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wEndDate)));
                    return false;
                } else if (wEndDate != null && wStartDate > wEndDate) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInvalidInputData, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wEndDate)));
                    return false;
                } else if (UpdateFerryHelicopterTicketsCostResultData.wRouteID <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wRoute)));
                    return false;
                } else if (wSellAmt <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wSellingPrice)));
                    return false;
                } else if (string.IsNullOrEmpty(wCurrCode) || wCurrCode.Trim() == "") {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wUpdateFerryHelicopterTicketsCost, " " + Lang.wCurrCode)));
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                //Check if wEndDate is null then set value to min (In database this field is not null)
                List<SetUpdateFerryHelicopterTicketsCostResult> list = new List<SetUpdateFerryHelicopterTicketsCostResult>();
                if (IsFerry) {
                    list.Add(
                            new SetUpdateFerryHelicopterTicketsCostResult {
                                RowID = UpdateFerryHelicopterTicketsCostResultData.RowID,
                                wRouteID = UpdateFerryHelicopterTicketsCostResultData.wRouteID,
                                wVehicleType = "FERRY",
                                wStartDate = (DateTime)wStartDate,
                                wEndDate = wEndDate == null ? System.Data.SqlTypes.SqlDateTime.MaxValue.Value : (DateTime)wEndDate,
                                wTicketType = TicketType,
                                wClassCd = string.IsNullOrEmpty(UpdateFerryHelicopterTicketsCostResultData.wFerryClass) ? string.Empty : UpdateFerryHelicopterTicketsCostResultData.wFerryClass,
                                wSellingAmt = IsType3AND4 ? wSellAmt : 0,
                                wTax = wTax,
                                wRate = wRate,
                                wPrice = wSellPrice,
                                wRebatePrice = wRebatePrice,
                                wStatus = UpdateFerryHelicopterTicketsCostResultData.wStatus,
                                wCurrCode = wCurrCode,
                                //wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdBy = base.UpdateUserRid ?? 0,
                                wUpdDt = DateTime.Now,
                                wCalculateCostWay = CostWay
                            });
                } else {
                    list.Add(
                            new SetUpdateFerryHelicopterTicketsCostResult {
                                RowID = UpdateFerryHelicopterTicketsCostResultData.RowID,
                                wRouteID = UpdateFerryHelicopterTicketsCostResultData.wRouteID,
                                wVehicleType = "HELI",
                                wStartDate = (DateTime)wStartDate,
                                wEndDate = wEndDate == null ? System.Data.SqlTypes.SqlDateTime.MaxValue.Value : (DateTime)wEndDate,
                                wTicketType = string.Empty,
                                wClassCd = string.Empty,
                                wSellingAmt = wSellAmt,
                                wTax = 0,
                                wRate = 0,
                                wStatus = UpdateFerryHelicopterTicketsCostResultData.wStatus,
                                wCurrCode = wCurrCode,
                                //wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdBy = base.UpdateUserRid ?? 0,
                                wUpdDt = DateTime.Now
                            });
                }

                SetUpdateFerryHelicopterTicketsCostRt rt = new SetUpdateFerryHelicopterTicketsCostRt();
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rt.bIp = LoginInfo.wCurrentIp;
                SetUpdateFerryHelicopterTicketsCostRp _rp = __repository.SetUpdateFerryHelicopterTicketsCost(rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Update Ticket Cost Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Update Ticket Cost Details", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareUpateFerryHeliDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #endregion
        private bool CompareUpateFerryHeliDtl() {
            if (wCurrCode != _oldUpdateFerryHelicopterTicketsCostResultData.wCurrCode)
                return true;
            else if (wEndDate != null && wEndDate != _oldUpdateFerryHelicopterTicketsCostResultData.wEndDate)
                return true;
            else if (UpdateFerryHelicopterTicketsCostResultData.wFerryClass != _oldUpdateFerryHelicopterTicketsCostResultData.wFerryClass)
                return true;
            else if (wSellPrice != _oldUpdateFerryHelicopterTicketsCostResultData.wPrice)
                return true;
            else if (wRate != _oldUpdateFerryHelicopterTicketsCostResultData.wRate)
                return true;
            else if (UpdateFerryHelicopterTicketsCostResultData.wRouteID != _oldUpdateFerryHelicopterTicketsCostResultData.wRouteID)
                return true;
            else if (wSellAmt != _oldUpdateFerryHelicopterTicketsCostResultData.wSellingAmt)
                return true;
            else if (wStartDate != null && wStartDate != _oldUpdateFerryHelicopterTicketsCostResultData.wStartDate)
                return true;
            else if (UpdateFerryHelicopterTicketsCostResultData.wStatus != _oldUpdateFerryHelicopterTicketsCostResultData.wStatus)
                return true;
            else if (wTax != _oldUpdateFerryHelicopterTicketsCostResultData.wTax)
                return true;
            else if (!string.IsNullOrEmpty(TicketType) && TicketType != _oldUpdateFerryHelicopterTicketsCostResultData.wTicType)
                return true;
            else if (UpdateFerryHelicopterTicketsCostResultData.wVehicleType != _oldUpdateFerryHelicopterTicketsCostResultData.wVehicleType)
                return true;


            return false;
        }
        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void SetDataForFerry() {
            FunctionCd = ViewModelCode.UPDATETICKETCOSTSDTL;
            ModuleTitle = "UPDATETICKETCOSTSDTL";
            IsFerry = true;
            RequiredMark = "*";
        }

        private void SetDataForHeli() {
            FunctionCd = ViewModelCode.UPDATEHELITICKETCOSTSDTL;
            ModuleTitle = "UPDATEHELITICKETCOSTSDTL";
            IsFerry = false;
            RequiredMark = "";
        }

        //private void CalculateCost() {
        //    wSellAmt = wRate > 0 ? (wSellAmt > 0 | wRate > 0 ? (wSellAmt + wTax) * wRate : 0) : 0;
        //}

        private void LoadData() {
            IsBusy = true;
            try {
                if (IsFerry) {
                    TicketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE");
                    FerryClassLst = Helper.Utils.GetLookupList("FERRY_CLASS");
                    FerryCostWayLst = Helper.Utils.GetLookupList("SHIP_TICKET_COSTING", true, false);
                }

                CurrencyLst = Helper.Utils.GetLookupList("CURRENCY", false);
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");

                LoadRouteData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRouteData() {
            ObservableCollection<Option> routeList = new ObservableCollection<Option>();
            var _u = __repository.GetRoute(new BookingService.GetRouteRt { bPageSize = int.MaxValue, bLangCd = LoginInfo.wUsrSysLang, pStatus = "A", bIp = LoginInfo.wCurrentIp });
            routeList.Add(new Option { Title = string.Empty, Key = " " });
            if (_u.msg.Equals("OK") && _u.wLst?.Length > 0) {
                foreach (var result in _u.wLst) {
                    if (IsFerry && result.wVehicle.ToLower().Equals("ferry")) {

                        if (result.wIsTwoWay == 'Y')
                            routeList.Add(new Option { Title = result.wRouteFrom + "<->" + result.wRouteTo, Key = result.RowID.ToString() });
                        else
                            routeList.Add(new Option { Title = result.wRouteFrom + "->" + result.wRouteTo, Key = result.RowID.ToString() });

                    } else if (!IsFerry && result.wVehicle.ToLower().Equals("heli")) {
                        routeList.Add(new Option { Title = result.wRouteFrom + " to " + result.wRouteTo, Key = result.RowID.ToString() });
                    }
                }
            }
            RouteLst = routeList;
        }

    }
}
