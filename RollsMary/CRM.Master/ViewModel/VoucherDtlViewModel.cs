using CRM.Master.MasterService;
using CRM.Master.Service;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class VoucherDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VoucherDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMasterRepository __repository;
        private GetVoucher_MasterResult _voucherResult;
        private GetVoucher_MasterResult _oldVoucherResult;
        #endregion private properties

        private string __wVoucherCurrCode;
        public string wVoucherCurrCode {
            get { return this.__wVoucherCurrCode; }
            set {
                Set(() => wVoucherCurrCode, ref __wVoucherCurrCode, value);
            }

        }

        private decimal __wVoucherValue;
        public decimal wVoucherValue {
            get { return this.__wVoucherValue; }
            set {
                Set(() => wVoucherValue, ref __wVoucherValue, value);
            }
        }

        private ObservableCollection<Option> __currencyLst;
        public ObservableCollection<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private ObservableCollection<Option> __voucherTypeLst;
        public ObservableCollection<Option> VoucherTypeLst {
            get { return this.__voucherTypeLst; }
            set {
                Set(() => VoucherTypeLst, ref __voucherTypeLst, value);
            }
        }

        private ObservableCollection<Option> __counterLst;
        public ObservableCollection<Option> CounterLst {
            get { return this.__counterLst; }
            set {
                Set(() => CounterLst, ref __counterLst, value);
            }
        }

        private ObservableCollection<Option> __compLineGrpLst;
        public ObservableCollection<Option> CompLineGrpLst {
            get { return this.__compLineGrpLst; }
            set {
                Set(() => CompLineGrpLst, ref __compLineGrpLst, value);
            }
        }

        private string __wRemark;
        public string wRemark {
            get { return __wRemark; }
            set {
                Set(() => wRemark, ref __wRemark, value);
            }

        }

        private char __wVoucherStatus;
        public char wVoucherStatus {
            get { return __wVoucherStatus; }
            set {
                Set(() => wVoucherStatus, ref __wVoucherStatus, value);
            }

        }

        private int __wFirstVoucherNumber;
        public int wFirstVoucherNumber {
            get { return this.__wFirstVoucherNumber; }
            set {
                Set(() => wFirstVoucherNumber, ref __wFirstVoucherNumber, value);
            }
        }

        private int __wLastVoucherNumber;
        public int wLastVoucherNumber {
            get { return __wLastVoucherNumber; }
            set {
                Set(() => wLastVoucherNumber, ref __wLastVoucherNumber, value);
            }
        }

        private long __wVoucherRefNo;
        public long wVoucherRefNo {
            get { return this.__wVoucherRefNo; }
            set {
                Set(() => wVoucherRefNo, ref __wVoucherRefNo, value);
            }
        }

        private long __wRowID;
        public long wRowID {
            get { return __wRowID; }
            set {
                Set(() => wRowID, ref __wRowID, value);
            }
        }

        private long __wCorporateRID;
        public long wCorporateRID {
            get { return __wCorporateRID; }
            set {
                Set(() => wCorporateRID, ref __wCorporateRID, value);
            }
        }

        private string __wVoucherType;
        public string wVoucherType {
            get { return __wVoucherType; }
            set {
                Set(() => wVoucherType, ref __wVoucherType, value);
            }
        }

        private long __wCounterRID;
        public long wCounterRID {
            get { return __wCounterRID; }
            set {
                Set(() => wCounterRID, ref __wCounterRID, value);
            }
        }

        private string __relatedBookingTicketNo;
        public string RelatedBookingTicketNo {
            get { return this.__relatedBookingTicketNo; }
            set {
                Set(() => RelatedBookingTicketNo, ref __relatedBookingTicketNo, value);
            }
        }

        private bool __isUpdateMode;
        public bool IsUpdateMode {
            get { return __isUpdateMode; }
            set {
                Set(() => IsUpdateMode, ref __isUpdateMode, value);
            }
        }

        private bool __isVisible;
        public bool IsVisible {
            get { return __isVisible; }
            set {
                Set(() => IsVisible, ref __isVisible, value);
            }
        }
        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        private bool __isDetailEnable;
        public bool IsDetailEnable {
            get { return __isDetailEnable; }
            set {
                Set(() => IsDetailEnable, ref __isDetailEnable, value);
            }
        }
        private bool __isStatusEnable;
        public bool IsStatusEnable {
            get { return __isStatusEnable; }
            set {
                Set(() => IsStatusEnable, ref __isStatusEnable, value);
            }
        }

        private string __lineGrpText;
        public string LineGrpText {
            get {
                return __lineGrpText;
            }
            set {
                Set(() => LineGrpText, ref __lineGrpText, value);
            }
        }
        private string __counterName;
        public string CounterName {
            get {
                return __counterName;
            }
            set {
                Set(() => CounterName, ref __counterName, value);
            }
        }
        private string __lineGrpName;
        public string LineGrpName {
            get {
                return __lineGrpName;
            }
            set {
                Set(() => LineGrpName, ref __lineGrpName, value);
            }
        }
        private ObservableCollection<Option> __voucherStatusLst;
        public ObservableCollection<Option> VoucherStatusLst {
            get { return __voucherStatusLst; }
            set {
                Set(() => VoucherStatusLst, ref __voucherStatusLst, value);
            }
        }
        private Option __selectedCounter;
        public Option SelectedCounter {
            get {
                return __selectedCounter;
            }
            set {
                Set(() => SelectedCounter, ref __selectedCounter, value);
                wCounterRID = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }
        private Option __selectedLineGrp;
        public Option SelectedLineGrp {
            get {
                return __selectedLineGrp;
            }
            set {
                Set(() => SelectedLineGrp, ref __selectedLineGrp, value);
                wCorporateRID = value != null ? Convert.ToInt64(value.Key) : 0;
            }
        }

        private ICommand __openBookingPopupCmd;
        public ICommand OpenBookingPopupCmd {
            get {
                if (__openBookingPopupCmd == null) {
                    __openBookingPopupCmd = new RelayCommand(() => OpenBookingPopup());
                }
                return __openBookingPopupCmd;
            }
        }

        public VoucherDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.VOUCHERDTL;
            ModuleTitle = "VOUCHERDTL";
            TitleName = Lang.typeVOUCHERDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            _oldVoucherResult = new GetVoucher_MasterResult();
            IsActive = true;
            IsDetailEnable = true;
            IsStatusEnable = true;
            LoadData();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _voucherResult = ParamIn.bData as GetVoucher_MasterResult;
                _oldVoucherResult = (GetVoucher_MasterResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                RelatedBookingTicketNo = _voucherResult.wRefNo;
                if (_voucherResult != null) {
                    if (_voucherResult.wVoucherStatus.Equals('I') || _voucherResult.wVoucherStatus.Equals('C')) {
                        IsActive = false;
                        if (_voucherResult.wVoucherStatus.Equals('I')) {
                            IsStatusEnable = false;
                        }
                        if (_voucherResult.wVoucherStatus.Equals('C')) {
                            IsDetailEnable = false;
                        }
                        Set_CommandEnable(CommandLst.ResetCommand, false);
                    }
                    wRowID = _voucherResult.RowID;
                    wCorporateRID = _voucherResult.wCorporateRID;
                    if (CompLineGrpLst != null && CompLineGrpLst.Count > 0 && wCorporateRID > 0) {
                        SelectedLineGrp = CompLineGrpLst.Where(obj => obj.Key == wCorporateRID.ToString()).FirstOrDefault();
                    }
                    wCounterRID = _voucherResult.wCounterRID;
                    if (CounterLst != null && CounterLst.Count > 0 && wCounterRID > 0) {
                        SelectedCounter = CounterLst.Where(obj => obj.Key == wCounterRID.ToString()).FirstOrDefault();
                    }
                    wRemark = _voucherResult.wRemark;
                    wVoucherCurrCode = _voucherResult.wCurrCode;
                    wVoucherType = _voucherResult.wVoucherType;
                    wVoucherValue = _voucherResult.wVoucherValue;
                    wVoucherRefNo = _voucherResult.wVoucherRefNo;
                    wVoucherStatus = _voucherResult.wVoucherStatus;
                    IsUpdateMode = false;
                    IsVisible = true;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                IsUpdateMode = true;
                IsVisible = false;
                wVoucherStatus = 'N';
                wVoucherCurrCode = SysInfo.mServiceCounter.Where(x => x.RowID == LoginInfo.wServiceCounterRid).Select(y => y.wCurrCode).FirstOrDefault();
                _oldVoucherResult.wVoucherStatus = wVoucherStatus;
                _oldVoucherResult.wStatus = 'A';
                _oldVoucherResult.wCurrCode = wVoucherCurrCode;
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
                (string.Equals(this.wVoucherStatus.ToString(), "N", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            //LoadProvinceData();
            wCounterRID = 0;
            wVoucherType = string.Empty;
            wCorporateRID = 0;
            wVoucherCurrCode = "HKD";
            wVoucherValue = 0;
            wFirstVoucherNumber = 0;
            wLastVoucherNumber = 0;
            wVoucherRefNo = 0;
            wRemark = string.Empty;
            base.Run_ResetCommand();
        }
        #endregion

        #region SaveCommand
        public override bool Before_SaveCommand() {
            //出票場館
            if (SelectedCounter == null) {
                if (!string.IsNullOrWhiteSpace(CounterName) && CounterLst != null && CounterLst.Count > 0) {
                    if (CounterLst.Where(obj => obj.Title == CounterName).ToList().Count == 0) {
                        CounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wSellingCounter)));
                        return false;
                    } else {
                        SelectedCounter = CounterLst.Where(dl => dl.Title == CounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(CounterName) && (CounterLst == null || CounterLst.Count == 0)) {
                    CounterName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wSellingCounter)));
                    return false;
                }
            }
            //廳圍
            if (SelectedLineGrp == null) {
                if (!string.IsNullOrWhiteSpace(LineGrpName) && CompLineGrpLst != null && CompLineGrpLst.Count > 0) {
                    if (CompLineGrpLst.Where(obj => obj.Title == LineGrpName).ToList().Count == 0) {
                        LineGrpName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wLineGrp)));
                        return false;
                    } else {
                        SelectedLineGrp = CompLineGrpLst.Where(dl => dl.Title == LineGrpName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(LineGrpName) && (CompLineGrpLst == null || CompLineGrpLst.Count == 0)) {
                    LineGrpName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wLineGrp)));
                    return false;
                }
            }
            if (wCounterRID.Equals(0)) {
                //必需填入出票場館
                ShowMessage(DialogType.Caution, string.Format(Lang.msgSellingCounterError));
                return false;
            } else if (string.IsNullOrEmpty(wVoucherType) || wVoucherType.Trim() == "") {
                //必需填入消費券種類
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wVoucher, Lang.wType)));
                return false;
            } else if (string.IsNullOrEmpty(wVoucherCurrCode) || wVoucherCurrCode.Trim() == "") {
                //必需填入貨幣
                ShowMessage(DialogType.Caution, string.Format(Lang.msgCurrencyError));
                return false;
            } else if (wVoucherValue < 0) {
                //消費券金額大於0
                ShowMessage(DialogType.Caution, string.Concat(Lang.wVoucher, Lang.global_msgErrAmountSmallerThanZero));
                return false;
            } else if (IsUpdateMode && wFirstVoucherNumber.Equals(0)) {
                //必須填入首張消費券號
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wFirstVoucherNumber));
                return false;
            } else if (IsUpdateMode && wFirstVoucherNumber < 0) {
                //首張消費券號必須大於 0
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wFirstVoucherNumber, " 0"));
                return false;
            } else if (IsUpdateMode && wLastVoucherNumber.Equals(0)) {
                //必須填入最後一張消費券號
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wLastVoucherNumber));
                return false;
            } else if (IsUpdateMode && wLastVoucherNumber < 0) {
                //最後一張消費券號必須大於 0 
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wLastVoucherNumber, " 0"));
                return false;
            } else if (IsUpdateMode && wFirstVoucherNumber > wLastVoucherNumber) {
                //最後一張消費券號必須大於首張消費券號
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wLastVoucherNumber, Lang.wFirstVoucherNumber));
                return false;
            }
            if (!string.IsNullOrEmpty(LineGrpText)) {
                if (CompLineGrpLst != null && CompLineGrpLst.Count > 0) {
                    if (CompLineGrpLst.Where(obj => obj.Title.ToString() == LineGrpText.ToString()).FirstOrDefault() == null) {
                        ShowMessage(DialogType.Caution, string.Format(Lang.msgLineGrpError));
                        return false;
                    }
                }
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetVoucherResult> list = new List<SetVoucherResult>();

                if (ParamIn.bActionType == ActionType.INSERT) {
                    for (int i = wFirstVoucherNumber; i < wLastVoucherNumber + 1; i++)
                        list.Add(
                            new SetVoucherResult {
                                RowID = 0,
                                wCorporateRID = wCorporateRID,
                                wCounterRID = wCounterRID,
                                wRemark = wRemark,
                                wUpdDt = DateTime.Now,
                                wVoucherCurrCode = wVoucherCurrCode,
                                wVoucherRefNo = i,
                                wVoucherType = wVoucherType,
                                wVoucherValue = wVoucherValue,
                                wVoucherStatus = wVoucherStatus,
                                wStatus = 'A',
                                wUpdBy = base.UpdateUserRid ?? 0
                            });
                } else if (ParamIn.bActionType == ActionType.UPDATE) {
                    list.Add(
                    new SetVoucherResult {
                        RowID = wRowID,
                        wCorporateRID = wCorporateRID,
                        wCounterRID = wCounterRID,
                        wRemark = wRemark,
                        wUpdDt = DateTime.Now,
                        wVoucherCurrCode = wVoucherCurrCode,
                        wVoucherRefNo = wVoucherRefNo,
                        wVoucherType = wVoucherType,
                        wVoucherValue = wVoucherValue,
                        wVoucherStatus = wVoucherStatus,
                        wStatus = 'A',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                }

                SetVoucherRt rt = new SetVoucherRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetVoucherRp rp = __repository.SetVoucher(rt, ParamIn.bActionType);
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Voucher ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region CloseCommand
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

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetVoucher_MasterResult result = _oldVoucherResult;
                List<SetVoucherResult> list = new List<SetVoucherResult>();
                list.Add(
                    new SetVoucherResult {
                        RowID = result.RowID,
                        wVoucherStatus = 'C',
                        wStatus = 'T',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetVoucherRt rt = new SetVoucherRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetVoucher(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Voucher Delete", ex.Message));
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion

        #endregion

        private bool CompareVoucherDtl() {
            int FirstVoucherNumber = wFirstVoucherNumber;
            int FirstVoucherNumber1 = wLastVoucherNumber;
            if (_oldVoucherResult.wCurrCode != wVoucherCurrCode)
                return true;
            else if (_oldVoucherResult.wCounterRID != wCounterRID)
                return true;
            else if (_oldVoucherResult.wVoucherStatus != wVoucherStatus)
                return true;
            else if (_oldVoucherResult.wCorporateRID != wCorporateRID)
                return true;
            else if (_oldVoucherResult.wVoucherType != wVoucherType)
                return true;
            else if (_oldVoucherResult.wVoucherValue != wVoucherValue)
                return true;
            else if (_oldVoucherResult.wRemark != wRemark)
                return true;
            else if (_oldVoucherResult.wVoucherRefNo != wVoucherRefNo)
                return true;

            return false;
        }
        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private void LoadData() {
            LoadCompanyLineGrp();
            LoadCounterData();
            LoadCurrencyList();
            LoadVoucherTypeList();
            VoucherStatusLst = Helper.Utils.GetLookupList("VOUCHER_STATUS");
        }

        private void LoadCompanyLineGrp() {
            IsBusy = true;
            try {
                ObservableCollection<Option> list = new ObservableCollection<Option>();
                GetCmpLineGrpRp _u = __repository.GetCmpLineGrp();
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetCompanyLineGrp_MasterResult result in _u.wLst) {
                        string name;

                        if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                            name = result.wLineGrpCompEName;
                            if (string.IsNullOrEmpty(name))
                                name = result.wLineGrpCompCName;
                        } else {
                            name = result.wLineGrpCompCName;
                            if (string.IsNullOrEmpty(name))
                                name = result.wLineGrpCompEName;
                        }

                        list.Add(new Option { Title = name, Key = result.RowID.ToString() });
                    }
                }
                CompLineGrpLst = list;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCounterData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> list = new ObservableCollection<Option>();
                GetServiceCounterRp _u = __repository.GetServiceCounter(new GetServiceCounterRt() {
                    @pDefaultHotelCode = "",
                    @pName = "",
                    @pStatus = ' ',
                    bPageSize = 999,
                    bIp = LoginInfo.wCurrentIp
                });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetServiceCounterResult result in _u.wLst.Where(x => x.wStatus.Equals('A')))
                        list.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
                CounterLst = list;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCurrencyList() {
            CurrencyLst = Helper.Utils.GetLookupList("CURRENCY", false);
        }

        private void LoadVoucherTypeList() {
            VoucherTypeLst = Helper.Utils.GetLookupList("VOUCHER_TYPE");
        }

        private void OpenBookingPopup() {
            if (_voucherResult == null || string.IsNullOrEmpty(_voucherResult.wBookingType) || _voucherResult.wBookingRid <= 0) {
                return;
            }
            if (_voucherResult.wBookingType.ToLower().Equals("heli")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingHeliDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("airticket")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingAirTicketDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("ferry")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingFerryDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("showticket")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HELICOPTERTICKETBOOKINGLST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingShowTicketInfoDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("leading_service")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.LEADINGSERVICELST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.LeadingServiceDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("tour")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TOURGUIDELST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.TourGuideDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("pickup_service")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TOURGUIDELST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.PickupServiceDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("pp")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TOURGUIDELST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingPrivatePlaneDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("chk_in_svc")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TOURGUIDELST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingCheckInDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("visa")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TOURGUIDELST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingVisaApplicationDtlView", "", _param, true, ActionType.UPDATE);
            } else if (_voucherResult.wBookingType.ToLower().Equals("additionalexpenses")) {
                ModelBase _param = new ModelBase() { bRowID = Convert.ToInt64(_voucherResult.wBookingRid), bData = null, bMsg = "voucher", bPageActionType = "ActionAdditionalExpenses", bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TOURGUIDELST };
                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.AdditionalExpensesInfoDtlView", "", _param, true, ActionType.UPDATE);
            }
        }
    }
}