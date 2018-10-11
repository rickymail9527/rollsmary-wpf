using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Model.Message;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using RollsMary.Store.View.Popup;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Store.ViewModel {
    public class ChipTranWithdrawViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChipTranWithdrawViewModel>(TypeKey);
        }

        #region properties
        private IStoreRepository _repository;
        #endregion

        #region Constructor
        public ChipTranWithdrawViewModel(IStoreRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private UcAmountViewModel __UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__UcAmountVM == null) {
                    __UcAmountVM = new UcAmountViewModel() { VisCurrCode = Visibility.Collapsed };
                }
                return __UcAmountVM;
            }
            set { Set(() => UcAmountVM, ref __UcAmountVM, value); }
        }

        private bool __IsEnableNewRefNo = true;
        public bool IsEnableNewRefNo {
            get { return __IsEnableNewRefNo; }
            set { Set(() => IsEnableNewRefNo, ref __IsEnableNewRefNo, value); }
        }
        private bool __IsEnableNNChip = true;
        public bool IsEnableNNChip {
            get { return __IsEnableNNChip; }
            set { Set(() => IsEnableNNChip, ref __IsEnableNNChip, value); }
        }
        private Visibility _IsVisSpRefNo;
        public Visibility IsVisSpRefNo {
            get { return _IsVisSpRefNo; }
            set { Set(() => IsVisSpRefNo, ref _IsVisSpRefNo, value); }
        }
        private GetChipTranResult _ChipTranResult;
        public GetChipTranResult ChipTranResult {
            get { return _ChipTranResult; }
            set { Set(() => ChipTranResult, ref _ChipTranResult, value); }
        }
        private bool __IsFocused = false;
        public bool IsFocused {
            get { return __IsFocused; }
            set { Set(() => IsFocused, ref __IsFocused, value); }
        }
        private bool __IsNewFocused = false;
        public bool IsNewFocused {
            get { return __IsNewFocused; }
            set { Set(() => IsNewFocused, ref __IsNewFocused, value); }
        }
        private decimal __MaxNNChip = 0;
        public decimal MaxNNChip {
            get { return __MaxNNChip; }
            set { Set(() => MaxNNChip, ref __MaxNNChip, value); }
        }
        private decimal UcAmountMax = 0;
        //private string _TxtNewRefNo;
        //public string TxtNewRefNo {
        //    get { return _TxtNewRefNo; }
        //    set { Set(() => TxtNewRefNo, ref _TxtNewRefNo, value); }
        //}
        private bool IsSameRefNoloading = false;//用来判断是否调用过SameRefNo判断是否正在加载的sp
        private long? _authByUserRID;
        private string tableName = "";
        private bool IsCheckSecuss = false;
        /// <summary>
        /// 是否新增
        /// </summary>
        public bool IsPageActionNew {
            get {
                if (ParamIn == null) return true;
                return ParamIn.bActionType == ActionType.INSERT;
            }
        }
        #endregion

        #region ICommand
        private ICommand _RefNo_LostFocusCommmand;
        public ICommand RefNo_LostFocusCommmand {
            get {
                if (_RefNo_LostFocusCommmand == null) {
                    _RefNo_LostFocusCommmand = new RelayCommand<string>((value) => OnRefNo_LostFocusCommmand(value));
                }
                return _RefNo_LostFocusCommmand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CHIPTRANWITHDRAW;
            ModuleTitle = "ChipTranWithdraw";
            SetDtlTitleName(Lang.typeCHIPTRANWITHDRAW_Core);
            base.Set_ViewModel();
        }
        public override void Preload() {
            GenTransferGuid();
            LoadData();
            base.Preload();
        }
        public override bool Before_SaveCommand() {
            decimal _maxCachChip = (UcAmountMax > 0) ? UcAmountMax : 0;
            decimal _maxMMChip = (MaxNNChip > 0) ? MaxNNChip : 0;

            var result = DoValidation(new Dictionary<string, bool>() {
                { Lang.global_msgErrCannotBeZero, UcAmountVM.wAmount == 0 && ChipTranResult.wNNChip == 0},
                { Lang.global_msgErrAmountSmallerThanZero, ChipTranResult.wType == 'I' && (UcAmountVM.wAmount < 0 || ChipTranResult.wNNChip < 0)},
                { Lang.global_msgErrNewRefNoRequired, ChipTranResult.wType == 'I' && string.IsNullOrEmpty(ChipTranResult.wNewRefNo.Trim()) && (UcAmountVM.wAmount != _maxCachChip || ChipTranResult.wNNChip != _maxMMChip) && IsEnableNewRefNo == true},
                { Lang.global_msgInfoPlsWaitForChecking, ChipTranResult.wType == 'I' && string.IsNullOrEmpty(ChipTranResult.wNewRefNo.Trim()) && (UcAmountVM.wAmount != _maxCachChip || ChipTranResult.wNNChip != _maxMMChip) && IsSameRefNoloading == true},
            });

            //if (UcAmountVM.wAmount == 0 && ChipTranResult.wNNChip == 0) {
            //    ShowMessage(DialogType.Error, Lang.global_msgErrCannotBeZero);
            //    return false;
            //}
            //else if (ChipTranResult.wType == 'I' && (UcAmountVM.wAmount < 0 || ChipTranResult.wNNChip < 0)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgErrAmountSmallerThanZero);
            //    return false;
            //}
            //else if (ChipTranResult.wType == 'I' && string.IsNullOrEmpty(ChipTranResult.wNewRefNo.Trim()) &&
            //    (UcAmountVM.wAmount != _maxCachChip || ChipTranResult.wNNChip != _maxMMChip) && IsEnableNewRefNo == true) {
            //    ShowMessage(DialogType.Error, Lang.global_msgErrNewRefNoRequired);
            //}
            //else if (ChipTranResult.wType == 'I' && string.IsNullOrEmpty(ChipTranResult.wNewRefNo.Trim()) &&
            //    (UcAmountVM.wAmount != _maxCachChip || ChipTranResult.wNNChip != _maxMMChip) && IsSameRefNoloading == true) {
            //    ShowMessage(DialogType.Information, Lang.global_msgInfoPlsWaitForChecking);

            //}
            //else if (_authByUserRID == null) {
            Check_ActionCodeProcess("UPDATE", new ModelBase() { });
            if (IsCheckSecuss == false) {
                return false;
            }
            //}
            return result && base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private function
        private void LoadData() {
            if (ParamIn != null) {
                /*
                if (ParamIn is EditChipTranMessage && ParamIn.bData is GetCustomerChipTranByRowIDResult) {
                    GetCustomerChipTranByRowIDResult _data = ParamIn.bData as GetCustomerChipTranByRowIDResult;
                    tableName = (ParamIn as EditChipTranMessage).pTableName;//傳進來的表名
                    char _Type=' ';
                    char.TryParse(_data.wType,out _Type);
                    ChipTranResult = new GetChipTranResult() {
                        wRefNo = _data.wRefNo,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                        wShift = string.IsNullOrEmpty(LoginInfo.wInputShift)?new char():LoginInfo.wInputShift.First(),
                        wCounter = LoginInfo.wCounter,
                        wOrgDate = _data.wCurDateTime,
                        wDepositor = _data.wDepositor,
                        wAgentCodeIn = _data.wAgentCodeIn,
                        wChipCode = _data.wChipCode,
                        wTranType = "CR",
                        wStoreType = _data.wStoreType,
                        wType = _Type,//這裡舊版是直接賦值的，可是_data.wType是string,這里就先轉換一下
                        wTotSetAmt_Cash = 0,
                        wTotSetAmt_NN = 0,
                        wStatus = 'C',
                        wLineGrp = LoginInfo.wLineGrp,
                        wCurrCode = _data.wCurrCode
                    };

                    if (_data.wType == "I") {
                        ChipTranResult.wCashChip = _data.wCashPendingAmount ?? _data.wCashChip;
                        UcAmountMax = Utils.GetValueByBase(_data.wCashPendingAmount ?? _data.wCashChip);
                        ChipTranResult.wNNChip = _data.wNNPendingAmount ?? _data.wNNChip;
                        MaxNNChip = Utils.GetValueByBase(_data.wNNPendingAmount ?? _data.wNNChip);
                        IsEnableNewRefNo = !(Utils.GetLoginInfoCtrlParam("IS_AUTOGEN_CHIPI_D_REFNO") == "Y");
                    }
                    else if (_data.wType == "B") {
                        IsVisSpRefNo = Visibility.Collapsed;
                        MaxNNChip = 0;
                        IsEnableNNChip = false;
                    }

                    UcAmountVM.wAmountHKD = _data.wFxRate ?? 0 * _data.wCashChip / Utils.AmtBase();


                }
				*/
            }
        }

        private async void SaveData() {
            ChipTranResult.wShift = string.IsNullOrEmpty(LoginInfo.wInputShift) ? new char() : LoginInfo.wInputShift.First();
            ChipTranResult.wCounter = LoginInfo.wCounter;
            ChipTranResult.wUpdBy = base.UpdateUserRid ?? 0;
            ChipTranResult.wCurDateTime = DateTime.UtcNow.AddHours(8);
            ChipTranResult.wIsInterest = 'N';
            ChipTranResult.wIsInternal = 'N';
            ChipTranResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            ChipTranResult.wFxRate = UcAmountVM.wFxRate;
            ChipTranResult.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;

            //未完成，要調用SetTransferCentre
            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wCustomerRid = ChipTranResult.wCustomerRowID;
            pTM.wDepositor = ChipTranResult.wDepositor;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            int _tmpDtlCount = 1;

            //Create
            #region "Create"
            if (IsPageActionNew) {
                //Gen FROM Record      
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.FROM,
                    wTransferType = TransferType.CHIP,
                    RowID = ChipTranResult.RowID,
                    wAgentCodeIn = ChipTranResult.wAgentCodeIn,
                    wType = ChipTranResult.wType.ToString(),
                    wCompNo = ChipTranResult.wCompNo,
                    wCageCodeIn = ChipTranResult.wCageCodeIn,
                    wCounter = ChipTranResult.wCounter,
                    wAmount = UcAmountVM.wAmount,
                    wCurrCode = UcAmountVM.wCurrCode,
                    wFxRate = UcAmountVM.wFxRate,
                    wRefNo = ChipTranResult.wRefNo,
                    wRemark = ChipTranResult.wRemark,



                    ChipDtl = new ChipTranDtl() {
                        DtlID = _tmpDtlCount,
                        wStoreType = ChipTranResult.wStoreType
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
                _tmpDtlCount++;
            }
            #endregion
            #region "Update"
            else {
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.UPDATE,
                    wTransferType = TransferType.IOU,
                    RowID = ChipTranResult.RowID,
                    wAgentCodeIn = ChipTranResult.wAgentCodeIn,
                    wType = ChipTranResult.wTranType,
                    wCompNo = ChipTranResult.wCompNo,
                    wCageCodeIn = ChipTranResult.wCageCodeIn,
                    wCounter = ChipTranResult.wCounter,
                    wAmount = UcAmountVM.wAmount,
                    wPenalty = 0,
                    wCurrCode = UcAmountVM.wCurrCode,
                    wFxRate = UcAmountVM.wFxRate,
                    wRefNo = ChipTranResult.wRefNo,
                    wRemark = ChipTranResult.wRemark,

                    ChipDtl = new ChipTranDtl() {
                        DtlID = _tmpDtlCount,
                        wStoreType = ChipTranResult.wStoreType
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
            }
            #endregion "Update"
            bool _RtnResult = Set_Transfer(ref pTCM, true);
            if (_RtnResult)
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);


            //調用完成之後
            if (ChipTranResult.wType == 'B') {
                //未處理
                if (LoginInfo.wIsCounter) {
                    Func.SendMoniterMessage(new DualMonDataModel() {
                        wAgentCode = ChipTranResult.wAgentCode,
                        wAgentCName = ChipTranResult.wAgentCName,
                        wType = "CHIP_B",
                        wTranType = ChipTranResult.wTranType,
                        wAmount = (ChipTranResult.wCashChip),
                        wTotalAmount = null
                    });
                }
            }

            if (ChipTranResult.wType == 'I' && ChipTranResult.wTranType == "CR" && !string.IsNullOrEmpty(ChipTranResult.wNewRefNo)) {
                Int64 pRowID = 0;
                if (Int64.TryParse(ChipTranResult.wNewRefNo, out @pRowID) == true) {
                    GetChipTran_RowIDRp _rp = await _repository.GetChipTran_RowIDAsync(pRowID);
                    if (_rp.wRecordCount > 0) {
                        if (LoginInfo.wCompGroupID == "SUNCITY") {
                            var _printObj = new PrintPreviewChipTranMessage() {
                                RowID = ChipTranResult.RowID,
                                wCompNo = LoginInfo.wCompNo,
                                wCompGroupID = LoginInfo.wCompGroupID,
                                wLineGrp = LoginInfo.wLineGrp,
                                wTableName = tableName,

                                wCashChip = ChipTranResult.wCashChip,
                                wCurDateTime = ChipTranResult.wCurDateTime,
                                wDepositor = ChipTranResult.wDepositor,
                                wEmpty = "",
                                wIOURef = ChipTranResult.wIOURefNo,
                                wRefNo = ChipTranResult.wRefNo,
                                wRemark = ChipTranResult.wRemark,
                                pAgentCodeIn = ChipTranResult.wAgentCodeIn
                            };
                            CreatePopup(typeof(PrintPreviewChipTran), "", new ModelBase() { bData = _printObj });
                        } else {
                            //未處理
                            //Print.PrintLayout _pl = new Print.PrintLayout();
                            //_pl.SetLayoutAndPrint(AcsShared.LoginInfo.wCompGroupID, AcsShared.LoginInfo.wCompNo, tableName, AcsShared.LoginInfo.wLineGrp, ddsChipTranNew.DataView.CurrentItem, null, AcsShared.LoginInfo.wPrinterIOU, null);
                        }
                    }
                }
            }

            //這裡差SMS
            GetChipTranResult _data = new GetChipTranResult();
            Int64 _RowID = 0;
            if (Int64.TryParse(ChipTranResult.wNewRefNo, out _RowID) == true) {
                _data.RowID = !string.IsNullOrEmpty(ChipTranResult.wNewRefNo) ? _RowID : ChipTranResult.RowID;
                _data.wAgentCodeIn = ChipTranResult.wAgentCodeIn;
                _data.wType = ChipTranResult.wType;
            }
            if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_MULTLANG") == "Y") {
                string _guid = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_CHIP_BATCHNO);
                //這裡差SMS
            }
        }

        private async void OnRefNo_LostFocusCommmand(string Name) {
            if (ChipTranResult != null) {
                if (ChipTranResult.wType == 'I' && !string.IsNullOrEmpty(ChipTranResult.wRefNo)) {
                    System.Text.RegularExpressions.Regex r = new System.Text.RegularExpressions.Regex("^[a-zA-Z0-9]*$");
                    if (r.IsMatch(ChipTranResult.wRefNo)) {
                        GetChipTranWithSameRefNoRt _rt = new GetChipTranWithSameRefNoRt();
                        _rt.pRefNo = ChipTranResult.wRefNo;
                        _rt.pRowID = ChipTranResult.RowID;
                        IsSameRefNoloading = true;
                        GetChipTranWithSameRefNoRp _rp = await _repository.GetChipTranWithSameRefNo(_rt);
                        if (_rp.wRecordCount > 0) {
                            ShowMessage(DialogType.Caution, Lang.txtMsgInfoSameRefNo);
                            ChipTranResult.wNewRefNo = "";
                            IsNewFocused = true;
                        }
                        IsSameRefNoloading = false;
                    } else {
                        if (Name == "tbRefNo") {
                            IsFocused = true;
                            ChipTranResult.wRefNo = string.Empty;
                        } else if (Name == "tbNewRefNo") {
                            IsNewFocused = true;
                            ChipTranResult.wNewRefNo = string.Empty;
                        }
                        ShowMessage(DialogType.Information, Lang.txtMsgInfoRefNoOnlyAlphaNumeric);
                    }
                }
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "UPDATE") {
                if (base.UpdateAuthRid != null) {
                    _authByUserRID = ChipTranResult.wAuthBy = base.UpdateAuthRid;
                    IsCheckSecuss = true;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgErrWrongAuthBy);
                    IsCheckSecuss = false;
                }
            }
        }
        #endregion
    }
}
