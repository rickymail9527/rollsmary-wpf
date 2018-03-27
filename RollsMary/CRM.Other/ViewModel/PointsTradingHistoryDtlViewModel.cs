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
using System.Windows;

namespace CRM.Other.ViewModel {

    /// <summary>
    /// CRM > 其他 > 積分買賣管理> 成交記錄
    /// </summary>
    public class PointsTradingHistoryDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PointsTradingHistoryDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IOtherRepository _repository;

        #endregion private properties
        public PointsTradingHistoryDtlViewModel(IOtherRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POINTSTRADINGHISTORYDTL;
            ModuleTitle = "POINTSTRADINGHISTORYDTL";
            TitleName = Lang.typePOINTSTRADINGHISTORYDTL_Core;
            base.Set_ViewModel();
        }

        private ObservableCollection<Option> __PointsTypeLst;
        public ObservableCollection<Option> PointsTypeLst {
            get { return this.__PointsTypeLst; }
            set {
                Set(() => PointsTypeLst, ref __PointsTypeLst, value);
                RaisePropertyChanged("PointsTypeLst");
            }
        }
        private string _SelectedPointsType;
        public string SelectedPointsType {
            get { return this._SelectedPointsType; }
            set {
                Set(() => SelectedPointsType, ref _SelectedPointsType, value);
            }
        }

        private ObservableCollection<Option> __TradingTypeLst;
        public ObservableCollection<Option> TradingTypeLst {
            get { return this.__TradingTypeLst; }
            set {
                Set(() => TradingTypeLst, ref __TradingTypeLst, value);
                RaisePropertyChanged("TradingTypeLst");
            }
        }
        private string _SelectedTradingType;
        public string SelectedTradingType {
            get { return this._SelectedTradingType; }
            set {
                Set(() => SelectedTradingType, ref _SelectedTradingType, value);
            }
        }

        private ObservableCollection<Option> __PaymentStatusLst;
        public ObservableCollection<Option> PaymentStatusLst {
            get { return this.__PaymentStatusLst; }
            set {
                Set(() => PaymentStatusLst, ref __PaymentStatusLst, value);
                RaisePropertyChanged("PaymentStatus");
            }
        }
        private string _SelectedPaymentStatus;
        public string SelectedPaymentStatus {
            get { return this._SelectedPaymentStatus; }
            set {
                Set(() => SelectedPaymentStatus, ref _SelectedPaymentStatus, value);
            }
        }


        private long _PointsTradingRid;
        public long PointsTradingRid {
            get { return this._PointsTradingRid; }
            set {
                Set(() => PointsTradingRid, ref _PointsTradingRid, value);

            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
                RaisePropertyChanged("IsEnable");
            }
        }
        private bool __IsEnable_Agent;
        public bool IsEnable_Agent {
            get { return __IsEnable_Agent; }
            set {
                Set(() => IsEnable_Agent, ref __IsEnable_Agent, value);
                RaisePropertyChanged("IsEnable_Agent");
            }
        }

