using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Share.Models;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Store.View;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;

using System.Windows;
using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Store.ViewModel {
    public class ChipTranBDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private StoreRepository _repository = new StoreRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CHIPTRAN_B_DTL;
            ModuleTitle = Lang.txtTransferCentre;

            TitleName = Lang.txtTransferCentre;
            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Preload();
        }

        #region Command

        public override void Run_ResetCommand() {
            //System.Windows.Media.Visual ab = Searchaa("aa");
            
            if (AgentChipsByCage_Full_Data != null) {
                foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data) {
                    item.wWithdrawAmt = 0;
                }
            }

            Reset_Chip_I_data();

            TransferAgent_Data = new ObservableCollection<TransferAgentModel>();

            Reset_ChipIIOU();

            UcAmountVM.wAmount = 0;
            wRemark = "";

            base.Run_ResetCommand();
        }

        public override bool Before_SaveCommand() {
            /*
             Check List
             * 1. Agent Code In
             * 2. Amount > 0
             * 3. 提款額 > 0 及 = Amount
             * 4. 轉帳 或 還款 額 = Amount
             * 5. 存上不能大過IOU 額
             * 6. 存單提款額 = Amount
             * 7. 提單額 = 還款額 
             * 8. 沒有存款種類
             */

            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + Lang.wAgent);
                return false;
            }
            //Check Amount
            if (UcAmountVM.wAmount == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInputAmountError);
                return false;
            }

            //Check 存卡提款額
            if (VisAgentChipsByCage == Visibility.Visible) {
                if (wTotalWithDraw > 0 && wTotalWithDraw != UcAmountVM.wAmount) {
                    ShowMessage(DialogType.Caution, Lang.global_msgInputAmountError);
                    return false;
                }
            }

            switch (ChipActionType) {
                //Check Transfer amount equal to amount
                case "TRANSFER":
                    if (TransferAgent_Data.Sum(q => q.wAmount) != UcAmountVM.wAmount) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInputAmountError);
                        return false;
                    }
                    break;
                //Check Repatment amount equal to amount
                case "REPAYMENT":
                    decimal? tmpcheck = Repayment_Full_Data.Sum(q => q.wInputIOURtnAmt + q.wInputPenaltyRtnAmt);
                    if (Repayment_Full_Data.Sum(q => q.wInputIOURtnAmt + q.wInputPenaltyRtnAmt) != UcAmountVM.wAmount) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInputAmountError);
                        return false;
                    }
                    break;
            }

            //Check Store Cant more then iou Outstanding
            if (VisIOURefNo == Visibility.Visible) {
                if (wIOURefNo != null) {
                    if (UcAmountVM.wAmount > wIOURefNo.wOutstanding) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInputAmountError);
                        return false;
                    }
                }

            }

            //Check 存單提款額
            if (VisAgentChipI == Visibility.Visible) {
                if (wTotalWithDraw_ChipI != UcAmountVM.wAmount) {
                    ShowMessage(DialogType.Caution, Lang.global_msgInputAmountError);
                    return false;
                }
            }

            //Check Chip I Repayment Match Amount
            if (VisAgentChipI == Visibility.Visible && ChipActionType == "REPAYMENT") {
                foreach (GetChipTranResult item in ChipTran_I_Data.Where(q => q.wWithdrawAmt > 0)) {
                    //沒有對應借單記錄
                    if (Repayment_Full_Data.Where(q => q.wRefNo == item.wIOURefNo).Count() == 0) {
                        ShowMessage(DialogType.Caution, Lang.global_msgNoIOURecord);
                        return false;
                    }
                    //對應借單金額不符合
                    foreach (GetIOUOutstandingByAgentResult Repayment_item in Repayment_Full_Data.Where(q => q.wRefNo == item.wIOURefNo)) {
                        if (item.wWithdrawAmt != Repayment_item.wOutstanding) {
                            ShowMessage(DialogType.Caution, Lang.global_msgIOUAmountNoMatch);
                            return false;
                        }
                    }
                }
            }

            //Check No Store Type
            if (string.IsNullOrEmpty(ChipStoreType)) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + ChipType_Label);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            TransferModel pTM = new TransferModel();
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            int _tmpDtlCount = 1;

            #region Gen From Record

            /* ( 提款 | 還款 | 轉帳 )
             *    只會有3個CASE
             * 1. 提卡 有CompNO
             * 2. 提單
             * 3. 提卡 冇CompNo / CASH
             *
             * -------------------------
             * 
             * 存款 只可能為CASH
             * 
             */

            switch (ChipActionType) {
                case "REPAYMENT":
                case "TRANSFER":
                case "WITHDRAWAL":

                    //Base on User assign to input compno
                    // 提卡 User Assign
                    if (ChipTranType == "B" && wTotalWithDraw > 0) {
                        foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {

                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = 1,
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.FROM,
                                wTransferType = TransferType.CHIP,
                                RowID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wType = ChipTranType,
                                wCompNo = item.wCompNo,
                                wAmount = item.wWithdrawAmt ?? 0,
                                wCurrCode = UcAmountVM.wCurrCode,
                                wFxRate = UcAmountVM.wFxRate,
                                wRefNo = "",
                                wRemark = wRemark,
                                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType }
                            });

                            _tmpDtlCount++;
                        }
                    } else if (ChipTranType == "I" && wTotalWithDraw_ChipI > 0) {
                        // 提單
                        foreach (GetChipTranResult item in ChipTran_I_Data.Where(q => q.wWithdrawAmt > 0)) {

                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = 1,
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.FROM,
                                wTransferType = TransferType.CHIP,
                                RowID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wType = ChipTranType,
                                wCompNo = item.wCompNo,
                                wAmount = item.wWithdrawAmt ?? 0,
                                wCurrCode = UcAmountVM.wCurrCode,
                                wFxRate = UcAmountVM.wFxRate,
                                wRefNo = item.wRefNo,
                                wRemark = wRemark,
                                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType, wIOURefNo = item.wIOURefNo, wTtlAmt = item.wCashChip }
                            });

                            _tmpDtlCount++;
                        }
                    } else {
                        //Comp No 0 Cal in SP
                        // 提卡 (沒有COMPNO) 或 現金
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = 1,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.FROM,
                            wTransferType = VisAgentChipsByCage == Visibility.Collapsed ? TransferType.CASH : TransferType.CHIP,
                            RowID = 0,
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wType = ChipTranType,
                            wCompNo = 0,
                            wAmount = UcAmountVM.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = UcAmountVM.wFxRate,
                            wRefNo = "",
                            wRemark = wRemark,
                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType }
                        });

                        _tmpDtlCount++;
                    }

                    break;
                case "DEPOSIT":
                    #region DEPOSIT

                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CASH,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = ChipTranType,
                        wCompNo = UcCompanyVM.wCompNo,
                        wAmount = UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = wRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType }
                    });

                    _tmpDtlCount++;

                    #endregion
                    break;
            }

            #endregion

            #region Gen To Record

            switch (ChipActionType) {
                //提 - 只可能提現金
                case "WITHDRAWAL":
                    #region WITHDRAWAL

                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CASH,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = ChipTranType,
                        wCompNo = UcCompanyVM.wCompNo,
                        wAmount = UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = wRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType }
                    });
                    #endregion
                    break;
                //存 - 存卡 | 存單
                case "DEPOSIT":
                    #region DEPOSIT

                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = ChipTranType,
                        wCompNo = UcCompanyVM.wCompNo,
                        wAmount = UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = wRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType, wIOURefNo = (ChipTranType == "I" ? (wIOURefNo == null ? "" : wIOURefNo.wRefNo) : "") }
                    });
                    #endregion
                    break;
                //轉 - 存卡
                case "TRANSFER":
                    #region TRANSFER

                    foreach (TransferAgentModel item in TransferAgent_Data.Where(q => q.wAmount > 0)) {

                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = 1,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.TO,
                            wTransferType = TransferType.CHIP,
                            RowID = 0,
                            wAgentCodeIn = item.wAgentCodeIn,
                            wType = ChipTranType,
                            wCompNo = LoginInfo.wCompNo,
                            wAmount = item.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = UcAmountVM.wFxRate,
                            wRefNo = "",
                            wRemark = "",
                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType }
                        });
                        _tmpDtlCount++;
                    }
                    #endregion
                    break;
                //還 - IOU | SPIOU | IOUPENALTY
                case "REPAYMENT":
                    #region REPAYMENT

                    foreach (GetIOUOutstandingByAgentResult item in Repayment_Full_Data.Where(q => q.wInputIOURtnAmt > 0 || q.wInputPenaltyRtnAmt > 0)) {

                        // IOU | SPIOU
                        if (item.wInputIOURtnAmt > 0) {
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = 1,
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.TO,
                                wTransferType = (item.wMType == "F" || item.wMType == "I") ? TransferType.SPIOU : TransferType.IOU,
                                RowID = 0,
                                wAgentCodeIn = "",
                                wType = item.wMType,
                                wCompNo = 0,
                                wAmount = item.wInputIOURtnAmt ?? 0,
                                wCurrCode = UcAmountVM.wCurrCode,
                                wFxRate = UcAmountVM.wFxRate,
                                wRefNo = item.wRefNo,
                                wRemark = "",
                                IOUDtl = new IOUTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType }
                            });
                            _tmpDtlCount++;
                        }

                        // IOUPENALTY
                        if (item.wInputPenaltyRtnAmt > 0) {
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = 1,
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.TO,
                                wTransferType = TransferType.IOUPENALTY,
                                RowID = 0,
                                wAgentCodeIn = "",
                                wType = "",
                                wCompNo = 0,
                                wAmount = item.wInputPenaltyRtnAmt ?? 0,
                                wCurrCode = UcAmountVM.wCurrCode,
                                wFxRate = UcAmountVM.wFxRate,
                                wRefNo = item.wRefNo,
                                wRemark = "",
                                IOUDtl = new IOUTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType }
                            });
                            _tmpDtlCount++;
                        }

                    }

                    #endregion
                    break;
            }

            #endregion

            Set_Transfer(pTM, true);
            base.Run_SaveCommand();
        }

        private ICommand _Reset_ChipIIOU_Command;
        public ICommand Reset_ChipIIOU_Command {
            get {
                if (_Reset_ChipIIOU_Command == null) {
                    _Reset_ChipIIOU_Command = new RelayCommand(() => Reset_ChipIIOU());
                }
                return _Reset_ChipIIOU_Command;
            }
        }

        #endregion

        #region Binding
        //存卡,存單,現金
        private string _ChipTranType = "B";
        public string ChipTranType {
            get { return _ChipTranType; }
            set {
                Set(() => ChipTranType, ref _ChipTranType, value);
                RaisePropertyChanged("ChipActionTypeLst");
                RaisePropertyChanged("ChipStoreTypeLst");
                RaisePropertyChanged("VisAgentChipsByCage");
                RaisePropertyChanged("Enable_Repayment");

                //Set Default Value
                switch (ChipTranType) {
                    case "B":
                        ChipStoreType = "STORE_C";
                        ChipActionType = "WITHDRAWAL";
                        break;
                    case "I":
                        ChipStoreType = "STORE_M";
                        ChipActionType = "WITHDRAWAL";
                        break;
                    case "CASH":
                        ChipStoreType = "";
                        ChipActionType = "REPAYMENT";
                        break;
                }

                Reset_Chip_I_data();
            }
        }

        //提,存,轉,還
        private string _ChipActionType = "WITHDRAWAL";
        public string ChipActionType {
            get { return _ChipActionType; }
            set {
                Set(() => ChipActionType, ref _ChipActionType, value);

                VisTransfer = VisRepayment = Visibility.Collapsed;
                ChipType_Label = Lang.txtBChipWithDrawalType;
                switch (ChipActionType) {
                    case "DEPOSIT":
                        ChipType_Label = Lang.txtBChipStoreType;
                        break;
                    case "TRANSFER":
                        VisTransfer = Visibility.Visible;
                        break;
                    case "REPAYMENT":
                        VisRepayment = Visibility.Visible;
                        break;
                }

                RaisePropertyChanged("VisAgentChipsByCage");
                RaisePropertyChanged("VisIOURefNo");
                RaisePropertyChanged("VisAgentChipI");

                Reset_Chip_I_data();
            }
        }
        public List<Option> ChipActionTypeLst {
            get { return ChipTranType == "B" ? Share.Global.OptionLst.ChipActionTypeLst.Options_B : ChipTranType == "I" ? Share.Global.OptionLst.ChipActionTypeLst.Options_I : Share.Global.OptionLst.ChipActionTypeLst.Options_Cash; }
        }


        //存卡-----存C,贏錢
        //存單-----存M,存C
        //回M----- R= 存M還M, M= M還M, C= 現碼還M, W= 贏錢回舊M, S= 佣金回M)
        private string _ChipStoreType = "STORE_C";
        public string ChipStoreType {
            get { return _ChipStoreType; }
            set {
                Set(() => ChipStoreType, ref _ChipStoreType, value);
            }
        }
        public List<Option> ChipStoreTypeLst {
            get { return ChipTranType == "B" ? Share.Global.OptionLst.ChipStoreTypeLst.Options_B : ChipTranType == "I" ? Share.Global.OptionLst.ChipStoreTypeLst.Options_I : Share.Global.OptionLst.ChipStoreTypeLst.Options_Cash; }
        }
        //-------------------------------------------

        private string _ChipType_Label = Lang.txtBChipWithDrawalType;
        public string ChipType_Label {
            get { return _ChipType_Label; }
            set { Set(() => ChipType_Label, ref _ChipType_Label, value); }
        }

        private GetChipIIOURefNo_ByAgentResult _wIOURefNo;

        public GetChipIIOURefNo_ByAgentResult wIOURefNo {
            get { return _wIOURefNo; }
            set { Set(() => wIOURefNo, ref _wIOURefNo, value); }
        }

        private string _wRemark = "";

        public string wRemark { get { return _wRemark; } set { Set(() => wRemark, ref _wRemark, value); } }

        #region UserControl

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel() { IsShowDate = true };
                    _UcDateVM.wDate = System.DateTime.UtcNow.AddHours(8);
                }
                return _UcDateVM;
            }
        }


        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel() { IsShowAllCompany = false, IsShowLocation = false, IsShowCurrCode = false };
                }
                return _UcCompanyVM;
            }
        }


        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel();
                    _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }
        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                        Load_ChipIIOURefNo(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
                        Load_AgentChipsByCage(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
                        Load_IOUOutstandingByAgent(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
                        Load_ChipTran_I_Data(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);

                        if (TransferAgent_Data.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Any()) {
                            TransferAgent_Data.Remove(TransferAgent_Data.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault());
                        }

                    } else {

                        if (AgentChipsByCage_Full_Data != null) {
                            AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                        }

                        if (Repayment_Full_Data != null) {
                            Repayment_Full_Data.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                        }

                        ChipIIOU_Data = null;

                        AgentChipsByCage_Full_Data = null;
                        AgentChipsByCage_Data = null;

                        Repayment_Full_Data = null;
                        Repayment_Data = null;

                        ChipTran_I_Data = null;
                    }
                    break;
            }
        }


        private UcAmountViewModel _UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (_UcAmountVM == null) {
                    _UcAmountVM = new UcAmountViewModel();
                    _UcAmountVM.PropertyChanged += _UcAmountVM_PropertyChanged;
                }
                return _UcAmountVM;
            }
        }
        private void _UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                        Load_ChipIIOURefNo(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
                        Load_AgentChipsByCage(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
                        Load_IOUOutstandingByAgent(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
                        Load_ChipTran_I_Data(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode);
                    }
                    break;
            }
        }

        #endregion

        private ObservableCollection<GetAgentChipsByCageResult> _AgentChipsByCage_Full_Data;
        public ObservableCollection<GetAgentChipsByCageResult> AgentChipsByCage_Full_Data { get { return _AgentChipsByCage_Full_Data; } set { Set(() => AgentChipsByCage_Full_Data, ref _AgentChipsByCage_Full_Data, value); RaisePropertyChanged("wTotalWithDraw"); } }

        private ObservableCollection<GetAgentChipsByCageResult> _AgentChipsByCage_Data;
        public ObservableCollection<GetAgentChipsByCageResult> AgentChipsByCage_Data {
            get { return _AgentChipsByCage_Data; }
            set {
                Set(() => AgentChipsByCage_Data, ref _AgentChipsByCage_Data, value);
                RaisePropertyChanged("wStoreNegativeAmt");
                RaisePropertyChanged("wHoldAmt");
                RaisePropertyChanged("wTotalStore");
                RaisePropertyChanged("wAvailableAmt");
            }
        }

        private ObservableCollection<GetChipIIOURefNo_ByAgentResult> _ChipIIOU_Data;
        public ObservableCollection<GetChipIIOURefNo_ByAgentResult> ChipIIOU_Data { get { return _ChipIIOU_Data; } set { Set(() => ChipIIOU_Data, ref _ChipIIOU_Data, value); } }

        #region Chips ByCage

        public decimal wAvailableAmt {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return wTotalStore - wHoldAmt + wStoreNegativeAmt;
                }
            }
        }

        public decimal wStoreNegativeAmt {
            get {
                if (UcAgentVM.AgentData == null) {
                    return 0;
                } else {
                    return UcAgentVM.AgentData.wStoreNegativeAmt * -1;
                }
            }
        }

        public decimal wHoldAmt {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return AgentChipsByCage_Full_Data.Sum(q => q.wBHoldAmount);
                }
            }
        }

        public decimal wTotalStore {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return AgentChipsByCage_Full_Data.Sum(q => q.wBAmount);
                }
            }
        }

        public decimal wTotalWithDraw {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return AgentChipsByCage_Full_Data.Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }

        private bool _IsShowAllChipbyCage;

        public bool IsShowAllChipbyCage {
            get { return _IsShowAllChipbyCage; }
            set {
                Set(() => IsShowAllChipbyCage, ref _IsShowAllChipbyCage, value);
                if (AgentChipsByCage_Full_Data != null) {
                    if (value) {
                        //Show
                        AgentChipsByCage_Data = AgentChipsByCage_Full_Data;
                    } else {
                        //Hide
                        AgentChipsByCage_Data = new ObservableCollection<GetAgentChipsByCageResult>(AgentChipsByCage_Full_Data.Where(q => q.wBAmount != 0).ToList());
                    }
                }
            }
        }

        #endregion

        private ObservableCollection<GetChipTranResult> _ChipTran_I_Data;
        public ObservableCollection<GetChipTranResult> ChipTran_I_Data { get { return _ChipTran_I_Data; } set { Set(() => ChipTran_I_Data, ref _ChipTran_I_Data, value); RaisePropertyChanged("wTotalWithDraw_ChipI"); } }

        public decimal wTotalWithDraw_ChipI {
            get {
                if (ChipTran_I_Data == null) {
                    return 0;
                } else {
                    return ChipTran_I_Data.Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }

        //--------------------------------------------------------------------------------------------------------------------------------------------

        private Visibility _VisTransfer = Visibility.Collapsed;
        public Visibility VisTransfer { get { return _VisTransfer; } set { Set(() => VisTransfer, ref _VisTransfer, value); } }

        private Visibility _VisRepayment = Visibility.Collapsed;
        public Visibility VisRepayment { get { return _VisRepayment; } set { Set(() => VisRepayment, ref _VisRepayment, value); } }

        public Visibility VisAgentChipsByCage {
            get {
                switch (ChipTranType) {
                    case "B":
                        if (ChipActionType == "DEPOSIT") {
                            return Visibility.Collapsed;
                        } else {
                            return Visibility.Visible;
                        }
                    case "I":
                    case "CASH":
                        return Visibility.Collapsed;
                }

                return Visibility.Collapsed;

            }
        }

        public Visibility VisIOURefNo {
            get {
                switch (ChipTranType) {
                    case "I":
                        if (ChipActionType == "DEPOSIT") {
                            return Visibility.Visible;
                        } else {
                            return Visibility.Collapsed;
                        }
                }

                return Visibility.Collapsed;

            }
        }

        public Visibility VisAgentChipI {
            get {
                switch (ChipTranType) {
                    case "I":
                        if (ChipActionType == "DEPOSIT") {
                            return Visibility.Collapsed;
                        } else {
                            return Visibility.Visible;
                        }
                }

                return Visibility.Collapsed;

            }
        }


        #endregion

        #region Transfer Binding

        private UcAgentViewModel _UcAgentVM_Transfer;
        public UcAgentViewModel UcAgentVM_Transfer {
            get {
                if (_UcAgentVM_Transfer == null) {
                    _UcAgentVM_Transfer = new UcAgentViewModel();
                    _UcAgentVM_Transfer.isVisCName = Visibility.Collapsed;
                    _UcAgentVM_Transfer.PropertyChanged += _UcAgentVM_Transfer_PropertyChanged;
                }
                return _UcAgentVM_Transfer;
            }
        }
        void _UcAgentVM_Transfer_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(_UcAgentVM_Transfer.wAgentCodeIn)) {
                    if (TransferAgent_Data.Where(q => q.wAgentCodeIn == _UcAgentVM_Transfer.wAgentCodeIn).Any()) {
                        ShowMessage(DialogType.Caution, Lang.global_msgDuplicateAgent);
                    } else if (UcAgentVM.wAgentCodeIn == _UcAgentVM_Transfer.wAgentCodeIn) {
                        ShowMessage(DialogType.Caution, Lang.global_msgDuplicateAgent);
                    } else {
                        TransferAgent_Data.Add(new TransferAgentModel() {
                            wAgentCodeIn = _UcAgentVM_Transfer.wAgentCodeIn,
                            wAgentCode = _UcAgentVM_Transfer.wAgentCode,
                            wCName = _UcAgentVM_Transfer.wAgentCName,
                            wAmount = 0
                        });
                    }

                    UcAgentVM_Transfer.Reset();
                }
            }

        }

        private ObservableCollection<TransferAgentModel> _TransferAgent_Data;
        public ObservableCollection<TransferAgentModel> TransferAgent_Data {
            get {
                if (_TransferAgent_Data == null) {
                    _TransferAgent_Data = new ObservableCollection<TransferAgentModel>();
                }
                return _TransferAgent_Data;
            }
            set {
                Set(() => TransferAgent_Data, ref _TransferAgent_Data, value);
            }
        }

        private ICommand _delGrid;
        public ICommand delGrid {
            get {
                if (_delGrid == null) {
                    _delGrid = new RelayCommand<object>((param) => Del_TransferAgent_Data((TransferAgentModel)param));
                }
                return _delGrid;
            }
        }

        #endregion

        #region Repayment Binding

        public decimal wTllRtnAmt {
            get {
                if (Repayment_Full_Data == null) {
                    return 0;
                } else {
                    return Repayment_Full_Data.Sum(q => q.wInputIOURtnAmt) ?? 0;
                }
            }
        }

        public decimal wTllRtmPenalty {
            get {
                if (Repayment_Full_Data == null) {
                    return 0;
                } else {
                    return Repayment_Full_Data.Sum(q => q.wInputPenaltyRtnAmt) ?? 0;
                }
            }
        }

        private ObservableCollection<GetIOUOutstandingByAgentResult> _Repayment_Full_Data;
        public ObservableCollection<GetIOUOutstandingByAgentResult> Repayment_Full_Data {
            get {
                return _Repayment_Full_Data;
            }
            set {
                Set(() => Repayment_Full_Data, ref _Repayment_Full_Data, value);
                RaisePropertyChanged("wTllRtnAmt");
                RaisePropertyChanged("wTllRtmPenalty");
            }
        }

        private ObservableCollection<GetIOUOutstandingByAgentResult> _Repayment_Data;
        public ObservableCollection<GetIOUOutstandingByAgentResult> Repayment_Data { get { return _Repayment_Data; } set { Set(() => Repayment_Data, ref _Repayment_Data, value); } }

        private string _ChipRtnMType = "IOU";
        public string ChipRtnMType {
            get { return _ChipRtnMType; }
            set {
                Set(() => ChipRtnMType, ref _ChipRtnMType, value);
                Load_IOUOutstandingByAgent();
            }
        }

        public bool Enable_Repayment { get { return ChipTranType == "I" ? false : true; } }

        #endregion

        #region Function

        private void Del_TransferAgent_Data(TransferAgentModel pdata) { TransferAgent_Data.Remove(pdata); }

        private async void Load_AgentChipsByCage(string pAgentCodeIn, string pCurrCode) {
            GetAgentChipsByCageRp _u = await _repository.GetAgentChipsByCageAsync(new GetAgentChipsByCageRt() { pAgentCodeIn = pAgentCodeIn, pCurrCode = pCurrCode, pLocationGrp = LoginInfo.wCompLocationGrp, puserRid = LoginInfo.wUserRid });

            if (_u.wRecordCount > 0) {
                if (AgentChipsByCage_Full_Data != null) {
                    AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                }

                AgentChipsByCage_Full_Data = new ObservableCollection<GetAgentChipsByCageResult>();
                AgentChipsByCage_Full_Data.CollectionChanged += AgentChipsByCage_Full_Data_CollectionChanged;

                foreach (GetAgentChipsByCageResult item in new ObservableCollection<GetAgentChipsByCageResult>(_u.wLst)) {
                    AgentChipsByCage_Full_Data.Add(item);
                }

                if (IsShowAllChipbyCage) {
                    //Show
                    AgentChipsByCage_Data = AgentChipsByCage_Full_Data;
                } else {
                    //Hide
                    AgentChipsByCage_Data = new ObservableCollection<GetAgentChipsByCageResult>(AgentChipsByCage_Full_Data.Where(q => q.wBAmount != 0).ToList());
                }

            } else {
                if (AgentChipsByCage_Full_Data != null) {
                    AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                }

                AgentChipsByCage_Full_Data = null;
            }

        }

        private void AgentChipsByCage_Full_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetAgentChipsByCageResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= AgentChipsByCage_Full_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetAgentChipsByCageResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += AgentChipsByCage_Full_Data_item_PropertyChanged;
                }
            }
        }

        private void AgentChipsByCage_Full_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wWithdrawAmt") {
                RaisePropertyChanged("wTotalWithDraw");
            }
        }

        private async void Load_ChipIIOURefNo(string pAgentCodeIn, string pCurrCode) {
            GetChipIIOURefNo_ByAgentRp _u = await _repository.GetChipIIOURefNo_ByAgentAsync(new GetChipIIOURefNo_ByAgentRt() { pAgentCodeIn = pAgentCodeIn, pCurrCode = pCurrCode });

            if (_u.wRecordCount > 0) {
                ChipIIOU_Data = new ObservableCollection<GetChipIIOURefNo_ByAgentResult>(_u.wLst);
            } else {
                ChipIIOU_Data = null;
            }

        }

        private async void Load_IOUOutstandingByAgent(string pAgentCodeIn, string pCurrCode) {

            GetIOUOutstandingByAgentRp _u = await _repository.GetIOUOutstandingByAgentAsync(new GetIOUOutstandingByAgentRt() {
                pAgentCodeIn = pAgentCodeIn,
                pCompNo = 0,
                pCurrCode = pCurrCode,
                pLocationGrp = LoginInfo.wCompLocationGrp,
                pLineGrp = LoginInfo.wLineGrp
            });

            if (_u.wRecordCount > 0) {
                if (Repayment_Full_Data != null) {
                    Repayment_Full_Data.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                }

                Repayment_Full_Data = new ObservableCollection<GetIOUOutstandingByAgentResult>();
                Repayment_Full_Data.CollectionChanged += Repayment_Full_Data_CollectionChanged;

                foreach (GetIOUOutstandingByAgentResult item in new ObservableCollection<GetIOUOutstandingByAgentResult>(_u.wLst)) {
                    Repayment_Full_Data.Add(item);
                }

                //Repayment_Full_Data = new ObservableCollection<GetIOUOutstandingByAgentResult>(_u.wLst);
                Load_IOUOutstandingByAgent();
            } else {

                if (Repayment_Full_Data != null) {
                    Repayment_Full_Data.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                }

                Repayment_Full_Data = null;
                Repayment_Data = null;

            }

        }

        private void Repayment_Full_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetIOUOutstandingByAgentResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Repayment_Full_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetIOUOutstandingByAgentResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Repayment_Full_Data_item_PropertyChanged;
                }
            }
        }

        private void Repayment_Full_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wInputIOURtnAmt") {
                GetIOUOutstandingByAgentResult _data = (GetIOUOutstandingByAgentResult)sender;

                if (_data.wInputIOURtnAmt > _data.wOutstanding) {
                    _data.wInputIOURtnAmt = _data.wOutstanding;
                }

                RaisePropertyChanged("wTllRtnAmt");
            }
            if (e.PropertyName == "wInputPenaltyRtnAmt") {

                GetIOUOutstandingByAgentResult _data = (GetIOUOutstandingByAgentResult)sender;

                if (_data.wInputPenaltyRtnAmt > _data.wPenaltyAmt) {
                    _data.wInputPenaltyRtnAmt = _data.wPenaltyAmt;
                }

                RaisePropertyChanged("wTllRtmPenalty");
            }
        }

        private void Load_IOUOutstandingByAgent() {
            if (Repayment_Full_Data != null) {
                Repayment_Data = new ObservableCollection<GetIOUOutstandingByAgentResult>(Repayment_Full_Data.Where(q => q.wMType == ChipRtnMType).ToList());
            }
        }

        private async void Load_ChipTran_I_Data(string pAgentCodeIn, string pCurrCode) {
            GetChipTranRp _u = await _repository.GetChipTranAsync(new GetChipTranRt() {
                pAgentCodeIn = pAgentCodeIn
                ,
                pCurrCode = pCurrCode
                ,
                pType = 'I'
                ,
                pStatus = 'O'
                ,
                pTranType = "CS"
            });

            if (_u.wRecordCount > 0) {
                //ChipTran_I_Data = new ObservableCollection<GetChipTranResult>(_u.wLst);
                if (ChipTran_I_Data != null) {
                    ChipTran_I_Data.CollectionChanged -= ChipTran_I_Data_CollectionChanged;
                }

                ChipTran_I_Data = new ObservableCollection<GetChipTranResult>();
                ChipTran_I_Data.CollectionChanged += ChipTran_I_Data_CollectionChanged;

                foreach (GetChipTranResult item in new ObservableCollection<GetChipTranResult>(_u.wLst)) {
                    ChipTran_I_Data.Add(item);
                }
            } else {
                ChipTran_I_Data = null;
            }
        }

        private void ChipTran_I_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetChipTranResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= ChipTran_I_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetChipTranResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += ChipTran_I_Data_item_PropertyChanged;
                }
            }
        }

        private void ChipTran_I_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wWithdrawAmt") {

                GetChipTranResult _data = (GetChipTranResult)sender;

                if (_data.wWithdrawAmt > _data.wCashChip) {
                    _data.wWithdrawAmt = _data.wCashChip;
                }

                RaisePropertyChanged("wTotalWithDraw_ChipI");

                //Search and fill back the amt to iou
                if (ChipActionType == "REPAYMENT") {
                    foreach (GetIOUOutstandingByAgentResult item in Repayment_Full_Data.Where(q => q.wRefNo == _data.wIOURefNo)) {
                        item.wInputIOURtnAmt = _data.wWithdrawAmt;
                    }
                }
            }
        }

        private void Reset_ChipIIOU() {
            wIOURefNo = null;
        }

        private void Reset_Chip_I_data() {
            //Clear Repayment data
            if (Repayment_Full_Data != null) {
                foreach (GetIOUOutstandingByAgentResult item in Repayment_Full_Data) {
                    item.wInputIOURtnAmt = 0;
                    item.wInputPenaltyRtnAmt = 0;
                }
            }

            //Clear Chip I Data
            if (ChipTran_I_Data != null) {
                foreach (GetChipTranResult item in ChipTran_I_Data) {
                    item.wWithdrawAmt = 0;
                }
            }
        }
        #endregion

        //Cleanup Action
        public override void Cleanup() {

            //Clean all the vm which u use in this vm
            if (UcDateVM != null) {
                UcDateVM.Cleanup();
            }

            if (UcCompanyVM != null) {
                UcCompanyVM.Cleanup();
            }

            if (UcAgentVM != null) {
                UcAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                UcAgentVM.Cleanup();
            }

            if (UcAmountVM != null) {
                UcAmountVM.PropertyChanged -= _UcAmountVM_PropertyChanged;
                UcAmountVM.Cleanup();
            }

            if (UcAgentVM_Transfer != null) {
                UcAgentVM_Transfer.PropertyChanged -= _UcAgentVM_Transfer_PropertyChanged;
                UcAgentVM_Transfer.Cleanup();
            }

            if (AgentChipsByCage_Full_Data != null) {
                AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                AgentChipsByCage_Full_Data = null;
            }
            if (Repayment_Full_Data != null) {
                Repayment_Full_Data.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                Repayment_Full_Data = null;
            }

            base.Cleanup();
        }

    }

    public class TransferAgentModel {
        public string wAgentCodeIn { get; set; }
        public string wAgentCodeDisplay { get; set; }
        public string wAgentCode { get; set; }
        public string wCName { get; set; }
        public decimal wAmount { get; set; }
    }
}