using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model;
using RollsMary.Marker.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    public class MarkerReturnDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MarkerReturnDtlViewModel>(TypeKey);
        }

        private MarkerRepository _repository = new MarkerRepository();
        /// <summary>
        /// 如果保存Marker正常，但保存圖片失敗，並且Marker沒有返回RowID，則下次Save時僅更新Photo
        /// </summary>
        private bool __isOnlyUpdatePhoto = false;
        private List<GetAgentAuthByCodeInResult> __AuthLst = new List<GetAgentAuthByCodeInResult>();
        private decimal __MaxPendingAmount = 0;
        private decimal __MaxPenaltyAmount = 0;

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MARKERRETURNDTL;
            //@@ModuleTitle = Lang.typeMARKERRETURNDTL_Core;
            SetDtlTitleName(Lang.typeMARKERRETURNDTL_Core);
            base.Set_ViewModel();
        }
        public override void Preload() {
            GenTransferGuid();
            if (ParamIn != null) {
                FunctionCd = ParamIn.bFunctionCd;
                if (ParamIn.bData != null) {
                    var pData = ParamIn.bData.CastWithPropertyNames<GetIOUTran_ByRowIDResult>();
                    LoadData(pData.RowID);
                    //2019-06-24 OP#30229 獲取個人化設定提示
                    LoadAgentOverdueMarkerSummaryByAgentCodeIn(pData.wAgentCodeIn);
                }
            }
        }
        #region getters and setters
        private UcDateShiftViewModel _UcDateShiftVM;
        public UcDateShiftViewModel UcDateShiftVM {
            get {
                if (_UcDateShiftVM == null) {
                    _UcDateShiftVM = new UcDateShiftViewModel();
                    _UcDateShiftVM.wShift = LoginInfo.wInputShift;
                    _UcDateShiftVM.wDate = LoginInfo.wInputDate;
                }
                return _UcDateShiftVM;
            }
        }

        private UcAmountViewModel _UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (_UcAmountVM == null) {
                    _UcAmountVM = new UcAmountViewModel() { wTxtAmount = Lang.global_txtTotalAmount };
                }
                return _UcAmountVM;
            }
            set { Set(() => UcAmountVM, ref _UcAmountVM, value); }
        }

        private GetIOUTran_ByRowIDResult __IOUTranData;
        public GetIOUTran_ByRowIDResult IOUTranData {
            get { return __IOUTranData; }
            set { Set(() => IOUTranData, ref __IOUTranData, value); }
        }

        private UcCustomerViewModel __UcCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__UcCustomerVM == null) {
                    __UcCustomerVM = new UcCustomerViewModel();
                }
                return __UcCustomerVM;
            }
        }

        //spPenaltyRtn
        private Visibility __VisSpPenaltyRtn;
        public Visibility VisSpPenaltyRtn { get { return __VisSpPenaltyRtn; } set { Set(() => VisSpPenaltyRtn, ref __VisSpPenaltyRtn, value); } }
        //spTotSettleAmount
        private Visibility __VisSpTotSettleAmount;
        public Visibility VisSpTotSettleAmount { get { return __VisSpTotSettleAmount; } set { Set(() => VisSpTotSettleAmount, ref __VisSpTotSettleAmount, value); } }
        //tbCustOnBoard
        private Visibility __VisCustOnBoard = Visibility.Collapsed;
        public Visibility VisCustOnBoard { get { return __VisCustOnBoard; } set { Set(() => VisCustOnBoard, ref __VisCustOnBoard, value); } }

        private decimal __TxtTotSettleAmount;
        public decimal TxtTotSettleAmount { get { return __TxtTotSettleAmount; } set { Set(() => TxtTotSettleAmount, ref __TxtTotSettleAmount, value); } }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set { Set(() => wRemark, ref _wRemark, value); }
        }


        private ObservableCollection<IOUSplitModel> __IOUSplitLst;
        public ObservableCollection<IOUSplitModel> IOUSplitLst {
            get { return __IOUSplitLst; }
            set { Set(() => IOUSplitLst, ref __IOUSplitLst, value); }
        }

        private decimal __wPenaltyRtnAmount;
        public decimal wPenaltyRtnAmount { get { return __wPenaltyRtnAmount; } set { Set(() => wPenaltyRtnAmount, ref __wPenaltyRtnAmount, value); } }

        public string wRefNo {
            get {
                if (IOUSplitLst != null) {
                    return string.Join(",", IOUSplitLst.Select(s => (string)s.wRefNo).ToList());
                } else if (IOUTranData != null) {
                    return IOUTranData.wRefNo;
                } else {
                    return "";
                }
            }
            set { }
        }

        private bool __IsReturnIOUNotify = false;
        public bool IsReturnIOUNotify {
            get {
                return __IsReturnIOUNotify;
            }
            set {
                Set(() => IsReturnIOUNotify, ref __IsReturnIOUNotify, value);
            }
        }

        #endregion

        #region ICommand
        //EditAmountHKDCommand
        private ICommand __GetTotSettleAmount_LostFocus;
        public ICommand GetTotSettleAmount_LostFocus {
            get {
                if (__GetTotSettleAmount_LostFocus == null) {
                    __GetTotSettleAmount_LostFocus = new RelayCommand(GetTotSettleAmount_LostFocusData);
                }
                return __GetTotSettleAmount_LostFocus;
            }
        }
        #endregion

        #region private field
        private GetIOUTran_ByRowIDResult _data = null;
        private bool __returnIOUPenaltyOnly = false;
        private string __isEnableCashContractNo = "";
        private string __isEnableCashPrintContractNo = "";
        #endregion

        #region public function

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_SaveCommand() {
            if (!Validation()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override bool Before_SavePrintCommand() {
            if (!Validation()) {
                return false;
            }
            return base.Before_SavePrintCommand();
        }

        public override void Run_SavePrintCommand() {
            SaveData(true);
            base.Run_SavePrintCommand();
        }

        #endregion

        #region function
        private async void LoadData(long pRowID) {
            GetIOUTran_ByRowIDResult pData = null;
            GetIOUTran_ByRowIDRt _rt = new GetIOUTran_ByRowIDRt() { pRowID = pRowID };
            GetIOUTran_ByRowIDRp _rp = await _repository.GetIOUTran_ByRowID(_rt);
            if (_rp.msg == "OK") {
                pData = _rp.wLst;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                return;
            }

            LoadIOUTran_ByGuid(pData.wGuid);

            this._data = pData;
            //在Set_InitObject函数里面
            if (_data.wCompNo != LoginInfo.wCompNo) {                // 現金
                if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y" && _data.wPenaltyAmount > 0) {
                    __returnIOUPenaltyOnly = true;
                    UcAmountVM.IsReadOnlywAmount = true;
                }
                Run_CloseCommand();
                ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                return;
            }

            string _tranType = "";
            if (_data.wTranType == "IO")
                _tranType = "IR";
            else if (_data.wTranType == "SO")
                _tranType = "SR";
            else if (_data.wTranType == "CIO")
                _tranType = "CIR";
            else if (_data.wTranType == "PO")
                _tranType = "PR";

            //           
            if (_data.wIOUType == "CH") {
                //@@ModuleTitle = this.TitleName; //"ePopupMarkerReturn_C Dtl";//舊版本裏面是this.Name
            } else {
                //@@ModuleTitle = this.TitleName;// "ePopupMarkerReturn";
            }

            //call GetCustWinLossTranOnBoard
            loadCustWinLoss(_data.wAgentCodeIn, _data.wCageCodeIn);

            IOUTranData = new GetIOUTran_ByRowIDResult() {
                wRefNo = _data.wRefNo,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),//這裡記得看一下是否為char
                wCounter = LoginInfo.wCounter ?? "",//這裡記得看一下是否為char
                wOrgDate = _data.wOrgDate,
                wBorrower = _data.wBorrower,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wAgentCode = _data.wAgentCode,
                wAgentCName = _data.wAgentCName,
                wAgentCodeIn = _data.wAgentCodeIn,
                wAgentCodeInRoll = _data.wAgentCodeInRoll,
                wAgentStaff = _data.wAgentStaff,
                wGuarantorCodeIn = _data.wGuarantorCodeIn,
                wBPlayRefNo = _data.wBPlayRefNo,
                wAmount = (__returnIOUPenaltyOnly == true) ? 0 : (decimal)Math.Round(_data.wPendingAmount ?? 0, 0),
                wAmountHKD = (__returnIOUPenaltyOnly == true) ? 0 : (decimal)Math.Round(_data.wPendingAmountHKD ?? 0, 0),
                wPenaltyRtnAmount = ((SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y") ? _data.wPenaltyAmount ?? 0 : 0),
                wTranType = _tranType,
                wCreditDay = _data.wCreditDay,
                wCurrCode = _data.wCurrCode,
                wFxRate = _data.wFxRate,
                wRateType = _data.wRateType,
                wIOUType = _data.wIOUType,
                wLastSettleDate = _data.wLastSettleDate,
                wTotSetAmt = 0,
                wTotSetAmtHKD = 0,
                wStatus = 'O',
                wIDNo = _data.wIDNo,
                wCustomerRowID = _data.wCustomerRowID,
                wBadDebt = "N",
                wIOUContractNo = _data.wIOUContractNo,
                wIOUContractNoAgentCodeIn = _data.wIOUContractNoAgentCodeIn,
                wReturnType = _data.wReturnType,
                wCashIOUContractNo = _data.wCashIOUContractNo,
                wIsVoid = 'N',
                wSettleCompNo = LoginInfo.wCompNo,
                wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                wSourceCurrCode = _data.wSourceCurrCode
            };

            //这里缺少LoadAuth()
            LoadAuth();
            if (IOUTranData.wRateType == 'M') {//月Rate
                UcAmountVM.IsMonthRate = true;
                UcAmountVM.wSourceCurrCode = IOUTranData.wSourceCurrCode;
            }
            //UcAmountVM.wAmount = (IOUTranData.wAmount + IOUTranData.wPenaltyRtnAmount ?? 0);

            UcCustomerVM.wAgentCodeIn = IOUTranData.wAgentCodeIn;
            UcCustomerVM.wCustCName = IOUTranData.wBorrower;

            VisSpPenaltyRtn = (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y") ? Visibility.Visible : Visibility.Collapsed;
            VisSpTotSettleAmount = (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y") ? Visibility.Visible : Visibility.Collapsed;
            if (IOUTranData.wPenaltyRtnAmount == 0) {
                VisSpPenaltyRtn = Visibility.Collapsed;
                VisSpTotSettleAmount = Visibility.Collapsed;
            }

            //if (IOUTranData.wCurrCode != LoginInfo.wCurrCode ) {
            //    //ucAmount.BindingCurCode = ((vwIOUTran)ddsIOUTran.DataView.CurrentItem).wCurrCode;
            //    //ucAmount.HideHKDControlswoCB = false;
            //    //ucAmount.EnableCurCode = false;
            //    //ucAmount.EnableHKD = false;
            //    //這裡需要看一下是否和UcAmountVM對應
            UcAmountVM.wCurrCode = IOUTranData.wCurrCode;
            UcAmountVM.IsEnabledwCurrCode = false;
            //    UcAmountVM.IsReadOnlywAmount = true;
            //}

            //這裡缺少一個sp   GetMSysTableByItemCodeQuery
            LoadMSysTableByItemCode("IS_ENABLE_CASHCONTRACTNO");
            LoadMSysTableByItemCode("IS_ENABLE_PRINT_CASHCONTRACTNO");
            RaisePropertyChanged("wRefNo");
        }


        private async void LoadAgentOverdueMarkerSummaryByAgentCodeIn(string pAgentCodeIn) {
            IsReturnIOUNotify = false;
            if (string.IsNullOrWhiteSpace(pAgentCodeIn)) {
                return;
            }
            var _rp = await _repository.GetAgentOverdueMarkerSummaryByAgentCodeIn(new GetAgentOverdueMarkerSummaryByAgentCodeInRt { pAgentCodeIn = pAgentCodeIn });
            if (_rp.msg == "OK") {
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    if (_rp.wLst[0].IsReturnIOUNotify == "Y") {
                        IsReturnIOUNotify = true;
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

        }

        private bool Validation() {
            var _bRe = DoValidation(new Dictionary<string, bool>() {
                {string.Format(Lang.global_msgErrFieldCannotBeZero,Lang.wSumAmount), UcAmountVM.wAmount == 0 && wPenaltyRtnAmount == 0 },
                { Lang.global_msgInfoReturnTypeIsRequired,string.IsNullOrEmpty(IOUTranData.wReturnType) && UcAmountVM.wAmount != 0 },
                {Lang.global_msgErrBorrowerRequired, string.IsNullOrWhiteSpace(UcCustomerVM.wCustCName)},
                {Lang.global_msgErrOverSettleAmount, UcAmountVM.wAmount > __MaxPendingAmount},
                {Lang.global_msgErrOverSettlePenaltyAmount, wPenaltyRtnAmount > __MaxPenaltyAmount}
            });

            //2019-06-24 OP#30229 提示已電話通知上線
            if (_bRe && IsReturnIOUNotify) {
                return MessageBox.Show(Lang.msgAskConfirmTelInformUpLvl, "", MessageBoxButton.OKCancel) == MessageBoxResult.OK;
            }

            return _bRe;
            /*
            if (UcAmountVM.wAmount == 0 && IOUTranData.wPenaltyRtnAmount == 0) {
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgErrCannotBeZero);
                ShowMessage(DialogType.Error, Lang.global_msgErrCannotBeZero);
                return false;
            } else if (string.IsNullOrEmpty(IOUTranData.wReturnType) && UcAmountVM.wAmount != 0) {
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgInfoReturnTypeIsRequired);
                ShowMessage(DialogType.Error, Lang.global_msgInfoReturnTypeIsRequired);
                return false;
            } else if (string.IsNullOrWhiteSpace(UcCustomerVM.wCustCName) == null) {
                //AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgInfoPlsInput + " " + Lang.txtReturnDateTime);
                ShowMessage(DialogType.Error, Lang.global_msgErrBorrowerRequired);
                return false;
            } else {
                //btnSave.IsEnabled = btnCancel.IsEnabled = false;
                //ctlBusy.IsBusy = true;
                //__updByActionCode = ucActionCode.BindingSubmitCode;
                //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsPageAction.New);
            }
            return true;
            */

        }

        private void SaveData(bool pIsPrint = false) {
            IOUTranData.wAmount = UcAmountVM.wAmount;
            IOUTranData.wAmountHKD = UcAmountVM.wAmount * UcAmountVM.wFxRate;
            IOUTranData.wPenaltyRtnAmount = IOUTranData.wPenaltyRtnAmount;
            IOUTranData.wPenaltyRtnAmountHKD = IOUTranData.wPenaltyRtnAmount * IOUTranData.wFxRate;
            IOUTranData.wCurDateTime = DateTime.UtcNow.AddHours(8);
            IOUTranData.wCheckOutDateTime = DateTime.UtcNow.AddHours(8);
            IOUTranData.wSMSSelected = "N";

            IOUTranData.wUpdBy = base.UpdateUserRid ?? 0;
            IOUTranData.wAuthBy = base.UpdateAuthRid ?? 0;
            IOUTranData.wUpdDt = DateTime.UtcNow.AddHours(8);
            // 记录打印的Remark
            wRemark = IOUTranData.wRemark;
            /*
            SetIOUTranRt pRt = new SetIOUTranRt();
            List<GetIOUTran_ByRowIDResult> SetIOUTranList=new List<GetIOUTran_ByRowIDResult>();
            SetIOUTranList.Add(IOUTranData);
            pRt.pIOUTranData=SetIOUTranList.ToArray();
            pRt.bActionType='I';
            SetIOUTranRp _rp = await _repository.SetIOUTran(pRt);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            }
            else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }
             * */


            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            // pTM.wIDNo = UcCustomerVM.CustomerData.wid
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            int _tmpDtlCount = 1;
            int _tmpTranID = 1;
            decimal _tmpRtnAmount = UcAmountVM.wAmount;
            decimal _tmpRtnPenaltyAmount = wPenaltyRtnAmount;

            decimal _tmpRealRtnAmount = 0;
            decimal _tmpRealRtnPenaltyAmount = 0;

            //Create
            #region "Create"
            foreach (var item in IOUSplitLst.OrderByDescending(o => o.RowID)) {

                if (_tmpRtnAmount > 0 || _tmpRtnPenaltyAmount > 0) {
                    _tmpRealRtnAmount = 0;
                    _tmpRealRtnPenaltyAmount = 0;

                    if (_tmpRtnAmount <= item.wPendingAmount) {
                        _tmpRealRtnAmount = _tmpRtnAmount;
                    } else {
                        _tmpRealRtnAmount = item.wPendingAmount;
                    }

                    if (_tmpRtnPenaltyAmount <= item.wPenaltyAmount) {
                        _tmpRealRtnPenaltyAmount = _tmpRtnPenaltyAmount;
                    } else {
                        _tmpRealRtnPenaltyAmount = item.wPenaltyAmount;
                    }

                    _tmpRtnAmount = _tmpRtnAmount - _tmpRealRtnAmount;
                    _tmpRtnPenaltyAmount = _tmpRtnPenaltyAmount - _tmpRealRtnPenaltyAmount;

                    if (_tmpRealRtnAmount + _tmpRealRtnPenaltyAmount > 0) {

                        //Gen FROM Record
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = _tmpTranID,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.FROM,
                            wTransferType = TransferType.CASH,
                            RowID = 0,
                            wAgentCodeIn = _data.wAgentCodeIn,
                            wType = "",
                            wCompNo = IOUTranData.wCompNo,
                            wCageCodeIn = IOUTranData.wCageCodeIn,
                            wCounter = IOUTranData.wCounter,
                            //wAmount = (IOUTranData.wAmount ?? 0) + (IOUTranData.wPenaltyRtnAmount ?? 0),
                            wAmount = _tmpRealRtnAmount + _tmpRealRtnPenaltyAmount,
                            wCurrCode = IOUTranData.wCurrCode,
                            wFxRate = IOUTranData.wFxRate ?? 0,
                            wRefNo = "",
                            wRemark = IOUTranData.wRemark,
                        });
                        _tmpDtlCount++;

                        //Gen To Record
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = _tmpTranID,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.TO,
                            wTransferType = TransferType.IOU,
                            RowID = item.RowID,
                            wAgentCodeIn = IOUTranData.wAgentCodeIn,
                            wType = IOUTranData.wIOUType,
                            wCompNo = IOUTranData.wCompNo,
                            wCageCodeIn = IOUTranData.wCageCodeIn,
                            wCounter = IOUTranData.wCounter,
                            //wAmount = IOUTranData.wAmount ?? 0,
                            //wPenalty = IOUTranData.wPenaltyRtnAmount ?? 0,
                            wAmount = _tmpRealRtnAmount,
                            wPenalty = _tmpRealRtnPenaltyAmount,
                            wCurrCode = IOUTranData.wCurrCode,
                            wFxRate = IOUTranData.wFxRate ?? 0,
                            //wRefNo = IOUTranData.wRefNo,
                            wRefNo = item.wRefNo,
                            wRemark = IOUTranData.wRemark,
                            IOUDtl = new IOUTranDtl() {
                                DtlID = _tmpDtlCount,
                                wReturnType = IOUTranData.wReturnType,
                                wTranType = IOUTranData.wTranType,
                                wAgentCodeInRoll = IOUTranData.wAgentCodeInRoll,
                                wBPlayRefNo = IOUTranData.wBPlayRefNo,
                                wOrgDate = IOUTranData.wOrgDate,
                                wRateType = IOUTranData.wRateType,
                                wCreditAgentCodeIn = item.wAgentCodeIn,
                                wRollSource = item.wRollSource,
                            }
                        });

                        _tmpDtlCount++;
                        _tmpTranID++;
                    }
                }
            }
            #endregion "Create"

            pTCM.pTM = pTM;
            if (__isOnlyUpdatePhoto) {
                Save_Image(IOUTranData.wCustomerRowID.ToString());
                Run_CloseCommand();
                return;
            }

            //OP#25936,Poker 退碼
            if (ParamIn.bType == ViewModelCode.POKERCENTREDTL) {
                if (pTCM.pTME == null) {
                    pTCM.pTME = new TransferModelExtend();
                }
                pTCM.pTME.FlowCd = ViewModelCode.POKERCENTREDTL;
                pTCM.pTME.PokerTranCentreRowID = ParamIn.bRowID;
                pTCM.pTME.RecType = ParamIn.bMsg;
            }

            bool _RtnResult = Set_Transfer(ref pTCM, true);
            if (_RtnResult) {

                //sendMessage
                if (LoginInfo.wIsCounter) {
                    GetAgentSelfTotalAmtByAgentCodeInRt rt = new GetAgentSelfTotalAmtByAgentCodeInRt();
                    rt.pAgentCodeIn = _data.wAgentCodeIn;
                    GetAgentSelfTotalAmtByAgentCodeInRp _c = _repository.GetAgentSelfTotalAmtByAgentCodeIn(rt);
                    if (_c.msg == "OK") {
                        _data.wAgentSelfTotalAmount = _c.wAgentSelfTotalAmount + ((IOUTranData.wTranType == "IR" || IOUTranData.wTranType == "SR" || IOUTranData.wTranType == "CIR") ? -1 : 1) * IOUTranData.wAmount; ;

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                    }
                    Func.SendMoniterMessage(new DualMonDataModel() {
                        wAgentCode = _data.wAgentCode,
                        wAgentCName = _data.wAgentCName,
                        wType = "IOU",
                        wTranType = IOUTranData.wTranType,
                        wAmount = IOUTranData.wAmount,
                        wTotalAmount = (_data.wBorrower == _data.wAgentCName || __AuthLst.Where(q => q.wCName == _data.wBorrower).Any()) ? _data.wAgentSelfTotalAmount : null
                    });
                }


                Messenger.Default.Send<MessengerAction>(MessengerAction.RETURN_REFRESH);
                __isOnlyUpdatePhoto = true;
                long _tempRowId = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranData.wTranType).FirstOrDefault().RowID ?? -1;
                if (_tempRowId > 0) {
                    ParamIn.bRowID = _tempRowId;
                    ParamIn.bActionType = ActionType.UPDATE;
                } else {
                    __isOnlyUpdatePhoto = true;
                }


                if (UcCustomerVM.UcPhotoVM.NewPhoto) {
                    if (!__isOnlyUpdatePhoto) {
                        LoadData(_tempRowId);
                    }
                    //Save Image
                    string _customerRID = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranData.wTranType).FirstOrDefault().wCustomerRID.ToString();
                    IOUTranData.wCustomerRowID = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranData.wTranType).FirstOrDefault().wCustomerRID;
                    Save_Image(_customerRID, pIsPrint);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                }

                if (pIsPrint) {
                    //方法裏有close
                    BasePrint(pTCM.TransferCentreResult);
                    //Print(_tempRowId);
                } else {
                    Run_CloseCommand(_RtnResult);
                }
            }
        }

        private void Save_Image(string pCustomerRID, bool pIsPrint = false) {
            if (UcCustomerVM.UcPhotoVM.SaveFile(pCustomerRID)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //if (pIsPrint) {
                //    Print(ParamIn.bRowID);
                //} else {
                //    Run_CloseCommand();
                //}
            }
        }
        private async void SaveAndPrintData() {
            SaveData(true);
        }

        private async void LoadAuth() {
            //call sp GetAuth
            GetAgentAuthByCodeInRt _rt = new GetAgentAuthByCodeInRt() { pAgentCodeIn = IOUTranData.wAgentCodeIn, pType = "IOU" };
            GetAgentAuthByCodeInRp _rp = await _repository.GetAgentAuthByCodeIn(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                __AuthLst = _rp.wLst.ToList();
            }
        }

        private async void LoadCustomerPhoto() {
            //call sp GetCustomerPhoto,這裡跟營運一樣，倒是copy
        }

        private async void loadCustWinLoss(string wAgentCodeIn, string wCageCodeIn) {
            //call sp GetCustWinLossTranOnBoard
            GetCustWinLossTranOnBoardRt pRt = new GetCustWinLossTranOnBoardRt();
            pRt.pAgentCodeIn = wAgentCodeIn;
            pRt.pCageCodeIn = wCageCodeIn;
            pRt.pLineGrp = LoginInfo.wLineGrp;

            GetCustWinLossTranOnBoardRp _rp = new GetCustWinLossTranOnBoardRp();
            _rp = await _repository.GetCustWinLossTranOnBoard(pRt);
            VisCustOnBoard = _rp.wRecordCount > 1 ? Visibility.Visible : Visibility.Collapsed;
        }

        private void GetTotSettleAmount_LostFocusData() {
            TxtTotSettleAmount = UcAmountVM.wAmount + IOUTranData.wPenaltyRtnAmount ?? 0;
        }

        private void LoadMSysTableByItemCode(string pItemCode) {
            if (pItemCode == "IS_ENABLE_CASHCONTRACTNO") {
                __isEnableCashContractNo = SysInfo.GetLoginInfoSysParam(pItemCode);
            } else if (pItemCode == "IS_ENABLE_PRINT_CASHCONTRACTNO") {
                __isEnableCashPrintContractNo = SysInfo.GetLoginInfoSysParam(pItemCode);
            }
        }

        private void Print(long pRowID) {
            BaseSinglePrint(pRowID, TransferType.IOU.ToString());
            //GetIOUTran_ByRowIDRt _prt = new GetIOUTran_ByRowIDRt() { pRowID = pRowID };
            //GetIOUTran_ByRowIDRp _prp = await _repository.GetIOUTran_ByRowID(_prt);
            //if (_prp.msg == "OK" && _prp.wLst == null) {
            //    ShowMessage(DialogType.Error, Lang.global_msgErrHasNoDataToPrint);
            //    return;
            //}
            //var IOUTranResult = _prp.wLst;
            //if ((IOUTranResult.wPenaltyRtnAmount ?? 0) > 0) {
            //    IOUTranResult.wIOUType = "IOU";
            //    var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //        RowID = -1,
            //        wCompGroupID = LoginInfo.wCompGroupID,
            //        wCompNo = LoginInfo.wCompNo,
            //        wLineGrp = LoginInfo.wLineGrp,
            //        wTableName = "Marker_Return",
            //        wSource = IOUTranResult,
            //        wPrinterName = LoginInfo.wPrinterIOU
            //    };
            //    CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //                new ModelBase() { bData = printObj });
            //} else {
            //    if (IOUTranResult.wCompLocationGrp == "aust01" || IOUTranResult.wCompLocationGrp == "aust02") {
            //        var printObject = new GetIOUTran_RptAustResult();
            //        if (pRowID > 0) {
            //            var _rt = new GetIOUTran_RptAustRt() {
            //                RowID = pRowID,
            //                pIsEnablePrintContractNo = __isEnableCashPrintContractNo
            //            };
            //            var _rp = await _repository.GetIOUTran_RptAust(_rt);
            //            if (_rp.msg == "OK") {
            //                printObject = _rp.m_result;
            //            }
            //        }
            //        var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //            RowID = -1,
            //            wCompGroupID = LoginInfo.wCompGroupID,
            //            wCompNo = LoginInfo.wCompNo,
            //            wLineGrp = LoginInfo.wLineGrp,
            //            wTableName = "Marker_Aust",
            //            wSource = printObject,
            //            wPrinterName = LoginInfo.wPrinterIOU
            //        };
            //        CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //                    new ModelBase() { bData = printObj });
            //    } else {
            //        var printObject = new GetPrintData_IOUTranResult();
            //        if (pRowID > 0) {
            //            var rt = new GetPrintData_IOUTranRt() {
            //                pRowId = pRowID,
            //                pIsEnablePrintContractNo = __isEnableCashPrintContractNo,
            //                pIsIOURefNo_AutoGen = true,
            //                pExtLineGrp = LoginInfo.wExtLineGrp
            //            };
            //            GetPrintData_IOUTranRp _rp = await _repository.GetPrintData_IOUTran(rt);
            //            if (_rp.msg == "OK") {
            //                printObject = _rp.wResult;
            //            }
            //        }

            //        var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //            RowID = -1,
            //            wCompGroupID = LoginInfo.wCompGroupID,
            //            wCompNo = LoginInfo.wCompNo,
            //            wLineGrp = LoginInfo.wLineGrp,
            //            wTableName = "Marker",
            //            wSource = printObject,
            //            wPrinterName = LoginInfo.wPrinterIOU
            //        };
            //        CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //                    new ModelBase() { bData = printObj });
            //    }
            //}

        }

        private async void LoadIOUTran_ByGuid(string pGuid) {

            GetIOUTran_ByGuidRp _rp = await _repository.GetIOUTran_ByGuidAsync(new GetIOUTran_ByGuidRt() { pGuid = pGuid });
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    IOUSplitLst = new ObservableCollection<IOUSplitModel>();
                    foreach (var item in _rp.wLst) {
                        IOUSplitLst.Add(new IOUSplitModel() {
                            wAgentCodeIn = item.wAgentCodeIn,
                            wAgentCode_Display = item.wAgentCode_Display,
                            RowID = item.RowID,
                            wRefNo = item.wRefNo,
                            wAmount = item.wAmount,
                            wPendingAmount = item.wPendingAmount,
                            wPenaltyRtnAmount = item.wPenaltyRtnAmount,
                            wPenaltyAmount = item.wPenaltyAmount,
                            wTranType = item.wTranType,
                            wRollSource = item.wRollSource,
                            wContractNo = item.wContractNo,
                            wCreditDay = item.wCreditDay,
                            wPenaltyRate = item.wPenaltyRate,
                            wBadDebt = item.wBadDebt,

                            wConditionType = item.wConditionType
                        });

                        wPenaltyRtnAmount = item.wTTLPenalty;
                        UcAmountVM.wAmount = ParamIn.bType == ViewModelCode.POKERCENTREDTL ? 0 : item.wTTLPendingAmount;   //OP#25936,Poker 退碼,wAmount 默認0


                        __MaxPendingAmount = item.wTTLPendingAmount;
                        __MaxPenaltyAmount = item.wTTLPenalty;

                        RaisePropertyChanged("wRefNo");
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        #endregion
    }
}
