using CRM.Other.OtherService;
using CRM.Other.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Other.ViewModel {

    /// <summary>
    /// CRM > 其他 > 積分買賣管理> 成交記錄
    /// </summary>
    public class PointsTradingHistoryDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (__ucAgentVM != null) {
                __ucAgentVM.Reset();
                __ucAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PointsTradingHistoryDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IOtherRepository __repository;

        #endregion private properties
        public PointsTradingHistoryDtlViewModel(IOtherRepository pRepository) {
            __repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POINTSTRADINGHISTORYDTL;
            ModuleTitle = "POINTSTRADINGHISTORYDTL";
            TitleName = Lang.typePOINTSTRADINGHISTORYDTL_Core;
            base.Set_ViewModel();
        }

        private ObservableCollection<Option> __pointsTypeLst;
        public ObservableCollection<Option> PointsTypeLst {
            get { return this.__pointsTypeLst; }
            set { Set(() => PointsTypeLst, ref __pointsTypeLst, value); }
        }

        private string __selectedPointsType;
        public string SelectedPointsType {
            get { return this.__selectedPointsType; }
            set { Set(() => SelectedPointsType, ref __selectedPointsType, value); }
        }

        private ObservableCollection<Option> __tradingTypeLst;
        public ObservableCollection<Option> TradingTypeLst {
            get { return this.__tradingTypeLst; }
            set { Set(() => TradingTypeLst, ref __tradingTypeLst, value); }
        }

        private string __selectedTradingType;
        public string SelectedTradingType {
            get { return this.__selectedTradingType; }
            set { Set(() => SelectedTradingType, ref __selectedTradingType, value); }
        }

        private ObservableCollection<Option> __paymentStatusLst;
        public ObservableCollection<Option> PaymentStatusLst {
            get { return this.__paymentStatusLst; }
            set { Set(() => PaymentStatusLst, ref __paymentStatusLst, value); }
        }

        private string __selectedPaymentStatus;
        public string SelectedPaymentStatus {
            get { return this.__selectedPaymentStatus; }
            set { Set(() => SelectedPaymentStatus, ref __selectedPaymentStatus, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private string __selectedStatus;
        public string SelectedStatus {
            get { return this.__selectedStatus; }
            set {
                Set(() => SelectedStatus, ref __selectedStatus, value);
                if (value == "T") {
                    IsVisible = Visibility.Visible;
                } else {
                    IsVisible = Visibility.Collapsed;
                }
            }
        }

        private long _pointsTradingRid;
        public long PointsTradingRid {
            get { return this._pointsTradingRid; }
            set { Set(() => PointsTradingRid, ref _pointsTradingRid, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        private bool __isEnable_Agent;
        public bool IsEnable_Agent {
            get { return __isEnable_Agent; }
            set { Set(() => IsEnable_Agent, ref __isEnable_Agent, value); }
        }

        private GetPointsTradingHistoryResult __pointsTradingHistoryResult;
        public GetPointsTradingHistoryResult PointsTradingHistoryResult {
            get { return __pointsTradingHistoryResult; }
            set { Set(() => PointsTradingHistoryResult, ref __pointsTradingHistoryResult, value); }
        }



        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel __ucAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (__ucAgentVM == null) {
                    __ucAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.IncludeTerminate = "I";
                }
                return __ucAgentVM;
            }
        }

        private decimal __wPoint = 0;
        public decimal wPoint {
            get { return __wPoint; }
            set {
                if ((value < 0)) {
                    value = value * -1;
                }
                Set(() => wPoint, ref __wPoint, value);
                Recal();

            }
        }

        private decimal _wDiscountRatio = 0;
        public decimal wDiscountRatio {
            get { return _wDiscountRatio; }
            set {
                if ((value < 0)) {
                    value = value * -1;
                }
                Set(() => wDiscountRatio, ref _wDiscountRatio, value);
                Recal();
            }
        }

        private string _wCurrCode = "HKD";
        public string wCurrCode {
            get { return _wCurrCode; }
            set { Set(() => wCurrCode, ref _wCurrCode, value); }
        }
        public List<CurrencyModel> CurrCodeResult {
            get {
                List<CurrencyModel> _rtn;
                _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y').ToList();
                return _rtn;
            }
        }

        private Visibility _isVisible;
        public Visibility IsVisible {
            get { return _isVisible; }
            set { Set(() => IsVisible, ref _isVisible, value); }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {
            this.IsBusy = true;
            IsEnable_Agent = true;
            UcAgentVM.wIsEnabled = true;
            IsVisible = Visibility.Collapsed;

            PointsTradingHistoryResult = new GetPointsTradingHistoryResult {
                wPoint = 0,
                wMoneyAmt = 0
            };

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    bool hasError = await this.LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }
                } else {
                    PointsTradingHistoryResult.wPaymentStatus = "UNPAID";
                }
            } else if (ParamIn.bActionType.Equals(ActionType.DELETE)) {
                if (ParamIn.bRowID > 0) {
                    bool hasError = await this.LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }

                    PointsTradingHistoryResult.wStatus = 'T';
                    SelectedStatus = "T";
                    ParamIn.bActionType = ActionType.UPDATE;
                } else {
                    base.PopupClose();
                }
            } else {
                if ((ParamIn.bData as GetPointsTradingResult) != null) {
                    PointsTradingRid = (ParamIn.bData as GetPointsTradingResult).RowID;
                    wDiscountRatio = (ParamIn.bData as GetPointsTradingResult).wTargetDiscountRatio;
                }
                PointsTradingHistoryResult.wStatus = 'A';
                PointsTradingHistoryResult.wCrtBy = (long)LoginInfo.wUserRid;
                SelectedPointsType = "";
                SelectedTradingType = "";
                SelectedPaymentStatus = "UNPAID";
                SelectedStatus = "A";
                wCurrCode = LoginInfo.wCurrCode;
            }

            IsEnable = PointsTradingHistoryResult?.wStatus == 'T' ? false : true;

            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            this.IsBusy = false;
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && PointsTradingHistoryResult?.RowID > 0 && PointsTradingHistoryResult?.wStatus != 'T');

            base.Preload();
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _paymentStatusLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _pointsTypeLst = null;
                ObservableCollection<Option> _tradingTypeLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _paymentStatusLst = this.LoadPaymentStatus(),
                        () => _statusLst = this.LoadStatus(),
                        () => _pointsTypeLst = this.LoadPointsType(),
                        () => _tradingTypeLst = this.LoadTradingType());
                });

                PaymentStatusLst = _paymentStatusLst;
                StatusLst = _statusLst;
                PointsTypeLst = _pointsTypeLst;
                TradingTypeLst = _tradingTypeLst;

            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private async Task<bool> LoadData(long pRowID) {
            bool hasError = false;
            if (pRowID > 0) {
                GetPointsTradingHistoryRp _getPointsTradingHistoryRp = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _getPointsTradingHistoryRp = this.LoadPointsTradingHistory(pRowID));
                });
                hasError = this.LoadPointsTradingHistroyCallback(_getPointsTradingHistoryRp);
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtMsgNoRecord, pRowID));
            }
            return hasError;
        }

        private GetPointsTradingHistoryRp LoadPointsTradingHistory(long pRowID) {
            GetPointsTradingHistoryRt _rt = new GetPointsTradingHistoryRt() {
                pRowID = pRowID,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetPointsTradingHistory(_rt);
        }

        private bool LoadPointsTradingHistroyCallback(GetPointsTradingHistoryRp _rp) {
            bool hasError = false;
            try {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        GetPointsTradingHistoryResult[] _lst = _rp.wLst;
                        PointsTradingHistoryResult = _lst.FirstOrDefault();
                        PointsTradingRid = _lst.FirstOrDefault().wPointsTradingRid;
                        UcAgentVM.IsShowAgentRemark = false;
                        UcAgentVM.isVisbrdShareInt = Visibility.Collapsed;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = PointsTradingHistoryResult.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        SelectedPointsType = PointsTradingHistoryResult.wPointsType;
                        SelectedTradingType = PointsTradingHistoryResult.wTradingType;
                        SelectedPaymentStatus = PointsTradingHistoryResult.wPaymentStatus;
                        SelectedStatus = PointsTradingHistoryResult.wStatus.ToString();
                        wCurrCode = PointsTradingHistoryResult.wCurrCode;
                        wDiscountRatio = PointsTradingHistoryResult.wDiscountRatio;
                        wPoint = PointsTradingHistoryResult.wPoint;
                    }

                } else {
                    hasError = true;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
            return hasError;
        }

        #region Command

        public override bool Before_SaveCommand() {
            Recal();
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mAgent)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedPointsType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPointsType)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedTradingType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTradeType)));
                return false;
            } else if (wPoint < 0) {
                ShowMessage(DialogType.Caution, Lang.txtPointTrading + " - " + Lang.msgNotAllowLessThanZero);
                return false;
            } else if (wDiscountRatio > 100) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgOverMaxValue, string.Concat(Lang.wTargetDiscount), "100"));
                return false;
            } else if (wDiscountRatio < 0) {
                ShowMessage(DialogType.Caution, Lang.wTargetDiscount + " - " + Lang.msgNotAllowLessThanZero);
                return false;
            } else if (string.IsNullOrEmpty(wCurrCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wCurrCode)));
                return false;
            } else if (PointsTradingHistoryResult.wMoneyAmt <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_txtTransactionValue + ": " + Lang.global_txtAmountInvalid);
                return false;
            } else if (string.IsNullOrEmpty(SelectedPaymentStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPaymentStatus)));
                return false;
            } else if (SelectedStatus == "T" && string.IsNullOrEmpty(PointsTradingHistoryResult.wDelReason)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDelReason)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            try {
                bool isNoError = await SaveResults();
                if (isNoError) {
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private async Task<bool> SaveResults() {
            try {
                PointsTradingHistoryResult.wPointsTradingRid = PointsTradingRid;
                PointsTradingHistoryResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                PointsTradingHistoryResult.wPointsType = SelectedPointsType;
                PointsTradingHistoryResult.wTradingType = SelectedTradingType;
                PointsTradingHistoryResult.wPaymentStatus = SelectedPaymentStatus;
                PointsTradingHistoryResult.wTradingDate = DateTime.UtcNow.AddHours(8);
                PointsTradingHistoryResult.wDiscountRatio = wDiscountRatio;
                PointsTradingHistoryResult.wPoint = wPoint;
                PointsTradingHistoryResult.wCurrCode = wCurrCode;
                PointsTradingHistoryResult.wUpdBy = (long)LoginInfo.wUserRid;
                PointsTradingHistoryResult.wRemark = PointsTradingHistoryResult.wRemark ?? "";
                PointsTradingHistoryResult.wStatus = Convert.ToChar(SelectedStatus);

                if (PointsTradingHistoryResult.wPaymentTime?.ToString(ConstantString.STR_DATE) == "0001-01-01") {
                    PointsTradingHistoryResult.wPaymentTime = null;
                }

                SetPointsTradingHistoryRt _rt = new SetPointsTradingHistoryRt();
                GetPointsTradingHistoryResult[] _lst = new GetPointsTradingHistoryResult[1];
                _lst[0] = PointsTradingHistoryResult;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetPointsTradingHistoryRp _rp = await Task.Factory.StartNew(() => __repository.SetPointsTradingHistory(_rt, ParamIn.bActionType));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading History Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PointsTradingHistoryResult.RowID = _rp.wLst.FirstOrDefault().RowID;

                        //if (ParamIn.bActionType == ActionType.INSERT) {
                        //    await this.LoadData(ParamIn.bRowID);
                        //    IsEnable = PointsTradingHistoryResult?.wStatus == 'T' ? false : true;
                        //}
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading History Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }

        public override bool Before_DelCommand() {
            SelectedStatus = "T";
            if (string.IsNullOrEmpty(PointsTradingHistoryResult.wDelReason)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDelReason)));
                return false;
            } else {
                return base.Before_DelCommand();
            }
        }

        public async override void Run_DelCommand() {
            try {
                PointsTradingHistoryResult.wStatus = 'T';
                SetPointsTradingHistoryRt _rt = new SetPointsTradingHistoryRt();
                GetPointsTradingHistoryResult[] _lst = new GetPointsTradingHistoryResult[1];
                _lst[0] = PointsTradingHistoryResult;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetPointsTradingHistoryRp _rp = await Task.Factory.StartNew(() => __repository.SetPointsTradingHistory(_rt, ActionType.DELETE));
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading History Details", ActionType.DELETE.ToString(), _rp.msg));
                } else {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    base.Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading History Details", ActionType.DELETE.ToString(), ex.Message));
            }
        }

        #endregion

        private ObservableCollection<Option> LoadPaymentStatus() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_HISTORY_STATUS"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }

        private ObservableCollection<Option> LoadStatus() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }

        private ObservableCollection<Option> LoadPointsType() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TYPE"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }

        private ObservableCollection<Option> LoadTradingType() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_TYPE"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }
        private void Recal() {
            PointsTradingHistoryResult.wMoneyAmt = Math.Ceiling(((wDiscountRatio / 100) * wPoint));
        }
    }

}
