using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupTransferCentreViewModel : ViewModelBase {

        public BaseRepository __repository = new BaseRepository();

        protected RelayCommand _CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private bool __isBusy1;

        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }

        private bool _IsGroupTran = true;
        public bool IsGroupTran {
            get { return _IsGroupTran; }
            set {
                Set(() => IsGroupTran, ref _IsGroupTran, value);
            }
        }

        private string __IsFlowTransferCentre = "N";
        public string IsFlowTransferCentre { get { return __IsFlowTransferCentre; } set { Set(() => IsFlowTransferCentre, ref __IsFlowTransferCentre, value); } }

        private bool _IsShowInternalTran;
        public bool IsShowInternalTran {
            get { return _IsShowInternalTran; }
            set {
                Set(() => IsShowInternalTran, ref _IsShowInternalTran, value);
                if (value) {
                    //Show
                    TransferResult = ((TransferCentreModel)ParamIn).TransferCentreResult;
                } else {
                    //Hide
                    TransferResult = new ObservableCollection<SetTransferCentreResult>(((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wIsInternalTran == 'N').ToList());
                }
            }
        }

        private bool _IsShowRemark = true;
        public bool IsShowRemark {
            get { return _IsShowRemark; }
            set {
                Set(() => IsShowRemark, ref _IsShowRemark, value);
                if (value) {
                    //Show
                    HideColumns = "";
                } else {
                    //Hide
                    HideColumns = "11,12";
                    //Hide for Counter
                    //HideColumns = "12,13";
                }
            }
        }

        //joe
        private ObservableCollection<PrintLayoutViewModel> __PrintLayoutLst = new ObservableCollection<PrintLayoutViewModel>();

        public ObservableCollection<PrintLayoutViewModel> PrintLayoutLst {
            get {
                return __PrintLayoutLst;
            }
            set {
                Set(() => PrintLayoutLst, ref __PrintLayoutLst, value);
            }
        }

        public System.Windows.Input.ICommand SubmitCommand {
            get {
                return Binding_RelayCommand(CommandLst.SaveCommand);
            }
        }

        private ObservableCollection<SetTransferCentreResult> _TransferResult;
        public ObservableCollection<SetTransferCentreResult> TransferResult {
            get { return _TransferResult == null ? _TransferResult : new ObservableCollection<SetTransferCentreResult>(_TransferResult.Where(q => q.wTransferTranType != "CHECK").ToList()); }
            set { Set(() => TransferResult, ref _TransferResult, value);

                TransferResultGroup = new ObservableCollection<SetTransferCentreResult>();
                if (_TransferResult.Count() >  0) {
                    var result = from tg in _TransferResult.Where(w => (w.wIsInternalTran == 'N' || IsShowInternalTran) && w.wAction == 'Y')
                                 group tg by new { tg.wCageCodeIn, tg.wTranAgentCodeIn, tg.wTranAgentCode, tg.wTranAgentCode_Display, tg.wCompCName, tg.wCageCName ,
                                     tg.wCurrCode , tg.wFxRate, tg.wFxRateToHKD, tg.wTransferName, tg.wTranType, tg.wIsInternalTran} into g
                                 select new {
                                   wCageCodeIn = g.Key.wCageCodeIn
                                   ,wTranAgentCodeIn = g.Key.wTranAgentCodeIn
                                   ,wTranAgentCode = g.Key.wTranAgentCode
                                   ,wTranAgentCode_Display = g.Key.wTranAgentCode_Display
                                   ,wCompCName = g.Key.wCompCName
                                   ,wCageCName = g.Key.wCageCName
                                   ,wCurrCode = g.Key.wCurrCode
                                   ,wFxRate = g.Key.wFxRate
                                   ,wFxRateToHKD = g.Key.wFxRateToHKD
                                   ,wTransferName = g.Key.wTransferName
                                   ,wTranType = g.Key.wTranType
                                   ,wIsInternalTran = g.Key.wIsInternalTran
                                   ,wAmount = g.Sum(s => s.wAmount)
                                   ,wAmountHKD = g.Sum(s => s.wAmountHKD)
                                   ,wPenalty = g.Sum(s => s.wPenalty)
                                   ,wPenaltyHKD = g.Sum(s => s.wPenaltyHKD)
                                   ,TranID = g.Max(s => s.TranID)
                                   ,DtlID = g.Max(s => s.DtlID)
                                   ,wTranSeq = g.Max(s => s.wTranSeq)
                                   ,wTranSubSeq = g.Max(s => s.wTranSubSeq)
                                 };
                    

                    foreach (var item in result.OrderBy(o => o.TranID).ThenBy(o => o.DtlID).ThenBy(o => o.wTranSeq).ThenBy(o => o.wTranSubSeq)) {
                        TransferResultGroup.Add(new SetTransferCentreResult() {
                            wCageCodeIn = item.wCageCodeIn
                            ,wTranAgentCodeIn = item.wTranAgentCodeIn
                            , wTranAgentCode = item.wTranAgentCode
                            , wTranAgentCode_Display = item.wTranAgentCode_Display
                            , wCompCName = item.wCompCName
                            , wCageCName = item.wCageCName
                            , wCurrCode = item.wCurrCode
                            , wFxRate = item.wFxRate
                            , wFxRateToHKD = item.wFxRateToHKD
                            , wTransferName = item.wTransferName
                            , wTranType = item.wTranType
                            , wIsInternalTran = item.wCageCodeIn == LoginInfo.wCageCodeIn && item.wIsInternalTran == 'N' ? 'N' : item.wIsInternalTran 
                            , wAmount = item.wAmount
                            , wAmountHKD = item.wAmountHKD
                            , wPenalty = item.wPenalty
                            , wPenaltyHKD = item.wPenaltyHKD
                        });
                    }
                } 
                
            }
        }


        private ObservableCollection<SetTransferCentreResult> _TransferResultGroup;
        public ObservableCollection<SetTransferCentreResult> TransferResultGroup {
            get { return _TransferResultGroup; }
            set { Set(() => TransferResultGroup, ref _TransferResultGroup, value); }
        }

        private Visibility _VisShowInternalTran = Visibility.Visible;

        public Visibility VisShowInternalTran { get { return _VisShowInternalTran; } set { Set(() => VisShowInternalTran, ref _VisShowInternalTran, value); } }

        public List<string> keylst = new List<string>();

        public List<int> Leftlst = new List<int>();

        public List<string> tmplst = new List<string>();

        public List<int> Toplst = new List<int>();

        /// <summary>
        /// Initializes a new instance of the PopupTransferCentreViewModel class.
        /// </summary>
        public PopupTransferCentreViewModel() {
            //Set ViewModel Setting
            FunctionCd = Share.Global.Constants.ViewModelCode.TRANSFERCENTRE;
            ModuleTitle = Lang.txtTransferCentre;
        }

        private GetPreviewPrintOutInfoResult GetPreviewPrintOutInfo(string pAgentCodeIn, int pCompNo, string pCageCodeIn) {
            GetPreviewPrintOutInfoRt _rt = new GetPreviewPrintOutInfoRt() {
                pAgentCodeIn = pAgentCodeIn,
                bMainCompNo = pCompNo,
                bMainCageCodeIn = pCageCodeIn
            };
            GetPreviewPrintOutInfoRp _rp = new GetPreviewPrintOutInfoRp();
            GetPreviewPrintOutInfoResult _rtn = new GetPreviewPrintOutInfoResult();
            try {
                _rp = __repository.GetPreviewPrintOutInfo(_rt);

                if (_rp.msg == "OK" && _rp.wLst.Count() > 0) {
                    _rtn = _rp.wLst.FirstOrDefault();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _rtn;
        }

        private void LoadPrintLayout() {
            try {
                TransferCentreModel pTCM = (TransferCentreModel)ParamIn;

                if (pTCM == null || pTCM == null || pTCM.TransferCentreResult == null || pTCM.pTM.TransferDtl.Count() == 0) {
                    return;
                }

                IEnumerable<SetTransferCentreResult> list = pTCM.TransferCentreResult;

                //For Task #14060  合併 存錢 & 贏錢 Printout (OP#1325)
                List<long> _chipRowIdLst = new List<long>();
                bool _isPrintedChip = false;
                if (list.Where(s => s.wTransferType == "CHIP" && s.wType != "I").Count() >= 2) {
                    //要做grouping 1, agentcodein, 2, wTranType, 3, currcode
                    var _groupList =
                        (from t in
                        list.Where(s => s.wTransferType == "CHIP" && s.wType != "I" && s.wIsInternalTran == 'N' && s.wPrtPage == 1)
                         group t by new { t.wTranAgentCodeIn, t.wTranType, t.wCurrCode }
                        into grp
                         select new {
                             grp.Key.wTranAgentCodeIn,
                             grp.Key.wTranType,
                             grp.Key.wCurrCode,
                             wCount = grp.Count()
                         });

                    //大于=2才合併
                    var _groupListPrint = _groupList.Where(s => s.wCount >= 2).ToList();
                    if (_groupListPrint != null && _groupListPrint.Count() > 0) {
                        _isPrintedChip = true;
                        LoadChipsPrint(list.Where(s => s.wTransferType == "CHIP" && s.wType != "I").ToList(), pTCM.pTM.wDepositor);
                    }
                }

                //For Task #19999 多M單 group Print Out (OP#1337)
                bool _isPrintedIOU = false;
                List<long> _IOURowIdLst = new List<long>();
                if (list.Where(s => new string[] { "IOU", "SPIOU" }.Contains(s.wTransferType) && s.wIsInternalTran == 'N' && s.wPrtPage == 1).Count() >= 2) {
                    foreach (var item in list.Where(s => new string[] { "IOU", "SPIOU" }.Contains(s.wTransferType) && s.wIsInternalTran == 'N' && s.wPrtPage == 1)) {
                        LoadSinglePrint(item, pTCM.pTM.wDepositor);
                    }
                    _isPrintedIOU = true;
                }

                foreach (var item in list.Where(x => x.wIsInternalTran == 'N' && x.wPrtPage == 1)) {
                    if (!_isPrintedChip && !_isPrintedIOU) {
                        LoadSinglePrint(item, pTCM.pTM.wDepositor);
                    }
                }

                foreach (PrintLayoutViewModel printoutitem in PrintLayoutLst) {
                    printoutitem.Preload();
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        /// <summary>
        /// For Task #14060  合併 存錢 & 贏錢 Printout (OP#1325)
        /// 在綜合理財中, 提/存 存卡時, 有可能有兩條record, 但係係同一筆交易, 列印時, internal唔印外, 要做grouping 1, agentcodein, 2, wTranType, 3, currcode, 做合併列印, Sum(wCashChip), Max(wRemark)
        /// </summary>
        /// <param name="rowIdList"></param>
        /// <returns></returns>
        private void LoadChipsPrint(List<SetTransferCentreResult> pItemList, string pDepositor) {
            PrintMessageBase printObj = null;
            PrintLayoutViewModel printLayout = null;
            ModelBase modelBase = null;
            long _rowID = 0;

            SetTransferCentreResult _item = pItemList.FirstOrDefault();

            GetPreviewPrintOutInfoResult _info = GetPreviewPrintOutInfo(_item.wTranAgentCodeIn, _item.wCompNo ?? 0, _item.wCageCodeIn);

            GetChipTran_Base_ByRowIDResult _printObjData = new GetChipTran_Base_ByRowIDResult() {
                RowID = _item.TranID ?? 0,
                wCompNo = _item.wCompNo ?? 0,
                wCageCodeIn = _item.wCageCodeIn,
                wDate = LoginInfo.wInputDate ?? DateTime.Now,
                wCurDateTime = _item.wCurDateTime ?? DateTime.Now,
                wShift = LoginInfo.wInputShift.First(),
                wOrgDate = _item.wCurDateTime ?? DateTime.Now,
                wCounter = _item.wCounter,
                wTranType = _item.wTranType,
                wAgentCodeIn = _item.wTranAgentCodeIn,
                wDepositor = pDepositor,
                wRefNo = _item.wRefNo,
                wChipCode = _item.wCurrCode,
                wCashChip = pItemList.Select(q => q.wAmount).Sum() ?? 0,
                wNNChip = 0,
                wCashChip_ToNew = 0,
                wNNChip_ToNew = 0,
                wStoreType = _item.wStoreType,
                wType = char.Parse(_item.wType),
                wSysRemark = _item.wSysRemark,
                wRemark = _item.wRemark,
                wStatus = 'O',
                wLastSettleDate = null,
                wTotSetAmt_Cash = 0,
                wPeriodCodeIn = "",
                wPrtPage = _item.wPrtPage ?? 0,
                wPrtRow = 0,
                wLinkRefNo = string.Empty,
                wGuid = "",
                wUpdBy = 0,
                wUpdDt = DateTime.Now,
                wGrpTotAmt_Cash = 0,
                wIsInternal = _item.wIsInternalTran ?? ' ',
                wIsInterest = ' ',
                wInterestYearMth = "",
                wAuthBy = 0,
                wIOURefNo = null,
                wGuidType = null,
                wCustomerRid = _item.wCustomerRID,
                wSettleInstantTranNo = string.Empty,
                wCurrCode = _item.wCurrCode,
                wFxRate = _item.wFxRate,
                wMonthlyRowID = 0,
                wToken = string.Empty,
                wIsTransfer = ' ',
                wLocGrpTotAmt_Cash = 0,
                wTotalCashChip = 0,
                wAgentCName = _info != null ? _info.wAgentCName : string.Empty,
                wAgentCode = _item.wTranAgentCodeIn,
                wAgentCode_Display = _item.wTranAgentCode_Display,
                wCurrCName = "",
                wCompCName = _info != null ? _info.wLineGrpCompCName : string.Empty
            };

            printObj = new PrintMessageBase() {
                RowID = _item.TranID ?? 0,
                wCompGroupID = LoginInfo.wCompGroupID,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wLineGrp = LoginInfo.wLineGrp,
                wTableName = "ChipTran",
                wSource = _printObjData,
                wPrinterName = LoginInfo.wPrinterIOU
            };
            _rowID = _item.TranID ?? 0;
            modelBase = new ModelBase() { bData = printObj, bRowID = _rowID };
            printLayout = new PrintLayoutViewModel(new BaseRepository()) { ParamIn = modelBase };
            printLayout.IsShowPreviewCheckBox = true;
            PrintLayoutLst.Add(printLayout);
        }

        private void LoadSinglePrint(SetTransferCentreResult pItem, string pDepositor) {
            //TransferType
            //CASH,
            //CHIP,           //  B    |  I
            //IOU,            //  IOU  |  CH
            //SPIOU,          //  F    |  Y

            //CAPITAL,        //M | H
            //CUSTCHIP        // TB
            var __isEnableCashPrintContractNo = SysInfo.GetLoginInfoSysParam("IS_ENABLE_PRINT_CASHCONTRACTNO");
            var __isIOURefNo_AutoGen = (SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_IOU_REFNO" +
                                       (LoginInfo.wExtLineGrp.Contains('|' + LoginInfo.wLineGrp + '|') ? '_' + LoginInfo.wLineGrp : "")) ?? "N") == "Y";
            var tableName = "";
            PrintMessageBase printObj = null;
            PrintLayoutViewModel printLayout = null;
            ModelBase modelBase = null;
            GetPreviewPrintOutInfoResult _info = GetPreviewPrintOutInfo(pItem.wTranAgentCodeIn, pItem.wCompNo ?? 0, pItem.wCageCodeIn);
            long _rowID = 0;

            switch (pItem.wTransferType) {
                case "CHIP":
                    GetChipTran_Base_ByRowIDResult _printObjData = new GetChipTran_Base_ByRowIDResult() {
                        RowID = pItem.TranID ?? 0,
                        wCompNo = pItem.wCompNo ?? 0,
                        wCageCodeIn = pItem.wCageCodeIn,
                        wDate = LoginInfo.wInputDate ?? DateTime.Now,
                        wCurDateTime = pItem.wCurDateTime ?? DateTime.Now,
                        wShift = LoginInfo.wInputShift.First(),
                        wOrgDate = pItem.wCurDateTime ?? DateTime.Now,
                        wCounter = pItem.wCounter,
                        wTranType = pItem.wTranType,
                        wAgentCodeIn = pItem.wTranAgentCodeIn,
                        wDepositor = pDepositor,
                        wRefNo = pItem.wRefNo,
                        wChipCode = pItem.wCurrCode,
                        wCashChip = pItem.wAmount ?? 0,
                        wNNChip = 0,
                        wCashChip_ToNew = 0,
                        wNNChip_ToNew = 0,
                        wStoreType = pItem.wStoreType,
                        wType = char.Parse(pItem.wType),
                        wSysRemark = pItem.wSysRemark,
                        wRemark = pItem.wRemark,
                        wStatus = 'O',
                        wLastSettleDate = null,
                        wTotSetAmt_Cash = 0,
                        wPeriodCodeIn = "",
                        wPrtPage = pItem.wPrtPage ?? 0,
                        wPrtRow = 0,
                        wLinkRefNo = string.Empty,
                        wGuid = "",
                        wUpdBy = 0,
                        wUpdDt = DateTime.Now,
                        wGrpTotAmt_Cash = 0,
                        wIsInternal = pItem.wIsInternalTran ?? ' ',
                        wIsInterest = ' ',
                        wInterestYearMth = "",
                        wAuthBy = 0,
                        wIOURefNo = null,
                        wGuidType = null,
                        wCustomerRid = pItem.wCustomerRID,
                        wSettleInstantTranNo = string.Empty,
                        wCurrCode = pItem.wCurrCode,
                        wFxRate = pItem.wFxRate,
                        wMonthlyRowID = 0,
                        wToken = string.Empty,
                        wIsTransfer = ' ',
                        wLocGrpTotAmt_Cash = 0,
                        wTotalCashChip = 0,
                        wAgentCName = _info != null ? _info.wAgentCName : string.Empty,
                        wAgentCode = pItem.wTranAgentCodeIn,
                        wAgentCode_Display = pItem.wTranAgentCode_Display,
                        wCurrCName = "",
                        wCompCName = _info != null ? _info.wLineGrpCompCName : string.Empty
                    };

                    if (pItem.wType == "I") {
                        printObj = new PrintMessageBase() {
                            RowID = -1,
                            wCompGroupID = LoginInfo.wCompGroupID,
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wLineGrp = LoginInfo.wLineGrp,
                            wTableName = "ChipTran",
                            wSource = _printObjData,
                            wPrinterName = LoginInfo.wPrinterIOU
                        };
                    } else {//存卡
                        if (_printObjData.wStoreType == "STORE_C" || _printObjData.wStoreType == "WIN") {
                            _printObjData.wCashChip = pItem.wAmount ?? 0;//存卡如果同時存在STORE_C 和 WIN的時候打印時金額要為總額
                            _printObjData.wGrpTotAmt_Cash = pItem.wAmount ?? 0;
                            _printObjData.wLocGrpTotAmt_Cash = pItem.wAmount ?? 0;

                            _printObjData.wTxtGrpTotAmt_Cash = String.Format("{0}:{1:#,##0.####}{2}", Lang.txtChipTranCompanyTotalAmount, pItem.wAmount ?? 0 / 10000, Lang.tenk);
                        }
                        printObj = new PrintMessageBase() {
                            RowID = -1,
                            wCompGroupID = LoginInfo.wCompGroupID,
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wLineGrp = LoginInfo.wLineGrp,
                            wTableName = "ChipTranReceipt",
                            wSource = _printObjData,
                            wPrinterName = LoginInfo.wPrinterIOU
                        };
                    }
                    _rowID = pItem.TranID ?? 0;
                    break;

                case "CAPITAL":
                    GetCapitalTran_Base_ByRowIDResult _printCapitalData = new GetCapitalTran_Base_ByRowIDResult() {
                        RowID = pItem.TranID ?? 0,
                        wCompNo = pItem.wCompNo ?? 0,
                        wCageCodeIn = pItem.wCageCodeIn,
                        wDate = LoginInfo.wInputDate ?? DateTime.Now,
                        wCurDateTime = pItem.wCurDateTime ?? DateTime.Now,
                        wShift = LoginInfo.wInputShift.First(),
                        wOrgDate = pItem.wCurDateTime ?? DateTime.Now,
                        wTranType = pItem.wTranType,
                        wAgentCodeIn = pItem.wTranAgentCodeIn,
                        wDepositor = pDepositor,
                        wRefNo = pItem.wRefNo,
                        wChipCode = pItem.wCurrCode,
                        wAmount = pItem.wAmount ?? 0,
                        wAmount_ToNew = 0,
                        wDayIssueInterest = 0,
                        wType = char.Parse(pItem.wType),
                        wSysRemark = pItem.wSysRemark,
                        wRemark = pItem.wRemark,
                        wStatus = 'O',
                        wLastSettleDate = null,
                        wTotSetAmt = 0,
                        wPeriodCodeIn = "",
                        wPrtPage = pItem.wPrtPage ?? 0,
                        wPrtRow = 0,
                        wLinkRefNo = string.Empty,
                        wGuid = "",
                        wUpdBy = 0,
                        wUpdDt = DateTime.Now,
                        wIsInternal = pItem.wIsInternalTran ?? ' ',
                        wIsInterest = ' ',
                        wInterestYearMth = "",
                        wAuthBy = 0,
                        wCustomerRid = pItem.wCustomerRID,
                        wRate = pItem.wFxRate,
                        wIsIncludeCredit = ' ',
                        wVoidRid = 0,
                        wIOURid = 0,
                        wIOUType = string.Empty,
                        wIOURefNo = string.Empty,
                        wFreezeType = string.Empty,
                        wOperateRefNo = string.Empty,
                        wForeignRefNo = string.Empty,
                        wForeignTourNo = string.Empty,
                        wCurrCode = pItem.wCurrCode,
                        wFxRate = pItem.wFxRate,
                        wAmountHKD = pItem.wAmountHKD,
                        wAmount_ToNewHKD = 0,
                        wTotSetAmtHKD = 0,
                        wGrpTotAmtHKD = 0,
                        wToken = string.Empty,
                        wMType = string.Empty,
                        wBPlayRefNo = string.Empty,
                        wFBPlayRefNo = string.Empty,
                        wTelbSessionID = string.Empty,
                        wLineGrp = string.Empty,
                        wTelebetRid = 0,
                        wTelebetSessionID = 0,
                        wAgentCName = _info != null ? _info.wAgentCName : string.Empty,
                        wAgentCode = pItem.wTranAgentCode,
                        wAgentCode_Display = pItem.wTranAgentCode_Display,
                        wCurrCName = string.Empty,
                        wIDNo = string.Empty
                    };

                    if (_printCapitalData.wType == 'M' || _printCapitalData.wType == 'H') {
                        if (_printCapitalData.wCompNo == 60) {
                            tableName = "CapitalTran_Wynn";
                        } else {
                            tableName = "CapitalTran";
                        }
                    } else {
                        tableName = "CapitalTranReceipt";
                    }
                    printObj = new PrintMessageBase() {
                        RowID = -1,
                        wCompGroupID = LoginInfo.wCompGroupID,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wTableName = tableName,
                        wSource = _printCapitalData,
                        wPrinterName = LoginInfo.wPrinterIOU
                    };
                    _rowID = pItem.TranID ?? 0;
                    break;

                case "IOU":
                    GetIOUTran_Base_PrintDataResult printObject = new GetIOUTran_Base_PrintDataResult() {
                        RowID = pItem.TranID,
                        wCompLocation = _info != null ? _info.wLineGrpCompCName : string.Empty,
                        wCompLocationGrp = pItem.wLocationGrp,
                        wBorrower = pDepositor,
                        wCustIDNo = string.Empty,
                        wCurDateTime = pItem.wCurDateTime,
                        wAmount = pItem.wAmount,
                        wAmountHKD = pItem.wAmountHKD,
                        wRemark = pItem.wRemark,
                        wIOUType = pItem.wTransferType,
                        wTranType = pItem.wTranType,
                        wIOUContractNo = string.Empty,
                        wCashIOUContractNo = string.Empty,
                        wTitle = string.Empty,
                        wRefNo = string.Empty,
                        wAgentCode = pItem.wTranAgentCode,
                        wAgentCode_Display = pItem.wTranAgentCode_Display,
                        wAgentCName = _info != null ? _info.wAgentCName : string.Empty,
                        wAgentStaff = string.Empty,
                        wSunCityline = string.Empty,
                        wPenaltyRtnAmount = 0,
                        wPenaltyRtnAmountHKD = 0,
                        wReturnType = string.Empty,
                        wIsEnablePrintContractNo = string.Empty,
                        wOutStanding = 0,
                        wOutStandingHKD = 0,
                        wOriginalAmount = 0,
                        wOriginalAmountHKD = 0,
                        wCompCName_IOU = _info != null ? _info.wLineGrpCompCName : string.Empty,
                        wCurrCode = pItem.wCurrCode,
                        wCurrCodeCName = pItem.wCurrCode,
                        wRateType = ' ',
                        wFxRate = pItem.wFxRate
                    };

                    //tableName = (printObject.wCompLocationGrp == "aust01" || printObject.wCompLocationGrp == "aust02") ? "Marker_Aust" : "Marker";

                    switch (printObject.wCompLocationGrp) {
                        case "aust01":
                        case "aust02":
                            tableName = "Marker_Aust";
                            break;
                        case "kor01":
                            tableName = "Marker_korea";
                            break;
                        default:
                            tableName = "Marker";
                            break;
                    }

                    //澳洲還單
                    tableName = ((printObject.wCompLocationGrp == "aust01" || printObject.wCompLocationGrp == "aust02") && printObject.wTranType.Substring(printObject.wTranType.Length - 1).Equals("R")) ? "Return_Aust" : tableName;

                    //只回息
                    tableName = (printObject.wPenaltyRtnAmountHKD ?? 0) > 0 && printObject.wOriginalAmount == 0 ? "Marker_Return" : tableName;

                    //tableName = printObject.wAmount == 0 ? "Marker_Return" : tableName;
                    printObj = new PrintMessageBase() {
                        RowID = -1,
                        wCompGroupID = LoginInfo.wCompGroupID,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wTableName = tableName,
                        wSource = printObject,
                        wPrinterName = LoginInfo.wPrinterIOU
                    };

                    //同時回息回M
                    if ((printObject.wPenaltyRtnAmountHKD ?? 0) > 0 && printObject.wOriginalAmount > 0) {
                        printObj = new PrintMessageBase() {
                            RowID = -1,
                            wCompGroupID = LoginInfo.wCompGroupID,
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wLineGrp = LoginInfo.wLineGrp,
                            wTableName = "Marker_Return",
                            wSource = printObject,
                            wPrinterName = LoginInfo.wPrinterIOU
                        };
                    }
                    _rowID = pItem.TranID ?? 0;
                    break;

                case "SPIOU":
                    GetSpecialIOUTran_Base_PrintDataResult _printSPIOUData = new GetSpecialIOUTran_Base_PrintDataResult() {
                        RowID = pItem.TranID,
                        wCompLocation = _info != null ? _info.wLineGrpCompCName : string.Empty,
                        wCompLocationGrp = pItem.wLocationGrp,
                        wBorrower = pDepositor,
                        wCustIDNo = string.Empty,
                        wCurDateTime = pItem.wCurDateTime,
                        wAmount = pItem.wAmount,
                        wRemark = pItem.wRemark,
                        wIOUType = pItem.wTransferType,
                        wTranType = pItem.wTranType,
                        wTitle = string.Empty,
                        wRefNo = string.Empty,
                        wAgentCode = pItem.wTranAgentCode,
                        wAgentCode_Display = pItem.wTranAgentCode_Display,
                        wAgentCName = _info != null ? _info.wAgentCName : string.Empty,
                        wAgentStaff = string.Empty,
                        wSunCityline = string.Empty,
                        wPenaltyRtnAmount = 0,
                        wReturnType = string.Empty,
                        wIsEnablePrintContractNo = string.Empty,
                        wOutStanding = 0,
                        wOriginalAmount = 0
                    };

                    if (_printSPIOUData.wTranType.Contains("R") || (_printSPIOUData.wPenaltyRtnAmount ?? 0) > 0) {
                        _printSPIOUData.wIOUType = "SPIOU";
                        tableName = "Marker_Return";
                    } else {
                        tableName = "SpecialMarker";
                    }

                    if ((_printSPIOUData.wCompLocationGrp == "aust01" || _printSPIOUData.wCompLocationGrp == "aust02") && _printSPIOUData.wCompLocationGrp.Equals("R"))
                        tableName = "Return_Aust";

                    printObj = new PrintMessageBase() {
                        RowID = -1,
                        wCompGroupID = LoginInfo.wCompGroupID,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wTableName = tableName,
                        wSource = _printSPIOUData,
                        wPrinterName = LoginInfo.wPrinterIOU
                    };
                    _rowID = pItem.TranID ?? 0;
                    break;

                default:
                    break;
            }

            if (pItem.wTransferType == "CHIP" || pItem.wTransferType == "CAPITAL" || pItem.wTransferType == "IOU" || pItem.wTransferType == "SPIOU") {
                modelBase = new ModelBase() { bData = printObj, bRowID = _rowID };
                printLayout = new PrintLayoutViewModel(new BaseRepository()) { ParamIn = modelBase };
                printLayout.IsShowPreviewCheckBox = true;
                PrintLayoutLst.Add(printLayout);
            }
        }

        public override bool Before_SaveCommand() {
            //OP#24155, [UI] 新增客戶關閉下線暫存提示 及 提取贏錢提示
            if (TransferResult != null && TransferResult.Count > 0) {
                string[] _tranTypeLst = { "CR", "FCR", "FFCR", "FYCR", "SCR", "CCR", "YCR", "OCR", "GCR" };
                if (TransferResult.Where(s => _tranTypeLst.Contains(s.wTranType) && s.wStoreType == "WIN").Any()) {
                    string _agentCodeIn = TransferResult.Where(s => _tranTypeLst.Contains(s.wTranType) && s.wStoreType == "WIN").Select(w => w.wTranAgentCodeIn).FirstOrDefault();
                    if (!string.IsNullOrEmpty(_agentCodeIn)) {
                        bool _isAgentAllowWithdrawWin = CheckAgentIsAllowWithdrawWin(_agentCodeIn);
                        if (_isAgentAllowWithdrawWin == false) {
                            return false;
                        }
                    }
                }
            }

            Set_FunctionEvent("CRM_SKIP_IVR", ((TransferCentreModel)ParamIn).pTM.wCRMSkipIVR, typeof(string));
            Set_FunctionEvent("Request_Skip_IVR", ((TransferCentreModel)ParamIn).pTM.wRequestSkipIVR, typeof(string));

            Set_FunctionEvent("wFuncCd", ((TransferCentreModel)ParamIn).pTM.wFuncCd, typeof(string));

            //Group From to and AgentCodeIn to Check wAmountHKD
            var query = from q in TransferResult
                        where q.wTransferTranType == "FROM"
                        group q by new { q.wTranAgentCodeIn, q.wTransferType } into r
                        select new {
                            wKey = r.Key,
                            wTransferType = r.Key.wTransferType,
                            wAmountHKD = r.Sum(x => x.wAmountHKD)
                        };

            //提款記錄
            foreach (var item in query) {
                Set_FunctionEvent("wTransferType", item.wTransferType, typeof(string));
                Set_FunctionEvent("wAmountHKD", item.wAmountHKD, typeof(decimal));
                Set_FunctionEvent("wAmountHKD_IVR", item.wAmountHKD, typeof(decimal));
            }

            //必需要有一行記錄作檢查
            //存款記錄
            if (query.Count() == 0) {
                Set_FunctionEvent("wAmountHKD", 1, typeof(decimal));
                Set_FunctionEvent("wAmountHKD_IVR", 0, typeof(decimal));
            }

            if (TransferResult.Any()) {
                __PageAgentCodeIn = TransferResult.FirstOrDefault().wTranAgentCodeIn;
                __storeOut_Limit_Check = ((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wTransferTranType == "CHECK" && q.wTransferType == "STOREOUT_LIMIT").Any();
            }

            return base.Before_SaveCommand();
        }

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTransferCentreViewModel>(TypeKey);
        }

        public override void Preload() {
            if (IsPopup) {
                if (((TransferCentreModel)ParamIn).pTM.wFuncCd == "TELEBETEXCHANGE" || ((TransferCentreModel)ParamIn).pTM.wFuncCd == "SCMV3ACTIONEXTGRPCONFIRM") {
                    //Special handle Telebet Exchange not Try run in TransferCentre
                    IsFlowTransferCentre = "Y";
                }
                TransferResult = new ObservableCollection<SetTransferCentreResult>(((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wIsInternalTran == 'N').ToList());
                VisShowInternalTran = ((TransferCentreModel)ParamIn).TransferCentreResult.Where(q => q.wIsInternalTran == 'Y' && q.wTransferTranType != "CHECK").Any() ? Visibility.Visible : Visibility.Collapsed;
                if (PageActionType == ActionType.PRINT) {
                    LoadPrintLayout();
                }
                Set_CommandEnable(CommandLst.SaveCommand, true, true);
            }
            base.Preload();
        }

        public override void Run_SaveCommand() {
            try {
                IsBusy1 = true;

                TransferCentreModel pTCM = (TransferCentreModel)ParamIn;

                if (PrintLayoutLst != null && PrintLayoutLst.Count() > 0) {
                    pTCM.pDismissedPrintOutTranIDLst = new ObservableCollection<long>();
                    foreach (var item in PrintLayoutLst.Where(q => !q.IsPrintoutSelected)) {
                        pTCM.pDismissedPrintOutTranIDLst.Add(item.ParamIn.bRowID);
                    }
                }

                switch (((TransferCentreModel)ParamIn).pTM.wFuncCd) {
                    case "ROLLINGEDITREFNO":
                    case "COUNTERROLLING":
                    case "CAPITALTRANG_SETTLE":
                    case "TELEBETEXCHANGE":
                    case "TELEBETFUNDOUT":
                    case "CASHTRANSFERDTL":
                    case "TELEBETAGENTWALLETCASHOUT":
                    case "POPROLLINGCHIPI":
                    case "POPROLLINGICR":
                    case "POPROLLINGEXCHANGE":
                    case "TELEBETWALLETCASHOUT":
                    case "SCMV3ACTIONEXTGRPCONFIRM":
                        pTCM.pTM.wAuthBy = UpdateAuthRid;
                        ParamOut = pTCM;
                        Run_CloseCommand(true);
                        break;

                    default:
                        Run_CloseCommand(Set_Transfer(ref pTCM, false));
                        break;
                }

                base.Run_SaveCommand();
            } finally {
                IsBusy1 = false;
            }
        }

        /// <summary>
        /// OP#24155, [UI] 新增客戶關閉下線暫存提示 及 提取贏錢提示
        /// </summary>
        /// <param name="pAgentCodeIn"></param>
        private bool CheckAgentIsAllowWithdrawWin(string pAgentCodeIn) {
            bool _isAllowWithdrawWin = true;
            try {
                GetAgentProfileOthers_ByAgentCodeInRt _rt = new GetAgentProfileOthers_ByAgentCodeInRt() { pAgentCodeIn = pAgentCodeIn };
                GetAgentProfileOthers_ByAgentCodeInRp _u = __repository.GetAgentProfileOthers_ByAgentCodeIn(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAgentProfileOthers_ByAgentCodeInResult _agentProfileOthersResult = _u.wLst.FirstOrDefault();
                        if (_agentProfileOthersResult.AllowWithdrawWin == "N") {
                            if (MessageBox.Show(Lang.global_msgInfoAskUpLvlNotAllowWithdrawWin, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                            } else {
                                _isAllowWithdrawWin = false;
                            }
                        }
                    }
                } else {
                    _isAllowWithdrawWin = false;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                _isAllowWithdrawWin = false;
                ShowMessage(DialogType.Error, ex.Message);
            }
            return _isAllowWithdrawWin;
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<SetTransferCentreResult>(pListView);
        //}
    }
}