        private GetPointsTradingHistoryResult __PointsTradingHistoryResultData;
        public GetPointsTradingHistoryResult PointsTradingHistoryResultData {
            get { return __PointsTradingHistoryResultData; }
            set {
                Set(() => PointsTradingHistoryResultData, ref __PointsTradingHistoryResultData, value);
                RaisePropertyChanged("PointsTradingHistoryResultData");
            }
        }



        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                }
                return _UcAgentVM;
            }
        }

        private decimal _wPoint = 0;
        public decimal wPoint {
            get { return _wPoint; }
            set {
                if ((value < 0)) {
                    value = value * -1;
                }
                Set(() => wPoint, ref _wPoint, value);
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
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
            }
        }
        public List<CurrencyModel> CurrCodeResult {
            get {
                List<CurrencyModel> _rtn;
                _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y').ToList();
                return _rtn;
            }
        }

        // void __ucAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //  }


        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            IsEnable = true;
            IsEnable_Agent = true;
            UcAgentVM.wIsEnabled = true;


            PointsTradingHistoryResultData = new GetPointsTradingHistoryResult {
                wPoint = 0,
                wMoneyAmt = 0
            };

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadPointsTradingHistory(ParamIn.bRowID);
                } else {
                    PointsTradingHistoryResultData.wPaymentStatus = "UNPAID";
                }
            } else {
                if ((ParamIn.bData as GetPointsTradingResult) != null) {
                    PointsTradingRid = (ParamIn.bData as GetPointsTradingResult).RowID;
                    wDiscountRatio = (ParamIn.bData as GetPointsTradingResult).wTargetDiscountRatio;
                }
                PointsTradingHistoryResultData.wStatus = 'A';
                PointsTradingHistoryResultData.wCrtBy = (long)LoginInfo.wUserRid;
                SelectedPointsType = "";
                SelectedTradingType = "";
                SelectedPaymentStatus = "UNPAID";
                wCurrCode = LoginInfo.wCurrCode;

            }

            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            LoadPointsType();
            LoadTradingType();
            //LoadReceivedByData();                 
            LoadPaymentStatus();


            base.Preload();
        }

        private async void LoadPointsTradingHistory(long pRowID) {
            try {

                GetPointsTradingHistoryRt _rt = new GetPointsTradingHistoryRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetPointsTradingHistoryRp _u = await _repository.GetPointsTradingHistoryAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPointsTradingHistoryResult[] _lst = _u.wLst;
                        PointsTradingHistoryResultData = _lst.FirstOrDefault();
                        PointsTradingRid = _lst.FirstOrDefault().wPointsTradingRid;
                        UcAgentVM.IsShowAgentRemark = false;
                        UcAgentVM.isVisbrdShareInt = Visibility.Collapsed;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = PointsTradingHistoryResultData.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        SelectedPointsType = PointsTradingHistoryResultData.wPointsType;
                        SelectedTradingType = PointsTradingHistoryResultData.wTradingType;
                        SelectedPaymentStatus = PointsTradingHistoryResultData.wPaymentStatus;
                        wCurrCode = PointsTradingHistoryResultData.wCurrCode;
                        wDiscountRatio = PointsTradingHistoryResultData.wDiscountRatio;
                        wPoint = PointsTradingHistoryResultData.wPoint;
                        //UcAmountVM.wCurrCode = PointsTradingHistoryResultData.wCurrCode;
                        //UcAmountVM.wAmount = PointsTradingHistoryResultData.wMoneyAmt;
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #region Command

        //#region SaveCommand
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
            } else if (PointsTradingHistoryResultData.wMoneyAmt <= 0) {
                ShowMessage(DialogType.Caution, Lang.global_txtTransactionValue + ": " + Lang.global_txtAmountInvalid);
                return false;
            } else if (string.IsNullOrEmpty(SelectedPaymentStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wPaymentStatus)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    //if (ParamIn.bActionType == ActionType.INSERT) {
                    //    ParamIn.bActionType = ActionType.UPDATE;  
                    //} else {
                    Run_CloseCommand();
                    //}
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                PointsTradingHistoryResultData.wPointsTradingRid = PointsTradingRid;
                PointsTradingHistoryResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                PointsTradingHistoryResultData.wPointsType = SelectedPointsType;
                PointsTradingHistoryResultData.wTradingType = SelectedTradingType;
                PointsTradingHistoryResultData.wPaymentStatus = SelectedPaymentStatus;
                PointsTradingHistoryResultData.wTradingDate = DateTime.UtcNow.AddHours(8);
                PointsTradingHistoryResultData.wDiscountRatio = wDiscountRatio;
                PointsTradingHistoryResultData.wPoint = wPoint;
                PointsTradingHistoryResultData.wCurrCode = wCurrCode;
                PointsTradingHistoryResultData.wUpdBy = (long)LoginInfo.wUserRid;
                PointsTradingHistoryResultData.wRemark = PointsTradingHistoryResultData.wRemark ?? "";

                if (PointsTradingHistoryResultData.wPaymentTime?.ToString(ConstantString.STR_DATE) == "0001-01-01") {
                    PointsTradingHistoryResultData.wPaymentTime = null;
                }

                SetPointsTradingHistoryRt _rt = new SetPointsTradingHistoryRt();
                GetPointsTradingHistoryResult[] _lst = new GetPointsTradingHistoryResult[1];
                _lst[0] = PointsTradingHistoryResultData;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetPointsTradingHistoryRp _rp = _repository.SetPointsTradingHistory(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading History Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PointsTradingHistoryResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                        if (ParamIn.bActionType == ActionType.INSERT) {
                            LoadPointsTradingHistory(_rp.wLst.FirstOrDefault().RowID);

                        }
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
            if (string.IsNullOrEmpty(PointsTradingHistoryResultData.wDelReason)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDelReason)));
                return false;
            } else {
                return base.Before_DelCommand();
            }
        }

        public override void Run_DelCommand() {
            try {
                PointsTradingHistoryResultData.wStatus = 'T';
                SetPointsTradingHistoryRt _rt = new SetPointsTradingHistoryRt();
                GetPointsTradingHistoryResult[] _lst = new GetPointsTradingHistoryResult[1];
                _lst[0] = PointsTradingHistoryResultData;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetPointsTradingHistoryRp _rp = _repository.SetPointsTradingHistory(_rt, ActionType.DELETE);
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

        private void LoadPaymentStatus() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_HISTORY_STATUS").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                PaymentStatusLst = sList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void LoadPointsType() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TYPE").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                PointsTypeLst = sList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadTradingType() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_TYPE").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                TradingTypeLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void Recal() {
            PointsTradingHistoryResultData.wMoneyAmt = Math.Ceiling(((wDiscountRatio / 100) * wPoint));
        }
    }

}
