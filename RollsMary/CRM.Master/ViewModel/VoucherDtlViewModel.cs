using CRM.Master.MasterService;
using CRM.Master.Service;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class VoucherDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VoucherDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IMasterRepository __repository;

        private GetVoucherLstResult __oldVoucherResult = new GetVoucherLstResult { wStatus = 'A', wVoucherStatus = 'N' };
        #endregion

        #region PROPERTY
        private ObservableCollection<Option> __counterLst;
        public ObservableCollection<Option> CounterLst {
            get { return __counterLst; }
            set { Set(() => CounterLst, ref __counterLst, value); }
        }

        private ObservableCollection<Option> __compLineGrpLst;
        public ObservableCollection<Option> CompLineGrpLst {
            get { return __compLineGrpLst; }
            set { Set(() => CompLineGrpLst, ref __compLineGrpLst, value); }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return __currencyLst; }
            set { Set(() => CurrencyLst, ref __currencyLst, value); }
        }

        private ObservableCollection<Option> __voucherTypeLst;
        public ObservableCollection<Option> VoucherTypeLst {
            get { return __voucherTypeLst; }
            set { Set(() => VoucherTypeLst, ref __voucherTypeLst, value); }
        }

        private ObservableCollection<Option> __voucherStatusLst;
        public ObservableCollection<Option> VoucherStatusLst {
            get { return __voucherStatusLst; }
            set { Set(() => VoucherStatusLst, ref __voucherStatusLst, value); }
        }

        private Option __selectedCounter;
        public Option SelectedCounter {
            get { return __selectedCounter; }
            set {
                Set(() => SelectedCounter, ref __selectedCounter, value);
                wCounterRID = (value?.Key).TryParse<long>();
            }
        }

        private long __wCounterRID;
        public long wCounterRID {
            get { return __wCounterRID; }
            set { Set(() => wCounterRID, ref __wCounterRID, value); }
        }

        private string __counterName;
        public string CounterName {
            get { return __counterName; }
            set { Set(() => CounterName, ref __counterName, value); }
        }

        private Option __selectedLineGrp;
        public Option SelectedLineGrp {
            get { return __selectedLineGrp; }
            set {
                Set(() => SelectedLineGrp, ref __selectedLineGrp, value);
                wCorporateRID = (value?.Key).TryParse<long>();
            }
        }

        private long __wCorporateRID;
        public long wCorporateRID {
            get { return __wCorporateRID; }
            set { Set(() => wCorporateRID, ref __wCorporateRID, value); }
        }

        private string __lineGrpName;
        public string LineGrpName {
            get { return __lineGrpName; }
            set { Set(() => LineGrpName, ref __lineGrpName, value); }
        }

        private string __wVoucherType;
        public string wVoucherType {
            get { return __wVoucherType; }
            set { Set(() => wVoucherType, ref __wVoucherType, value); }
        }

        private long __wVoucherRefNo;
        public long wVoucherRefNo {
            get { return __wVoucherRefNo; }
            set { Set(() => wVoucherRefNo, ref __wVoucherRefNo, value); }
        }

        private int __wFirstVoucherNumber;
        public int wFirstVoucherNumber {
            get { return __wFirstVoucherNumber; }
            set { Set(() => wFirstVoucherNumber, ref __wFirstVoucherNumber, value); }
        }

        private int __wLastVoucherNumber;
        public int wLastVoucherNumber {
            get { return __wLastVoucherNumber; }
            set { Set(() => wLastVoucherNumber, ref __wLastVoucherNumber, value); }
        }

        private string __wVoucherCurrCode;
        public string wVoucherCurrCode {
            get { return __wVoucherCurrCode; }
            set { Set(() => wVoucherCurrCode, ref __wVoucherCurrCode, value); }
        }

        private decimal __wVoucherValue;
        public decimal wVoucherValue {
            get { return __wVoucherValue; }
            set { Set(() => wVoucherValue, ref __wVoucherValue, value); }
        }

        private char __wVoucherStatus = 'N';
        public char wVoucherStatus {
            get { return __wVoucherStatus; }
            set { Set(() => wVoucherStatus, ref __wVoucherStatus, value); }
        }

        private string __wRemark;
        public string wRemark {
            get { return __wRemark; }
            set { Set(() => wRemark, ref __wRemark, value); }
        }

        private string __bookingRefNo;
        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { Set(() => BookingRefNo, ref __bookingRefNo, value); }
        }

        private bool __isUpdateMode;
        public bool IsUpdateMode {
            get { return __isUpdateMode; }
            set { Set(() => IsUpdateMode, ref __isUpdateMode, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __openBookingCommand;
        public ICommand OpenBookingCommand {
            get { return __openBookingCommand ?? (__openBookingCommand = new RelayCommand(OpenBooking)); }
        }
        #endregion

        #region CONSTRUCTOR
        public VoucherDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VOUCHERDTL;
            ModuleTitle = "VOUCHERDTL";
            TitleName = Lang.typeVOUCHERDTL_Core;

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

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                wVoucherCurrCode = SysInfo.mServiceCounter.FirstOrDefault(item => item.RowID == LoginInfo.wServiceCounterRid)?.wCurrCode;
                wVoucherCurrCode = wVoucherCurrCode.IsNull("HKD");
                __oldVoucherResult.wCurrCode = wVoucherCurrCode;

            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                __oldVoucherResult = (GetVoucherLstResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);

                if (__oldVoucherResult != null) {
                    BookingRefNo = __oldVoucherResult.wRefNo;
                    wCorporateRID = __oldVoucherResult.wCorporateRID;
                    wCounterRID = __oldVoucherResult.wCounterRID;
                    wVoucherCurrCode = __oldVoucherResult.wCurrCode;
                    wVoucherType = __oldVoucherResult.wVoucherType;
                    wVoucherValue = __oldVoucherResult.wVoucherValue;
                    wVoucherRefNo = __oldVoucherResult.wVoucherRefNo;
                    wVoucherStatus = __oldVoucherResult.wVoucherStatus;
                    wRemark = __oldVoucherResult.wRemark;

                    IsUpdateMode = true;

                    SelectedCounter = CounterLst?.FirstOrDefault(item => item.Key == wCounterRID.ToString());
                    SelectedLineGrp = CompLineGrpLst?.FirstOrDefault(item => item.Key == wCorporateRID.ToString());

                    IsActive = __oldVoucherResult.wVoucherStatus == 'N';

                    if (!this.IsActive) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                    }
                }
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //出票場館
            if (SelectedCounter == null && !string.IsNullOrWhiteSpace(CounterName)) {
                SelectedCounter = CounterLst?.FirstOrDefault(item => item.Title == CounterName);
                if (SelectedCounter == null) {
                    CounterName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wSellingCounter)));
                    return false;
                }
            }

            //廳圍
            if (SelectedLineGrp == null && !string.IsNullOrWhiteSpace(LineGrpName)) {
                SelectedLineGrp = CompLineGrpLst?.FirstOrDefault(item => item.Title == LineGrpName);
                if (SelectedLineGrp == null) {
                    LineGrpName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wLineGrp)));
                    return false;
                }
            }

            //必需填入出票場館
            if (wCounterRID <= 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgSellingCounterError));
                return false;
            }

            //必需填入消費券種類
            if (string.IsNullOrWhiteSpace(wVoucherType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVoucher, Lang.wType)));
                return false;
            }

            //必需填入貨幣
            if (string.IsNullOrWhiteSpace(wVoucherCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgCurrencyError));
                return false;
            }

            //消費券金額大於0
            if (wVoucherValue < 0) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.wVoucher, Lang.global_msgErrAmountSmallerThanZero));
                return false;
            }

            if (!IsUpdateMode && wFirstVoucherNumber <= 0) {
                //首張消費券號必須大於 0
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wFirstVoucherNumber, " 0"));
                return false;
            }

            if (!IsUpdateMode && wLastVoucherNumber <= 0) {
                //最後一張消費券號必須大於 0 
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wLastVoucherNumber, " 0"));
                return false;
            }

            if (!IsUpdateMode && wFirstVoucherNumber > wLastVoucherNumber) {
                //最後一張消費券號必須大於首張消費券號
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wLastVoucherNumber, Lang.wFirstVoucherNumber));
                return false;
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

                    var _rt = new SetVoucherRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = ParamIn.bActionType != ActionType.INSERT ? new[] {
                        new SetVoucherResult {
                            RowID = __oldVoucherResult.RowID,
                            wCorporateRID = wCorporateRID,
                            wCounterRID = wCounterRID,
                            wRemark = wRemark,
                            wVoucherCurrCode = wVoucherCurrCode,
                            wVoucherRefNo = wVoucherRefNo,
                            wVoucherType = wVoucherType,
                            wVoucherValue = wVoucherValue,
                            wVoucherStatus = wVoucherStatus,
                            wStatus = 'A',
                            wUpdBy = pUpdBy
                        }} : new Func<SetVoucherResult[]>(() => {
                            var _lst = new List<SetVoucherResult>();
                            for (int i = wFirstVoucherNumber; i <= wLastVoucherNumber; i++) {
                                _lst.Add(new SetVoucherResult {
                                    RowID = 0,
                                    wCorporateRID = wCorporateRID,
                                    wCounterRID = wCounterRID,
                                    wRemark = wRemark,
                                    wVoucherCurrCode = wVoucherCurrCode,
                                    wVoucherRefNo = i,
                                    wVoucherType = wVoucherType,
                                    wVoucherValue = wVoucherValue,
                                    wVoucherStatus = wVoucherStatus,
                                    wStatus = 'A',
                                    wUpdBy = pUpdBy
                                });
                            }

                            return _lst.ToArray();
                        })();

                    var _rp = await Task.Run(() => __repository.SetVoucher(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0} - {1}", ParamIn.bActionType.ToString(), Lang.global_msgSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.wShift, ParamIn.bActionType.ToString(), _rp?.msg));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Voucher ", ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareVoucherDtl();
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
                ObservableCollection<Option> _counterLst = null;
                ObservableCollection<Option> _compLineGrpLst = null;
                ObservableCollection<Option> _currencyLst = null;
                ObservableCollection<Option> _voucherTypeLst = null;
                ObservableCollection<Option> _voucherStatusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _counterLst = this.LoadCounterLst(),
                        () => _compLineGrpLst = this.LoadCompanyLineGrp(),
                        () => _currencyLst = Helper.Utils.GetLookupList("CURRENCY", false),
                        () => _voucherTypeLst = Helper.Utils.GetLookupList("VOUCHER_TYPE", false),
                        () => _voucherStatusLst = Helper.Utils.GetLookupList("VOUCHER_STATUS", false));
                });

                this.CounterLst = _counterLst;
                this.CompLineGrpLst = _compLineGrpLst;
                this.CurrencyLst = _currencyLst;
                this.VoucherTypeLst = _voucherTypeLst;
                this.VoucherStatusLst = _voucherStatusLst;
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadCounterLst() {
            var _rt = new GetServiceCounterLstRt() {
                pDefaultHotelCode = "",
                pName = "",
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetServiceCounterLst(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _lst;
        }

        private ObservableCollection<Option> LoadCompanyLineGrp() {
            var _rp = __repository.GetCompanyLineGrpLst();

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _lst.AddRange(_rp?.wLst?.Select(result => new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? result.wLineGrpCompEName.IsNull(result.wLineGrpCompCName) : result.wLineGrpCompCName.IsNull(result.wLineGrpCompEName), Key = result.RowID.ToString() }));

            return _lst;
        }

        private bool CompareVoucherDtl() {
            if (__oldVoucherResult.wCurrCode != wVoucherCurrCode)
                return true;
            else if (__oldVoucherResult.wCounterRID != wCounterRID)
                return true;
            else if (__oldVoucherResult.wVoucherStatus != wVoucherStatus)
                return true;
            else if (__oldVoucherResult.wCorporateRID != wCorporateRID)
                return true;
            else if (__oldVoucherResult.wVoucherType != wVoucherType)
                return true;
            else if (__oldVoucherResult.wVoucherValue != wVoucherValue)
                return true;
            else if (__oldVoucherResult.wRemark != wRemark)
                return true;
            else if (__oldVoucherResult.wVoucherRefNo != wVoucherRefNo)
                return true;

            return false;
        }

        private void OpenBooking() {
            if (!string.IsNullOrWhiteSpace(__oldVoucherResult?.wBookingType) && __oldVoucherResult.wBookingRid > 0) {
                long pBookingRid = __oldVoucherResult.wBookingRid.Value;
                string pFunctionCd = null;
                string pViewName = null;
                string pPageActionType = null;
                bool pShouldPopupDtl = true;

                switch (__oldVoucherResult.wBookingType.ToLower()) {
                    case "heli":
                        pFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGDTL;
                        pViewName = "CRM.Booking.View.BookingHeliDtlView";
                        break;
                    case "airticket":
                        pFunctionCd = ViewModelCode.AIRTICKETPASSENGERINFODTL;
                        pViewName = "CRM.Booking.View.BookingAirTicketDtlView";
                        break;
                    case "ferry":
                        pFunctionCd = ViewModelCode.BOOKINGFERRYDTL;
                        pViewName = "CRM.Booking.View.BookingFerryDtlView";
                        break;
                    case "showticket":
                        pFunctionCd = ViewModelCode.BOOKINGSHOWTICKETDTL;
                        pViewName = "CRM.Booking.View.BookingShowTicketDtlView";
                        break;
                    case "leading_service":
                        pFunctionCd = ViewModelCode.LEADINGSERVICELST;
                        pViewName = "CRM.Booking.View.LeadingServiceDtlView";
                        break;
                    case "tour":
                        pFunctionCd = ViewModelCode.TOURGUIDELST;
                        pViewName = "CRM.Booking.View.TourGuideDtlView";
                        break;
                    case "pickup_service":
                        pFunctionCd = ViewModelCode.PICKUPSERVICEDTL;
                        pViewName = "CRM.Booking.View.PickupServiceDtlView";
                        break;
                    case "pp":
                        pFunctionCd = ViewModelCode.PRIVATEPLANETICKETBOOKINGDTL;
                        pViewName = "CRM.Booking.View.BookingPrivatePlaneDtlView";
                        break;
                    case "chk_in_svc":
                        pFunctionCd = ViewModelCode.BOOKINGCHECKINDTL;
                        pViewName = "CRM.Booking.View.BookingCheckInDtlView";
                        break;
                    case "visa":
                        pFunctionCd = ViewModelCode.VISAAPPLICATIONBOOKINGDTL;
                        pViewName = "CRM.Booking.View.BookingVisaApplicationDtlView";
                        break;
                    case "additionalexpenses":
                        pPageActionType = "ActionAdditionalExpenses";
                        pFunctionCd = ViewModelCode.ADDITIONALEXPENSEDTL; ;
                        pViewName = "CRM.Booking.View.AdditionalExpensesInfoDtlView";
                        break;
                    case "travel_package":
                        pFunctionCd = ViewModelCode.TRAVELAGENCYLST;
                        pViewName = "CRM.Booking.View.BookingTravelPackageDtlView";
                        break;
                    default:
                        pShouldPopupDtl = false;
                        break;
                }

                if (pShouldPopupDtl) {
                    ModelBase _param = new ModelBase() { bRowID = pBookingRid, bMsg = "voucher", bPageActionType = pPageActionType, bActionType = ActionType.UPDATE, bFunctionCd = pFunctionCd };
                    CreatePopup("CRM.Booking.dll", pViewName, "", _param, true, ActionType.UPDATE);
                }
            }
        }
        #endregion
    }
}