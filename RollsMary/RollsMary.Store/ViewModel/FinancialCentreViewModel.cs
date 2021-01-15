using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Data;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Global.OptionLst.Financial;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;

namespace RollsMary.Store.ViewModel {
    public class FinancialCentreViewModel : RollsMary.Base.ViewModel.ViewModelBase {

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
                UcAgentVM.PropertyChanged -= __UcAgentVM_PropertyChanged;
                UcAgentVM.Cleanup();
            }

            if (UcCustomerVM != null) {
                UcCustomerVM.Cleanup();
            }

            if (UcAmountVM != null) {
                UcAmountVM.PropertyChanged -= __UcAmountVM_PropertyChanged;
                UcAmountVM.Cleanup();
            }

            if (UcAgentVM_Transfer != null) {
                UcAgentVM_Transfer.PropertyChanged -= __UcAgentVM_Transfer_PropertyChanged;
                UcAgentVM_Transfer.Cleanup();
            }

            if (UcAgentVM_Repayment != null) {
                UcAgentVM_Repayment.PropertyChanged -= __UcAgentVM_Repayment_PropertyChanged;
                UcAgentVM_Repayment.Cleanup();
            }

            if (TransferAgent_Data != null) {
                TransferAgent_Data = null;
            }

            if (AgentChipsByCage_Full_Data != null) {
                AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                AgentChipsByCage_Full_Data = null;
            }

            if (Repayment_Full_Data != null) {
                Repayment_Full_Data.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                Repayment_Full_Data = null;
            }

            if (ChipTran_I_Data != null) {
                ChipTran_I_Data.CollectionChanged -= ChipTran_I_Data_CollectionChanged;
                ChipTran_I_Data = null;
            }

            if (Capital_Hold_Data != null) {
                Capital_Hold_Data.CollectionChanged -= Capital_Hold_Data_CollectionChanged;
                Capital_Hold_Data = null;
            }

            if (Capital_Mth_Data != null) {
                Capital_Mth_Data.CollectionChanged -= Capital_Mth_Data_CollectionChanged;
                Capital_Mth_Data = null;
            }

            if (Capital_Store_Data != null) {
                Capital_Store_Data.CollectionChanged -= Capital_Store_Data_CollectionChanged;
                Capital_Store_Data = null;
            }
            _bwForCheckBlackList.Dispose();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FinancialCentreViewModel>(TypeKey);
        }

        private FinancialDisplayType __DisplayType = FinancialDisplayType.ALL;
        private FinancialDisplayModel __DisplayModel = FinancialDisplayLst.Options.Where(q => q.DisplayType == FinancialDisplayType.ALL).FirstOrDefault();

        private StoreRepository __repository = new StoreRepository();
        private GetChipTran_RowIDRp __printObjData;
        private bool __SaveImage = false;
        private string __CustomerRID = "";
        private CollectionView __GroupingAgentChipsByCage_Data;
        private GetIOUTran_ByRowID_StoreRp __IOUTranResultLst;
        private bool __isPrintIOU = false;
        private string __isEnableCashContractNo = "";
        private string __isEnableCashPrintContractNo = "";
        private string __isEnableEasybeyOneTimeSave = "";
        private ObservableCollection<GetAgentAuthByCodeInResult> __AuthLst = new ObservableCollection<GetAgentAuthByCodeInResult>();
        private bool AmountLock = false; // Lock for Amount update.
        private bool RefNoLock = false; // Lock for RefNo update.
        private bool ChipILock = false; // Lock for Chip I udpate.
        private bool IsStoreCard = false; //Check if Store Card then unlock Checking --如果公司內部卡, 需要顯示相同場館ONLY
        private bool IsStoreNegative = false;
        private long _BPlayRefRowID;
        private bool IsShowBPlayChip_I = false;
        private bool __isCheckAgentIsCreateQualified = false;//2018-09-04 OP#20576,會計開戶條件,判斷需不需要再check多一次
        private BackgroundWorker _bwForCheckBlackList = new BackgroundWorker();
        private string _CheckedCustomer = "";//當前已check黑名單客戶
        private bool _wCRMSkipAuth = false;
        private bool _wCRMSkipIVR = false;

        //用於記錄Hit中的黑名單
        private List<BlackListMatchModel> __blackListMatchList = new List<BlackListMatchModel>();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.FINANCIAL_CENTRE;
            ModuleTitle = Lang.txtTransferCentre;

            TitleName = Lang.txtTransferCentre;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _bwForCheckBlackList.DoWork += Bw_DoWork;
            IsEastBetNewFlow = SysInfo.GetLoginInfoSysParam("IS_EASYBET_V2", "");
            Decimal _pitRequestTransferTotalAmt = 0;
            if (PageActionType != ActionType.INSERT) {
                UcAgentVM.wIsEnabled = false;
            }
            GenTransferGuid();
            if (ParamIn != null && ParamIn is FinancialCentreModel) {

                //CRM Capital Hold
                _wCRMSkipAuth = ((FinancialCentreModel)ParamIn).wCRMSkipAuth;
                _wCRMSkipIVR = ((FinancialCentreModel)ParamIn).wCRMSkipIVR;
                if (((FinancialCentreModel)ParamIn).wIsShowDollar) {
                    UcAmountVM.IsShowDollar = true;
                }


                if (!string.IsNullOrEmpty(((FinancialCentreModel)ParamIn).bAgentCodeIn)) {

                    UcAgentVM.wAgentCodeIn = ((FinancialCentreModel)ParamIn).bAgentCodeIn;
                    //        UcCustomerVM.wAgentCodeIn= ((FinancialCentreModel)ParamIn).bAgentCodeIn;
                    if (((FinancialCentreModel)ParamIn).bFlowCd == "Telebet_V2" || ((FinancialCentreModel)ParamIn).bFlowCd == "TelebetB_V2" || ((FinancialCentreModel)ParamIn).bFlowCd == "EasyBet") {
                        UcAgentVM.wIsEnabled = true;
                    } else {
                        UcAgentVM.wIsEnabled = false;
                    }
                }

                if (((FinancialCentreModel)ParamIn).wCustomerRID != 0) {

                    UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;

                }
                UcCustomerVM.wCustCName = ((FinancialCentreModel)ParamIn).wCustName;
                wCustIDNo = ((FinancialCentreModel)ParamIn).wIDNo;

                wRollingBatchGuid = ((FinancialCentreModel)ParamIn).wRollingBatchGuid;
                wRollingCentreRefNo = ((FinancialCentreModel)ParamIn).wRollingCentreRefNo;
                wRollingCentrePlayType = ((FinancialCentreModel)ParamIn).wRollingCentrePlayType;

                //一條龍自動連本金2
                if (!string.IsNullOrEmpty(wRollingBatchGuid)) {
                    GenTransferGuid("RTC");
                    IsWithStore = true;
                }

                wRollingAgentCodeIn = ((FinancialCentreModel)ParamIn).wRollingAgentCodeIn;
                wRequestRID = ((FinancialCentreModel)ParamIn).RequestRID;
                RollingDtl = ((FinancialCentreModel)ParamIn).RollingDtl;
                RequestDtl = ((FinancialCentreModel)ParamIn).RequestDtl;

                __DisplayType = ((FinancialCentreModel)ParamIn).pDisplayType;
                __DisplayModel = FinancialDisplayLst.Options.Where(q => q.DisplayType == __DisplayType).FirstOrDefault();

                RaisePropertyChanged("FinancialServiceTypeLst");
                RaisePropertyChanged("FinancialTranTypeLst");

                FinancialServiceType = __DisplayModel.wServiceType.FirstOrDefault();
                FinancialTranType = __DisplayModel.wTranType.FirstOrDefault();

                if (__DisplayType == FinancialDisplayType.ALL) {
                    FinancialServiceType = null;
                    AreaType = null;
                    UcAmountVM.wCurrCode = "";
                    UcAmount_DepositTypeVM.wCurrCode = "";
                } else {
                    if (ParamIn is FinancialCentreModel) {
                        UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode ?? "";
                        if (((FinancialCentreModel)ParamIn).bFunctionCd == ViewModelCode.ROLLCENTERDTL) {
                            UcAmountVM.IsEnabledwCurrCode = false;
                        }

                        if (((FinancialCentreModel)ParamIn).bFunctionCd == ViewModelCode.PITREQUESTLST) {
                            UcAmountVM.IsEnabledwCurrCode = false;

                            if (((FinancialCentreModel)ParamIn).pDisplayType == FinancialDisplayType.REQUEST) {
                                FinancialServiceType = RequestDtl.TranType;
                                FinancialTranType = RequestDtl.CashFlow;

                                if (RequestDtl.TranType == "TRANSFER") {
                                    UcAgentVM_Transfer.wAgentCodeIn = RequestDtl.ToAgentCodeIn;

                                    if (RequestDtl.TransferList?.Count() > 0) {
                                        foreach (var item in RequestDtl.TransferList) {
                                            TransferAgent_Data.Add(new TransferAgentModel() {
                                                wAgentCodeIn = item.ToAgentCodeIn,
                                                wAgentCode = item.ToAgentCode,
                                                wAgentCodeDisplay = item.ToAgentCodeInDisplay,
                                                wCName = item.ToAgentCName,
                                                wCurrCode = item.CurrCode,
                                                wAmount = item.Amt
                                            });
                                            _pitRequestTransferTotalAmt += item.Amt;
                                        }
                                    }
                                    UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                                    UcAmountVM.wCurrCode = RequestDtl.CurrCode;
                                }
                                if (RequestDtl.TranType == "DEPOSIT") {
                                    UcAmount_DepositTypeVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                                    UcAmount_DepositTypeVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                                }
                                AreaType = "L";
                                FinancialActionType = RequestDtl.Action;

                            }
                        }
                    }
                }

                this.ParentWindow.Top = 20;
                this.ParentWindow.Left = (SystemParameters.PrimaryScreenWidth - 1300) / 2;

                if (ParamIn.bActionType == ActionType.INSERT || ParamIn.bActionType == ActionType.NONE || ParamIn.bActionType == 0) {
                    Set_CommandEnable(CommandLst.PrintCommand, false);
                }
            }
            LoadMSysTableByItemCode("IS_ENABLE_CASHCONTRACTNO");
            LoadMSysTableByItemCode("IS_ENABLE_PRINT_CASHCONTRACTNO");
            LoadMSysTableByItemCode("IS_ENABLE_EASYBEY_OT_FUNDIN_METHOD");

            if (ParamIn.bType == "SETTLEPAID") {
                FinancialServiceType = "WITHDRAWAL";
                FinancialTranType = "CHIPB";
                FinancialActionType = "REPAYMENT";
                AreaType = "O";
                Raise_Vis_Detail();
            }

            if (ParamIn.bFunctionCd == "POKERCENTREDTL" || ParamIn.bFunctionCd == "POKERAGENTROLLLST") {
                FinancialServiceType = ((FinancialCentreModel)ParamIn).wFinancialServiceType;
                FinancialActionType = "CASH";
                FinancialTranType = "CHIPB";
                AreaType = "L";

                string[] _amt = ParamIn.bMsg.Split(';');

                UcCustomerVM.wCustCName = _amt[0];
                wRemark = ParamIn.bRefNo;
            } else if (ParamIn.bFunctionCd == "AGENTPROFILEHOLDCHIPTRANLST") {
                //FinancialServiceType = ((FinancialCentreModel)ParamIn).wFinancialServiceType;
                //FinancialActionType = "CASH";
                //FinancialTranType = "CHIPB";
                UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
            }

            //IVR
            if (ParamIn.bFlowCd == "IVR_Chip_WithDrawal") {
                __wIVRActionVerifyRequestDtlRid = ((FinancialCentreModel)ParamIn).wIVRActionVerifyRequestDtlRid;
                UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
            } else if (ParamIn.bFlowCd == "IVR_Chip_transfer") {
                //IVR_Chip_transfer

                //if (FinancialServiceType == "TRANSFER") {
                __wIVRActionVerifyRequestDtlRid = ((FinancialCentreModel)ParamIn).wIVRActionVerifyRequestDtlRid;
                FinancialServiceType = "TRANSFER";

                UcAgentVM_Transfer.wAgentCodeIn = ((FinancialCentreModel)ParamIn).wPropsChipAgentCodeIn;
                UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;

                //-- }

            } else if (ParamIn.bFlowCd == "IVR_ChipB_Roll") {//IVR_ChipB_Roll
                __wIVRActionVerifyRequestDtlRid = ((FinancialCentreModel)ParamIn).wIVRActionVerifyRequestDtlRid;
                UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
            }

            // Flow
            if (ParamIn is FinancialCentreModel) {
                if (IsFlow) {
                    //Input from Flow, Set default value
                    switch (((FinancialCentreModel)ParamIn).bFlowCd) {
                        case "Telebet":
                            FinancialServiceType = "WITHDRAWAL";

                            wTelbSessionID = ((FinancialCentreModel)ParamIn).wSessionIDStr + "_" + ((FinancialCentreModel)ParamIn).wTelebetRowID;
                            wTelebetRid = ((FinancialCentreModel)ParamIn).wTelebetRowID;
                            wTelebetSessionID = ((FinancialCentreModel)ParamIn).wSessionID;
                            UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                            UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;

                            break;
                        case "TelebetB":
                            IsShowBPlayChip_I = true;
                            FinancialServiceType = ((FinancialCentreModel)ParamIn).wFinancialServiceType;

                            if (string.IsNullOrEmpty(FinancialServiceType)) {
                                FinancialServiceType = "WITHDRAWAL";

                                wTelbSessionID = ((FinancialCentreModel)ParamIn).wSessionIDStr + "_" + ((FinancialCentreModel)ParamIn).wTelebetRowID;
                                wTelebetRid = ((FinancialCentreModel)ParamIn).wTelebetRowID;
                                wTelebetSessionID = ((FinancialCentreModel)ParamIn).wSessionID;
                                UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                                UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                                UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            } else {
                                __DisplayType = ((FinancialCentreModel)ParamIn).pDisplayType;
                                __DisplayModel = FinancialDisplayLst.Options.Where(q => q.DisplayType == __DisplayType).FirstOrDefault();
                                FinancialTranType = __DisplayModel.wTranType.FirstOrDefault();
                                AreaType = "L";

                                UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;

                                RaisePropertyChanged("FinancialServiceTypeLst");
                                RaisePropertyChanged("FinancialTranTypeLst");

                                UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                                UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                                wRemark = (((FinancialCentreModel)ParamIn).wRemark ?? "").Replace("<Ratio>", Lang.txtBPlayRatio);
                                wBPlayRefNo = ((FinancialCentreModel)ParamIn).wBPlayRefNo;
                                _BPlayRefRowID = ((FinancialCentreModel)ParamIn).wBPlayRowID;

                                if (FinancialServiceType != "WITHDRAWAL") {
                                    __DisplayType = FinancialDisplayType.ALL; // Reset __DisplayType = ALL, 如果佢人手轉去提款時, 可以出晒所有單
                                }
                            }
                            break;
                        case "PropsChip":
                            if (((FinancialCentreModel)ParamIn).wTranType == "CR") {
                                FinancialServiceType = "WITHDRAWAL";
                            } else {
                                FinancialServiceType = "DEPOSIT";
                            }

                            UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                            UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            UcAmountVM_To.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;

                            //2019-05-22 fix bug 道具碼管理 發現回柴時... 如果點了本地後... 金額貨幣全不同了
                            if (FinancialServiceType == "DEPOSIT") {
                                UcAmount_DepositTypeVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                                UcAmount_DepositTypeVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            }
                            break;
                        case "SCMv3_PropsChip":
                            if (((FinancialCentreModel)ParamIn).wTranType == "CR") {
                                FinancialServiceType = "WITHDRAWAL";
                            } else {
                                FinancialServiceType = "DEPOSIT";
                            }

                            UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                            UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            UcAmountVM_To.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;

                            //2019-05-22 fix bug 道具碼管理 發現回柴時... 如果點了本地後... 金額貨幣全不同了
                            if (FinancialServiceType == "DEPOSIT") {
                                UcAmount_DepositTypeVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                                UcAmount_DepositTypeVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            }
                            break;
                        case "Telebet_V2":
                        case "TelebetB_V2":
                        case "EasyBet":
                            FinancialServiceType = ((FinancialCentreModel)ParamIn).wFinancialServiceType;

                            wTelebetTranDtlRowID = ((FinancialCentreModel)ParamIn).wTelebetTranDtlRowID;
                            UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                            UcCustomerVM.wCustCName = ((FinancialCentreModel)ParamIn).wTelbCustomerID;
                            UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            UcAmountVM_To.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            wRemark = ((FinancialCentreModel)ParamIn).wRemark;

                            if (FinancialServiceType == "TRANSFER") {
                                UcAgentVM_Transfer.wAgentCodeIn = ((FinancialCentreModel)ParamIn).wPropsChipAgentCodeIn;
                            }

                            break;
                        case "EasyBetWallet_V3": //2018-11-14 R#52752  SCM V3 
                        case "SCMv3_EasyBet":
                        case "EasyBetWallet":
                            FinancialServiceType = ((FinancialCentreModel)ParamIn).wFinancialServiceType;
                            wTelebetTranDtlRowID = ((FinancialCentreModel)ParamIn).wTelebetTranDtlRowID;
                            wTelebetWalletRowID = ((FinancialCentreModel)ParamIn).wTelebetWalletRowID;
                            //UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                            //UcCustomerVM.wCustCName = ((FinancialCentreModel)ParamIn).wTelbCustomerID;
                            UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;

                            wRemark = ((FinancialCentreModel)ParamIn).wRemark;

                            UcAmount_DepositTypeVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            UcAmount_DepositTypeVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            UcAmount_DepositTypeVM.IsEnabledwCurrCode = false;//跨區不能改提取金額
                            //UcAmount_DepositTypeVM.IsReadOnlywAmount = true;//跨區不能改貨幣

                            if (FinancialServiceType == "TRANSFER") {
                                UcAgentVM_Transfer.wAgentCodeIn = ((FinancialCentreModel)ParamIn).wPropsChipAgentCodeIn;
                            }

                            //一定要襬在最後，否則金額會被Set為0
                            UcAmountVM_To.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;//跨區要默認跟 轉賬的貨幣
                            UcAmountVM_To.IsEnabledwCurrCode = false;//跨區不能改提取金額
                            UcAmountVM_To.IsReadOnlywAmount = true;//跨區不能改貨幣
                            break;

                        case "BPlay":
                        case "SCMv3_BPlay":
                            GenTransferGuid("BTC");
                            wRollingCentrePlayType = "B";
                            IsShowBPlayChip_I = true;

                            //UcAgentVM.wAgentCodeIn = ((FinancialCentreModel)ParamIn).bAgentCodeIn;
                            FinancialServiceType = ((FinancialCentreModel)ParamIn).wFinancialServiceType;
                            __DisplayType = ((FinancialCentreModel)ParamIn).pDisplayType;
                            __DisplayModel = FinancialDisplayLst.Options.Where(q => q.DisplayType == __DisplayType).FirstOrDefault();
                            FinancialTranType = __DisplayModel.wTranType.FirstOrDefault();
                            AreaType = "L";

                            UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;

                            RaisePropertyChanged("FinancialServiceTypeLst");
                            RaisePropertyChanged("FinancialTranTypeLst");


                            UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                            UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            wRemark = "";
                            wBPlayRefNo = ((FinancialCentreModel)ParamIn).wBPlayRefNo;
                            _BPlayRefRowID = ((FinancialCentreModel)ParamIn).wBPlayRowID;

                            if (FinancialServiceType != "WITHDRAWAL") {
                                __DisplayType = FinancialDisplayType.ALL; // Reset __DisplayType = ALL, 如果佢人手-轉去提款時, 可以出晒所有單
                            }

                            if (FinancialServiceType == "TRANSFER") {
                                UcAgentVM_Transfer.wAgentCodeIn = ((FinancialCentreModel)ParamIn).wPropsChipAgentCodeIn;
                            }
                            wTelebetTranDtlRowID = ((FinancialCentreModel)ParamIn).wTelebetTranDtlRowID;

                            if (((FinancialCentreModel)ParamIn).bFlowCd == "SCMv3_BPlay") {
                                wRollingCentrePlayType = "BE";//2019-03-28  電投用ShowType:A/B數/M 團 =  E / BE / BG
                                UcAmountVM.IsEnabledwCurrCode = true;//E城出碼的B數部分不能改貨幣


                                UcAmount_DepositTypeVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                                UcAmount_DepositTypeVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                                UcAmount_DepositTypeVM.IsEnabledwCurrCode = false;//跨區不能改提取金額
                                //UcAmount_DepositTypeVM.IsReadOnlywAmount = true;//跨區不能改貨幣

                                UcAmountVM_To.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;//跨區要默認跟 轉賬的貨幣
                                UcAmountVM_To.IsEnabledwCurrCode = false;//跨區不能改提取金額
                                UcAmountVM_To.IsReadOnlywAmount = true;//跨區不能改貨幣
                            }
                            break;
                        case "SCMv3_APlay":
                            wRollingCentrePlayType = "E";//2019-03-28  電投用ShowType: A/B數/M 團 =  E / BE / BG
                            FinancialServiceType = ((FinancialCentreModel)ParamIn).wFinancialServiceType;
                            wTelebetTranDtlRowID = ((FinancialCentreModel)ParamIn).wTelebetTranDtlRowID;
                            UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                            UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;

                            UcAmount_DepositTypeVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                            UcAmount_DepositTypeVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                            UcAmount_DepositTypeVM.IsEnabledwCurrCode = false;//跨區不能改提取金額
                            //UcAmount_DepositTypeVM.IsReadOnlywAmount = true;//跨區不能改貨幣

                            wRemark = ((FinancialCentreModel)ParamIn).wRemark;
                            if (FinancialServiceType == "TRANSFER") {
                                UcAgentVM_Transfer.wAgentCodeIn = ((FinancialCentreModel)ParamIn).wPropsChipAgentCodeIn;
                            }

                            //一定要襬在最後，否則金額會被Set為0
                            UcAmountVM_To.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;//跨區要默認跟 轉賬的貨幣
                            UcAmountVM_To.IsEnabledwCurrCode = false;//跨區不能改提取金額
                            UcAmountVM_To.IsReadOnlywAmount = true;//跨區不能改貨幣
                            break;
                    }
                }

                if (((FinancialCentreModel)ParamIn).bFlowCd == "ROLLCENTERDTL" || ((FinancialCentreModel)ParamIn).bFlowCd == "PITREQUESTLST") {

                    if (RequestDtl != null) {
                        UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount + (RequestDtl.TranType == "TRANSFER" ? _pitRequestTransferTotalAmt : 0);
                    } else {
                        UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;
                    }

                }
            }

            if (ParamIn.bData is SUNAppQRCodeDtlModel) {
                if (((SUNAppQRCodeDtlModel)ParamIn.bData).serviceType == 2) {
                    FinancialServiceType = "DEPOSIT";
                    FinancialTranType = "CHIPB";
                    AreaType = "L";

                    UcAmount_DepositTypeVM.wCurrCode = ((SUNAppQRCodeDtlModel)ParamIn.bData).currencyCode;
                    UcAmount_DepositTypeVM.wAmount = (((SUNAppQRCodeDtlModel)ParamIn.bData).amount ?? 0) * 10000;
                }

                if (((SUNAppQRCodeDtlModel)ParamIn.bData).serviceType == 3) {
                    FinancialServiceType = "WITHDRAWAL";
                    FinancialTranType = "CHIPB";
                    AreaType = "L";

                    UcAmountVM.wCurrCode = ((SUNAppQRCodeDtlModel)ParamIn.bData).currencyCode;
                    UcAmountVM.wAmount = (((SUNAppQRCodeDtlModel)ParamIn.bData).amount ?? 0) * 10000;
                }

            }
            //isInitLoaded = true;
            base.Preload();
        }

        #region Command
        public override void Run_ResetCommand() {

            Load_TransferAgent();

            Reset_Detail_data();

            UcAmountVM.wAmount = 0;
            UcAmountVM.wAmount_Win = 0;

            UcAmount_DepositTypeVM.wAmount = 0;
            UcAmount_DepositTypeVM.wAmount_Win = 0;
            UcAmount_DepositTypeVM.wAmountHKD_CashChip = 0;
            UcAmount_DepositTypeVM.wAmountHKD_Cheque = 0;
            UcAmount_DepositTypeVM.wAmountHKD_Commission = 0;
            UcAmount_DepositTypeVM.wAmountHKD_RemittanceTran = 0;

            UcAmountVM_To.wAmount = 0;
            UcAmountVM_To.wAmount_Win = 0;

            wRemark = "";

            base.Run_ResetCommand();
        }

        public override bool Before_SaveCommand() {

            return Before_Save() && base.Before_SaveCommand();

        }

        public override bool Before_SavePrintCommand() {
            return Before_Save() && base.Before_SavePrintCommand();
        }

        public override void Run_SaveCommand() {

            Save();
            base.Run_SaveCommand();
        }

        public override void Run_SavePrintCommand() {
            base.Run_SavePrintCommand();
            Save(true);
        }

        private async void LoadPrintData(long wRowID, string wTransferType) {
            if (wTransferType == "IOU") {
                GetIOUTran_ByRowID_StoreRt _rt = new GetIOUTran_ByRowID_StoreRt() { pRowID = wRowID };
                GetIOUTran_ByRowID_StoreRp _u = await __repository.GetIOUTran_ByRowID_Store(_rt);
                if (_u.msg == "OK" && _u.wLst != null) {
                    __IOUTranResultLst = _u;
                    __isPrintIOU = true;
                    Run_PrintCommand();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgErrHasNoDataToPrint);
                }
            } else {
                GetChipTran_RowIDRp _u = await __repository.GetChipTran_RowIDAsync(wRowID);
                if (_u.msg == "OK" && _u.wLst != null) {
                    __printObjData = _u;
                    __isPrintIOU = false;
                    Run_PrintCommand();
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgErrHasNoDataToPrint);
                }
            }

        }

        public async override void Run_PrintCommand() {

        }

        private void LoadMSysTableByItemCode(string pItemCode) {
            if (pItemCode == "IS_ENABLE_CASHCONTRACTNO") {
                __isEnableCashContractNo = SysInfo.GetLoginInfoSysParam(pItemCode);
            } else if (pItemCode == "IS_ENABLE_PRINT_CASHCONTRACTNO") {
                __isEnableCashPrintContractNo = SysInfo.GetLoginInfoSysParam(pItemCode);
            } else if (pItemCode == "IS_ENABLE_EASYBEY_OT_FUNDIN_METHOD") {
                __isEnableEasybeyOneTimeSave = SysInfo.GetLoginInfoSysParam(pItemCode, "");

            }
        }

        private ICommand __Reset_ChipIIOU_Command;
        public ICommand Reset_ChipIIOU_Command {
            get {
                if (__Reset_ChipIIOU_Command == null) {
                    __Reset_ChipIIOU_Command = new RelayCommand(() => Reset_ChipIIOU());
                }
                return __Reset_ChipIIOU_Command;
            }
        }

        private ICommand __FilterText_AC_Command;
        public ICommand FilterText_AC_Command {
            get {
                if (__FilterText_AC_Command == null) {
                    __FilterText_AC_Command = new RelayCommand(() => Search_View_Repayment());
                }
                return __FilterText_AC_Command;
            }
        }

        private ICommand __FilterText_RefNo_Command;
        public ICommand FilterText_RefNo_Command {
            get {
                if (__FilterText_RefNo_Command == null) {
                    __FilterText_RefNo_Command = new RelayCommand(() => Search_View_Repayment());
                }
                return __FilterText_RefNo_Command;
            }
        }

        private ICommand __OnChipIIOUSelectedCommand;
        public ICommand OnChipIIOUSelectedCommand {
            get {
                if (__OnChipIIOUSelectedCommand == null) {
                    __OnChipIIOUSelectedCommand = new RelayCommand<object>((param) => OnChipIIOUSelected(param));
                }
                return __OnChipIIOUSelectedCommand;
            }
        }

        private ICommand __OnPopupCapital_FreezeSourceCommand;
        public ICommand OnPopupCapital_FreezeSourceCommand {
            get {
                if (__OnPopupCapital_FreezeSourceCommand == null) {
                    __OnPopupCapital_FreezeSourceCommand = new RelayCommand<object>((param) => OnPopCapital_FreezeSource(param));
                }
                return __OnPopupCapital_FreezeSourceCommand;
            }
        }

        #endregion

        #region UserControl

        /// <summary>
        /// wCurDateTime
        /// </summary>
        /// 
        private bool __IsShowUCAmtDepositType = true;
        public bool IsShowUCAmtDepositType {
            get { return __IsShowUCAmtDepositType; }
            set {
                Set(() => IsShowUCAmtDepositType, ref __IsShowUCAmtDepositType, value);

            }
        }


        private UcDateViewModel __UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel() { IsShowDate = true };
                    __UcDateVM.wDate = System.DateTime.UtcNow.AddHours(8);
                    __UcDateVM.IsShowDateText = false;
                }
                return __UcDateVM;
            }
        }

        /// <summary>
        /// wDate
        /// </summary>
        private UcDateViewModel __UcDateVM_Insert;
        public UcDateViewModel UcDateVM_Insert {
            get {
                if (__UcDateVM_Insert == null) {
                    __UcDateVM_Insert = new UcDateViewModel() { IsShowDate = true };
                    __UcDateVM_Insert.wDate = System.DateTime.UtcNow.AddHours(8);
                    __UcDateVM_Insert.IsShowDateText = false;
                }
                return __UcDateVM_Insert;
            }
        }


        private UcCompanyViewModel __UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel() { IsShowAllCompany = false, IsShowLocation = false, IsShowCurrCode = false, VisCompText = Visibility.Collapsed };
                }
                return __UcCompanyVM;
            }
        }


        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed };
                    __UcAgentVM.PropertyChanged += __UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }
        void __UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                        Load_Data();

                        if (TransferAgent_Data.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Any()) {
                            TransferAgent_Data.Remove(TransferAgent_Data.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault());
                        }

                        UcCustomerVM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

                        __PageAgentCodeIn = UcAgentVM.wAgentCodeIn;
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

                        UcCustomerVM.wAgentCodeIn = null;

                    }
                    LoadAuth();
                    LoadAgentOverdueMarkerSummaryByAgentCodeIn(UcAgentVM.wAgentCodeIn);
                    //2019-09-11 填寫戶口當戶口為黑名單時需要彈出提示並顯示
                    if (UcAgentVM.wIsEnabled) {
                        var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AGENT", AgentCodeIn = UcAgentVM.wAgentCodeIn } };
                        LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist, true);
                    }
                    //LoadAgentBlackList();

                    LoadProgramCentreAgent(UcAgentVM.wAgentCodeIn);

                    break;
                case "AgentData":
                    if (UcAgentVM.AgentData != null) {
                        IsStoreCard = UcAgentVM.AgentData.wType == "STOREC";
                        IsStoreNegative = UcAgentVM.AgentData.wStoreNegative == 'Y' && UcAgentVM.AgentData.wStoreNegativeAmt < 0;

                        if (UcAgentVM.AgentData.wIsCF_NON_STANDARD == 'Y') {
                            GetRollingApplication_ByAgentCodeIn(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode, __RollingApplicationMainType);
                        }
                    }
                    break;
            }
        }

        //private bool __isInitLoaded = false;//用于判斷是否初始Data， 選了服務類型才Check黑名單
        //public bool isInitLoaded {
        //    set {
        //        if (!__isInitLoaded) {
        //            __isInitLoaded = value;
        //            LoadAgentBlackList();

        //        } else {
        //            __isInitLoaded = value;
        //        }
        //    }
        //}

        //private void LoadAgentBlackList() {
        //    if ((PageActionType == ActionType.INSERT || PageActionType == ActionType.NONE) && __isInitLoaded && (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) && !string.IsNullOrEmpty(FinancialServiceType)) {
        //        LoadBlackListInfoByMatchKey(UcAmountVM_To.wCompNo, "AGENT", UcAgentVM.wAgentCodeIn, "", null, null, null, null);
        //    }
        //}



        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = false, IsPopImage = false, IsDisplayImageRight = false };
                    __ucCustomerVM.PropertyChanged += __ucCustomerVM_PropertyChanged;
                }
                return __ucCustomerVM;
            }
        }
        private void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "CustomerData":
                    if (UcCustomerVM.CustomerData != null) {
                        wCustIDNo = UcCustomerVM.CustomerData.wIDNo;
                    }
                    break;
                case "wRefRID":
                    UcPhotoVM.wRefRID = UcCustomerVM.wRefRID;
                    break;
                case "IsFocusText":
                case "IsPopupList":
                    if (!UcCustomerVM.IsFocusText && !string.IsNullOrWhiteSpace(UcCustomerVM.wCustCName) && !UcCustomerVM.IsPopupList && UcCustomerVM.wIsEnabled) {
                        if (!_bwForCheckBlackList.IsBusy) {
                            _bwForCheckBlackList.RunWorkerAsync();
                        }
                        //LoadBlackListInfoByMatchKey(UcAmountVM_To.wCompNo, "CUST", null, "RollsMary", UcCustomerVM.wCustomerRID, UcCustomerVM.wCustCName, UcCustomerVM.wIDNo, null);
                    }
                    break;

            }
        }

        private void Bw_DoWork(object sender, DoWorkEventArgs e) {
            System.Threading.Thread.Sleep(500);
            if (!UcCustomerVM.IsFocusText && !string.IsNullOrWhiteSpace(UcCustomerVM.wCustCName) && !UcCustomerVM.IsPopupList && UcCustomerVM.wIsEnabled) {
                //2019-09-11 填寫存/提款人當存款人為黑名單時需要彈出提示並顯示
                var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = UcCustomerVM.wCustomerRID, CustName = UcCustomerVM.wCustCName, CustIDNo = UcCustomerVM.wIDNo } };
                LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist, true);
                _CheckedCustomer = UcCustomerVM.wCustCName;
            }
        }

        private UcPhotoViewModel _ucPhotoVM;
        public UcPhotoViewModel UcPhotoVM {
            get {
                if (_ucPhotoVM == null) {
                    _ucPhotoVM = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", 0, FileType.ID.ToString(), false);
                    _ucPhotoVM.borderThickness = 0;
                    _ucPhotoVM.ucPhotoHeight = "120";
                    _ucPhotoVM.ucPhotoWidth = "120";
                    _ucPhotoVM.IsShowDefaultPhoto = true;
                    _ucPhotoVM.wRefRID = null;
                }

                return _ucPhotoVM;
            }
        }

        private UcAmount_DepositTypeViewModel __UcAmount_DepositTypeVM;
        public UcAmount_DepositTypeViewModel UcAmount_DepositTypeVM {
            get {
                if (__UcAmount_DepositTypeVM == null) {
                    __UcAmount_DepositTypeVM = new UcAmount_DepositTypeViewModel() { IsShowWin = true, IsShowDepositType = true };
                    __UcAmount_DepositTypeVM.PropertyChanged += __UcAmount_DepositTypeVM_PropertyChanged;
                }
                return __UcAmount_DepositTypeVM;
            }
        }

        private void __UcAmount_DepositTypeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {

                        Load_Data();

                        Update_TransferAgent_Data_CurrCode();

                        RaisePropertyChanged("txtAvailableAmt10K");
                        RaisePropertyChanged("txtCurrCode");
                        RaisePropertyChanged("txtLocalHoldAmt10K");
                        RaisePropertyChanged("txtOtherHoldAmt10K");
                        RaisePropertyChanged("txtExchange");
                        RaisePropertyChanged("Vis_RtnPenalty");
                        Reset_ExchangeRate();

                        //if (Vis_OverSeaTransfer && !AmountLock) {
                        //    AmountLock = true;
                        //    UcAmountVM.wAmount_Win = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                        //    UcAmountVM.wAmountHKD_CashChip = UcAmountVM_To.wAmountHKD_CashChip / wExchangeFxRate ?? 1;
                        //    UcAmountVM.wAmountHKD_Cheque = UcAmountVM_To.wAmountHKD_Cheque / wExchangeFxRate ?? 1;
                        //    UcAmountVM.wAmountHKD_Commission = UcAmountVM_To.wAmountHKD_Commission / wExchangeFxRate ?? 1;
                        //    UcAmountVM.wAmountHKD_RemittanceTran = UcAmountVM_To.wAmountHKD_RemittanceTran / wExchangeFxRate ?? 1;
                        //    AmountLock = false;
                        //}

                        Gen_Remark();
                    }
                    break;
                case "IsShowWin":
                    UcAmount_DepositTypeVM.wAmount_Win = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_CashChip = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_Cheque = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_Commission = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_RemittanceTran = 0;
                    break;
                case "IsShowDepositType":
                    UcAmount_DepositTypeVM.wAmount_Win = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_CashChip = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_Cheque = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_Commission = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_RemittanceTran = 0;
                    break;
                case "IsShowStore":
                    UcAmount_DepositTypeVM.wAmount = 0;
                    break;
                case "wAmount_Win":
                    if (Vis_OverSeaTransfer && !AmountLock) {
                        AmountLock = true;
                        if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmount_Win > 0) {
                            //要先以日RATE 扣除罰息再用月RATE 計算
                            decimal tmpAmount = UcAmountVM.wAmount_Win - (UcAmountVM_To_Penalty.wAmount_Win / wPen_ExchangeFxRate ?? 1);
                            tmpAmount = Math.Round(tmpAmount) * wExchangeFxRate ?? 1;
                            UcAmountVM_To.wAmount_Win = tmpAmount;
                        } else {
                            UcAmountVM_To.wAmount_Win = UcAmountVM.wAmount_Win * wExchangeFxRate ?? 1;
                        }
                        AmountLock = false;
                    }
                    Gen_Remark();
                    break;
                case "wAmount_CashChip":
                    //if (Vis_OverSeaTransfer && !AmountLock) {
                    //    AmountLock = true;
                    //    if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmountHKD_CashChip > 0) {
                    //        //要先以日RATE 扣除罰息再用月RATE 計算
                    //        decimal tmpAmount = UcAmountVM.wAmountHKD_CashChip - (UcAmountVM_To_Penalty.wAmountHKD_CashChip / wPen_ExchangeFxRate ?? 1);
                    //        tmpAmount = Math.Round(tmpAmount) * wExchangeFxRate ?? 1;
                    //        UcAmountVM_To.wAmountHKD_CashChip = tmpAmount;
                    //    } else {
                    //        UcAmountVM_To.wAmountHKD_CashChip = UcAmountVM.wAmountHKD_CashChip * wExchangeFxRate ?? 1;
                    //    }
                    //    AmountLock = false;
                    //}
                    Gen_Remark();
                    break;
                case "wAmount_Cheque":
                    //if (Vis_OverSeaTransfer && !AmountLock) {
                    //    AmountLock = true;
                    //    if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmountHKD_Cheque > 0) {
                    //        //要先以日RATE 扣除罰息再用月RATE 計算
                    //        decimal tmpAmount = UcAmountVM.wAmountHKD_Cheque - (UcAmountVM_To_Penalty.wAmountHKD_Cheque / wPen_ExchangeFxRate ?? 1);
                    //        tmpAmount = Math.Round(tmpAmount) * wExchangeFxRate ?? 1;
                    //        UcAmountVM_To.wAmountHKD_Cheque = tmpAmount;
                    //    } else {
                    //        UcAmountVM_To.wAmountHKD_Cheque = UcAmountVM.wAmountHKD_Cheque * wExchangeFxRate ?? 1;
                    //    }
                    //    AmountLock = false;
                    //}
                    Gen_Remark();
                    break;
                case "wAmount_RemittanceTran":
                    //if (Vis_OverSeaTransfer && !AmountLock) {
                    //    AmountLock = true;
                    //    if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmountHKD_RemittanceTran > 0) {
                    //        //要先以日RATE 扣除罰息再用月RATE 計算
                    //        decimal tmpAmount = UcAmountVM.wAmountHKD_RemittanceTran - (UcAmountVM_To_Penalty.wAmountHKD_RemittanceTran / wPen_ExchangeFxRate ?? 1);
                    //        tmpAmount = Math.Round(tmpAmount) * wExchangeFxRate ?? 1;
                    //        UcAmountVM_To.wAmountHKD_RemittanceTran = tmpAmount;
                    //    } else {
                    //        UcAmountVM_To.wAmountHKD_RemittanceTran = UcAmountVM.wAmountHKD_RemittanceTran * wExchangeFxRate ?? 1;
                    //    }
                    //    AmountLock = false;
                    //}
                    Gen_Remark();
                    break;
                case "wAmount_Commission":
                    //if (Vis_OverSeaTransfer && !AmountLock) {
                    //    AmountLock = true;
                    //    if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmountHKD_Commission > 0) {
                    //        //要先以日RATE 扣除罰息再用月RATE 計算
                    //        decimal tmpAmount = UcAmountVM.wAmountHKD_RemittanceTran - (UcAmountVM_To_Penalty.wAmountHKD_Commission / wPen_ExchangeFxRate ?? 1);
                    //        tmpAmount = Math.Round(tmpAmount) * wExchangeFxRate ?? 1;
                    //        UcAmountVM_To.wAmountHKD_Commission = tmpAmount;
                    //    } else {
                    //        UcAmountVM_To.wAmountHKD_Commission = UcAmountVM.wAmountHKD_Commission * wExchangeFxRate ?? 1;
                    //    }
                    //    AmountLock = false;
                    //}
                    Gen_Remark();
                    break;
                case "wAmount":
                    Gen_Remark();
                    break;

            }
        }



        private UcAmountViewModel __UcAmountVM;
        public UcAmountViewModel UcAmountVM {
            get {
                if (__UcAmountVM == null) {
                    __UcAmountVM = new UcAmountViewModel() { IsShowWin = true, IsCNameWithCurrCode = true };
                    __UcAmountVM.PropertyChanged += __UcAmountVM_PropertyChanged;
                }
                return __UcAmountVM;
            }
        }
        private void __UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {

                        Load_Data();

                        Update_TransferAgent_Data_CurrCode();

                        RaisePropertyChanged("txtAvailableAmt10K");
                        RaisePropertyChanged("txtCurrCode");
                        RaisePropertyChanged("txtLocalHoldAmt10K");
                        RaisePropertyChanged("txtOtherHoldAmt10K");
                        RaisePropertyChanged("txtExchange");
                        RaisePropertyChanged("Vis_RtnPenalty");
                        Reset_ExchangeRate();

                        if (Vis_OverSeaTransfer && !AmountLock) {
                            AmountLock = true;
                            UcAmountVM.wAmount_Win = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                            AmountLock = false;
                        }

                        if (UcAgentVM.AgentData != null && UcAgentVM.AgentData.wIsCF_NON_STANDARD == 'Y') {
                            GetRollingApplication_ByAgentCodeIn(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode, __RollingApplicationMainType);
                        }

                        Gen_Remark();
                    }
                    break;
                case "IsShowWin":
                    UcAmountVM.wAmount_Win = 0;

                    break;
                case "IsShowDepositType":
                    UcAmountVM.wAmount_Win = 0;

                    break;
                case "IsShowStore":
                    UcAmountVM.wAmount = 0;
                    break;
                case "wAmount_Win":
                    if (Vis_OverSeaTransfer && !AmountLock) {
                        AmountLock = true;
                        if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmount_Win > 0) {
                            //要先以日RATE 扣除罰息再用月RATE 計算
                            decimal tmpAmount = UcAmountVM.wAmount_Win - (UcAmountVM_To_Penalty.wAmount_Win / wPen_ExchangeFxRate ?? 1);
                            tmpAmount = Math.Round(tmpAmount) * wExchangeFxRate ?? 1;
                            UcAmountVM_To.wAmount_Win = tmpAmount;
                        } else {
                            UcAmountVM_To.wAmount_Win = UcAmountVM.wAmount_Win * wExchangeFxRate ?? 1;
                        }
                        AmountLock = false;
                    }
                    Gen_Remark();
                    break;
                case "wAmount":
                    Gen_Remark();
                    break;

            }
        }


        private UcAmountViewModel __UcAmountVM_To;
        public UcAmountViewModel UcAmountVM_To {
            get {
                if (__UcAmountVM_To == null) {
                    __UcAmountVM_To = new UcAmountViewModel() { VisCompNo = true, IsShowStore = false, IsShowWin = true, IsCNameWithCurrCode = true };
                    __UcAmountVM_To.wTxtAmount_Win = Lang.typeChipTran_CR + Lang.global_txtAmount;
                    __UcAmountVM_To.PropertyChanged += __UcAmountVM_To_PropertyChanged;
                }
                return __UcAmountVM_To;
            }
        }
        private void __UcAmountVM_To_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                case "wLocationGrp":
                //case "wCompNo":
                case "wCageCodeIn":

                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                        Load_Data();

                        Update_TransferAgent_Data_CurrCode();

                        RaisePropertyChanged("txtExchange");
                        Reset_ExchangeRate();

                        //Reset 
                        if (e.PropertyName != "wCageCodeIn") {
                            UcAmountVM_To.wAmount_Win = 0;
                        }

                        //Recal when change currcode or location
                        if (FinancialServiceType == "TRANSFER") {
                            Cal_TotalTransfer();
                        }

                        Gen_Remark();

                        if (e.PropertyName == "wCurrCode" && Vis_OverSeaTransfer) {
                            Reset_UcAmountVm_SepcialCurr();
                        }

                        //Penalty----------------------------------------------
                        if (e.PropertyName == "wLocationGrp") {
                            UcAmountVM_To_Penalty.wLocationGrp = UcAmountVM_To.wLocationGrp;
                        }
                        if (e.PropertyName == "wCageCodeIn") {
                            UcAmountVM_To_Penalty.wCageCodeIn = UcAmountVM_To.wCageCodeIn;
                        }
                        if (e.PropertyName == "wCurrCode") {
                            UcAmountVM_To_Penalty.wCurrCode = UcAmountVM_To.wCurrCode;
                        }
                        //----------------------------------------------------
                    }



                    break;
                case "wAmount_Win":
                    if (Vis_RtnPenalty) {
                        try {
                            if (!AmountLock && UcAmountVM_To.wAmount_Win > 0) {
                                AmountLock = true;
                                if (UcAmountVM_To_Penalty.wAmount_Win > 0) {
                                    UcAmountVM.wAmount_Win = (UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1) + (UcAmountVM_To_Penalty.wAmount_Win / wPen_ExchangeFxRate ?? 1);
                                } else {
                                    UcAmountVM.wAmount_Win = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                                }
                                AmountLock = false;
                            } else if (!AmountLock && UcAmountVM_To.wAmount_Win == 0) {
                                AmountLock = true;
                                if (UcAmountVM_To_Penalty.wAmount_Win > 0) {
                                    UcAmountVM.wAmount_Win = UcAmountVM_To_Penalty.wAmount_Win / wPen_ExchangeFxRate ?? 1;
                                } else {
                                    UcAmountVM.wAmount_Win = 0;
                                }
                                AmountLock = false;
                            }
                        } catch (Exception ex) {

                            AmountLock = false;
                        }

                    } else {
                        try {
                            if (!AmountLock && UcAmountVM_To.wAmount_Win > 0) {
                                AmountLock = true;
                                //UcAmountVM.wAmount_Win = Math.Ceiling(UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1);
                                UcAmountVM.wAmount_Win = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                                AmountLock = false;
                            } else if (!AmountLock && UcAmountVM_To.wAmount_Win == 0) {
                                AmountLock = true;
                                UcAmountVM.wAmount_Win = 0;
                                AmountLock = false;
                            }
                        } catch (Exception ex) {
                            AmountLock = false;
                        }
                    }
                    Gen_Remark();
                    break;
                case "wAmount":
                    Gen_Remark();
                    break;
            }
        }


        //Penalty
        private UcAmountViewModel __UcAmountVM_To_Penalty;
        public UcAmountViewModel UcAmountVM_To_Penalty {
            get {
                if (__UcAmountVM_To_Penalty == null) {
                    __UcAmountVM_To_Penalty = new UcAmountViewModel() { VisCompNo = false, IsShowStore = false, IsShowWin = true, IsEnabledwCurrCode = false, IsShowAllCurrAva = true, IsCNameWithCurrCode = true };
                    __UcAmountVM_To_Penalty.wTxtAmount_Win = Lang.typeChipTran_CR + Lang.global_txtAmount;
                    __UcAmountVM_To_Penalty.PropertyChanged += __UcAmountVM_To_Penalty_PropertyChanged;
                }
                return __UcAmountVM_To_Penalty;
            }
        }
        private void __UcAmountVM_To_Penalty_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAmount_Win":
                    if (Vis_RtnPenalty) {
                        if (!AmountLock && UcAmountVM_To_Penalty.wAmount_Win > 0) {
                            AmountLock = true;
                            if (UcAmountVM_To.wAmount_Win == 0) {
                                UcAmountVM.wAmount_Win = UcAmountVM_To_Penalty.wAmount_Win / wPen_ExchangeFxRate ?? 1;
                            } else {
                                UcAmountVM.wAmount_Win = (UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1) + (UcAmountVM_To_Penalty.wAmount_Win / wPen_ExchangeFxRate ?? 1);
                            }
                            AmountLock = false;
                        } else if (!AmountLock && UcAmountVM_To_Penalty.wAmount_Win == 0) {
                            AmountLock = true;
                            if (UcAmountVM_To.wAmount_Win == 0) {
                                UcAmountVM.wAmount_Win = 0;
                            } else {
                                UcAmountVM.wAmount_Win = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                            }
                            AmountLock = false;
                        }
                        Gen_Remark();
                    }
                    break;
            }
        }


        private UcAgentViewModel __UcAgentVM_Freeze;
        public UcAgentViewModel UcAgentVM_Freeze {
            get {
                if (__UcAgentVM_Freeze == null) {
                    __UcAgentVM_Freeze = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed };
                    __UcAgentVM_Freeze.PropertyChanged += __UcAgentVM_Freeze_PropertyChanged;
                }
                return __UcAgentVM_Freeze;
            }
        }
        void __UcAgentVM_Freeze_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (!string.IsNullOrEmpty(UcAgentVM_Freeze.wAgentCodeIn)) {
                        Load_IOU_AllowFreeze(UcAgentVM_Freeze.wAgentCodeIn, wCurrCode_forOS, 'N');
                    } else {
                        Load_IOU_AllowFreeze(UcAgentVM.wAgentCodeIn, wCurrCode_forOS, 'Y');
                    }
                    break;
            }
        }


        #endregion

        #region Binding

        private string __wRollingBatchGuid;
        public string wRollingBatchGuid { get { return __wRollingBatchGuid; } set { Set(() => wRollingBatchGuid, ref __wRollingBatchGuid, value); } }

        private string __wRollingCentreRefNo;
        public string wRollingCentreRefNo { get { return __wRollingCentreRefNo; } set { Set(() => wRollingCentreRefNo, ref __wRollingCentreRefNo, value); } }

        private string __wRollingCentrePlayType;
        public string wRollingCentrePlayType { get { return __wRollingCentrePlayType; } set { Set(() => wRollingCentrePlayType, ref __wRollingCentrePlayType, value); } }

        private string __wRollingAgentCodeIn;
        public string wRollingAgentCodeIn { get { return __wRollingAgentCodeIn; } set { Set(() => wRollingAgentCodeIn, ref __wRollingAgentCodeIn, value); } }

        private long __wRequestRID;
        public long wRequestRID { get { return __wRequestRID; } set { Set(() => wRequestRID, ref __wRequestRID, value); } }

        private TransferRollingModel __RollingDtl;
        public TransferRollingModel RollingDtl { get { return __RollingDtl; } set { Set(() => RollingDtl, ref __RollingDtl, value); } }

        private RequestModel __RequestDtl;
        public RequestModel RequestDtl { get { return __RequestDtl; } set { Set(() => RequestDtl, ref __RequestDtl, value); } }

        private string __isEasyBetNewFlow;
        public string IsEastBetNewFlow { get { return __isEasyBetNewFlow; } set { Set(() => IsEastBetNewFlow, ref __isEasyBetNewFlow, value); } }
        //================================================================================

        //服務",Lang.global_txtTypeCode,"
        private string __FinancialServiceType = "WITHDRAWAL";
        public string FinancialServiceType {
            get { return __FinancialServiceType; }
            set {
                //_isFromNullToHasValue 用于Check 黑名單
                bool _isFromNullToHasValue = ((__FinancialServiceType == null) && value != null) ? true : false;
                Set(() => FinancialServiceType, ref __FinancialServiceType, value);

                if (value != null) {

                    RaisePropertyChanged("FinancialTranTypeLst");
                    //Set Default
                    FinancialTranType = __DisplayModel.wTranType.FirstOrDefault();

                    switch (FinancialServiceType) {
                        case "WITHDRAWAL":
                        case "TRANSFER":
                            ChipType_Label = Lang.txtBChipWithDrawalType;
                            Load_TransferAgent();
                            break;
                        default:
                            ChipType_Label = Lang.txtBChipStoreType;
                            break;
                    }


                    RaisePropertyChanged("IsAutoAdjust");
                    RaisePropertyChanged("Vis_Transfer");
                    RaisePropertyChanged("Vis_WithStore");
                    RaisePropertyChanged("Vis_IsInterest");
                    RaisePropertyChanged("Vis_APPRefNo");
                    SetRollingApplicationMainType();
                    

                    UcAmountVM.wAmount = 0;
                    UcAmountVM.wAmount_Win = 0;

                    //UcAmount_DepositTypeVM
                    UcAmount_DepositTypeVM.wAmount = 0;
                    UcAmount_DepositTypeVM.wAmount_Win = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_CashChip = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_Cheque = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_Commission = 0;
                    UcAmount_DepositTypeVM.wAmountHKD_RemittanceTran = 0;

                    Reset_Detail_data();

                }
                RaisePropertyChanged("Vis_Centre");
                //如果是null轉爲顯示， 則開始Check黑名單
                if (_isFromNullToHasValue && (PageActionType == ActionType.INSERT || PageActionType == ActionType.NONE) && !string.IsNullOrWhiteSpace(UcAgentVM.wAgentCodeIn)) {
                    var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AGENT", AgentCodeIn = UcAgentVM.wAgentCodeIn } };
                    LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist, true);
                }
            }
        }

        public List<Option> FinancialServiceTypeLst {
            get {
                List<Option> _Rtn = Share.Global.OptionLst.Financial.FinancialServiceTypeLst.Options;

                foreach (var item in _Rtn) {
                    if (!__DisplayModel.wServiceType.Contains(item.Key)) {
                        item.IsEnabled = false;
                    }

                    if (__DisplayType == FinancialDisplayType.REQUEST && item.Key != RequestDtl.TranType) {
                        item.IsEnabled = false;
                    }
                }

                return _Rtn;
            }
        }

        //資金流
        private string __FinancialTranType = "CHIPB";
        public string FinancialTranType {
            get { return __FinancialTranType; }
            set {
                Set(() => FinancialTranType, ref __FinancialTranType, value);

                RaisePropertyChanged("FinancialActionTypeLst");
                RaisePropertyChanged("Vis_AgentChipsByCage");

                //Set Default Value
                var _query = from q in FinancialTypeComboLst.Options
                             where q.wServiceType == FinancialServiceType && q.wTranType == FinancialTranType
                             select new { wActionDefault = q.wActionDefault };

                FinancialActionType = _query.FirstOrDefault().wActionDefault;

                RaisePropertyChanged("Vis_FinancialActionType");
                RaisePropertyChanged("Vis_AreaType");
                RaisePropertyChanged("Vis_IsInterest");
                SetRollingApplicationMainType();

                Reset_Detail_data();

                FilterText = "";

                LoadAgentOverdueMarkerSummaryByAgentCodeIn(UcAgentVM.wAgentCodeIn);
            }
        }

        public List<Option> FinancialTranTypeLst {
            get {

                List<Option> _Rtn = Share.Global.OptionLst.Financial.FinancialTranTypeLst.Options;

                foreach (var item in _Rtn) {
                    if (!__DisplayModel.wTranType.Contains(item.Key)) {
                        item.IsEnabled = false;
                    } else if (!FinancialTypeComboLst.Options.Where(q => q.wServiceType == FinancialServiceType && q.wTranType == item.Key).Any()) {
                        item.IsEnabled = false;
                    } else if (__DisplayType == FinancialDisplayType.ALL && FinancialServiceType == "DEPOSIT" && new string[] { "MTHINTEREST", "CAPITAL", "FREEZE" }.Contains(item.Key)) {
                        item.IsEnabled = false;
                    } else if (__DisplayType == FinancialDisplayType.REQUEST && item.Key != RequestDtl.CashFlow) {
                        item.IsEnabled = false;
                    }
                }

                return _Rtn;
            }
        }


        //動作
        private string __FinancialActionType = "CASH";
        public string FinancialActionType {
            get { return __FinancialActionType; }
            set {
                Set(() => FinancialActionType, ref __FinancialActionType, value);

                RaisePropertyChanged("AreaTypeLst");
                SetRollingApplicationMainType();

                //Set Default Value
                if (!Vis_AreaType) {
                    AreaType = "L";
                }

                Raise_Vis_Detail();

                Reset_Detail_To_data();

                FilterText_AC = "";
                FilterText_RefNo = "";

            }
        }

        public List<Option> FinancialActionTypeLst {
            get {

                List<Option> _Rtn = Share.Global.OptionLst.Financial.FinancialActionTypeLst.Options;

                foreach (var item in _Rtn) {
                    if (!FinancialTypeComboLst.Options.Where(q => q.wServiceType == FinancialServiceType && q.wTranType == FinancialTranType && q.wActionType == item.Key).Any()) {
                        item.IsEnabled = false;
                    }

                    if (__DisplayType == FinancialDisplayType.ROLLING && item.Key != "CASH") {
                        item.IsEnabled = false;
                    }

                    if (__DisplayType == FinancialDisplayType.REQUEST && item.Key != RequestDtl.Action) {
                        item.IsEnabled = false;
                    }
                }

                return _Rtn;
            }
        }


        //地區 L | O  本區 | 跨區
        private string __AreaType = "L";
        public string AreaType {
            get { return __AreaType; }
            set {
                Set(() => AreaType, ref __AreaType, value);

                RaisePropertyChanged("ChipStoreTypeLst");
                RaisePropertyChanged("RepaymentTypeLst");

                //Reload Data
                if (AreaType != null) {
                    Load_Data();
                }

                IsShowUCAmtDepositType = false;

                //Store Type
                switch (FinancialTranType) {
                    case "CHIPB":
                        ChipStoreType = AreaType == "L" ? "STORE_C" : "WIN";
                        break;
                    case "CHIPI":
                        ChipStoreType = "STORE_M";
                        break;
                    default:
                        ChipStoreType = "";
                        break;
                }

                //Repayment Type
                switch (FinancialActionType) {
                    case "REPAYMENT":
                        RepaymentType = "C";
                        if (FinancialTranType == "CHIPI") {
                            RepaymentType = "R";
                        }
                        break;
                    default:
                        RepaymentType = "";
                        break;
                }

                //ChipRtnRateType
                if (AreaType == "L" && ChipRtnRateType != "D") {
                    ChipRtnRateType = "D";
                }

                // Sotre OR WIN 
                if (FinancialServiceType == "DEPOSIT" && FinancialTranType == "CHIPB") {


                    //UcAmountVM.IsShowStore = true;
                    //UcAmountVM.IsShowWin = true;

                    IsShowUCAmtDepositType = true;
                    UcAmount_DepositTypeVM.IsShowStore = true;
                    UcAmount_DepositTypeVM.IsShowWin = true;
                    UcAmount_DepositTypeVM.IsShowDepositType = true;

                } else if ((FinancialTranType == "CHIPB" && AreaType == "O") || (FinancialTranType == "IOUSTORE")) {
                    UcAmountVM.IsShowStore = false;
                    UcAmountVM.IsShowWin = true;
                } else {
                    UcAmountVM.IsShowStore = true;
                    UcAmountVM.IsShowWin = false;
                }

                //OverSea Currency
                if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "CHIPB" && AreaType == "O") {
                    UcAmountVM_To.wLocationGrp = LoginInfo.wCompLocationGrp;
                    //UcAmountVM_To.wCompNo = LoginInfo.wCompNo;
                    UcAmountVM_To.wCageCodeIn = LoginInfo.wCageCodeIn;
                    UcAmountVM_To.VisCompNo = false;
                    UcAmountVM_To.VisLocationGrp = !(FinancialActionType == "CASH");

                    Reset_UcAmountVm_SepcialCurr();

                } else if (FinancialServiceType == "TRANSFER" && FinancialTranType == "CHIPB" && AreaType == "O") {
                    UcAmountVM.IsShowAllCurrAva = true;

                    UcAmountVM_To.wLocationGrp = LoginInfo.wCompLocationGrp;
                    //UcAmountVM_To.wCompNo = LoginInfo.wCompNo;
                    //UcAmountVM_To.wCageCodeIn = LoginInfo.wCageCodeIn;
                    UcAmountVM_To.VisCompNo = false;
                    UcAmountVM_To.VisLocationGrp = true;

                } else if (new string[] { "DEPOSIT", "WITHDRAWAL" }.Contains(FinancialServiceType) && FinancialTranType == "HOLD") {
                    UcAmountVM.IsShowAllCurrAva = true;

                } else {
                    UcAmountVM.IsShowAllCurrAva = false;
                    //UcAmountVM.wCompNo = LoginInfo.wCompNo;
                    UcAmountVM.wCageCodeIn = LoginInfo.wCageCodeIn;
                }

                //if rolling call Transfer centre lock Currcode
                if (((FinancialCentreModel)ParamIn).bFunctionCd == ViewModelCode.ROLLCENTERDTL || ((FinancialCentreModel)ParamIn).bFunctionCd == ViewModelCode.PITREQUESTLST
                    || new string[] { "BPlay", "SCMv3_BPlay", "TelebetB" }.Contains(((FinancialCentreModel)ParamIn).bFlowCd)) {
                    if (AreaType == "L") {
                        UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode ?? "";
                        UcAmountVM.IsEnabledwCurrCode = false;
                        UcAmountVM_To.IsEnabledwCurrCode = false;
                    } else {
                        UcAmountVM_To.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode ?? "";
                        UcAmountVM.IsEnabledwCurrCode = true;
                        UcAmountVM_To.IsEnabledwCurrCode = false;
                    }
                }

                //2019-05-24 poker出碼跨區時default金額
                if (ParamIn.bFunctionCd == "POKERCENTREDTL" || ParamIn.bFunctionCd == "POKERAGENTROLLLST") {
                    //2019-05-24 貨幣不能編輯             
                    if (AreaType == "L") {
                        UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                        UcAmountVM.IsEnabledwCurrCode = false;
                        UcAmountVM_To.IsEnabledwCurrCode = false;
                        UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;

                    } else {
                        UcAmountVM_To.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                        UcAmountVM.IsEnabledwCurrCode = true;
                        UcAmountVM_To.IsEnabledwCurrCode = false;
                        UcAmountVM.wAmount_Win = ((FinancialCentreModel)ParamIn).wAmount;

                    }
                }

                Reset_ExchangeRate();

                AmountLock = true;
                UcAmountVM_To.wAmount_Win = UcAmountVM.wAmount_Win * wExchangeFxRate ?? 1;
                AmountLock = false;

                Gen_Remark();

                if (Vis_Transfer) {
                    Cal_TotalTransfer();
                }

                if (value == "L") {
                    //同館不能自己轉自己..
                    if (TransferAgent_Data.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Any()) {
                        TransferAgent_Data.Remove(TransferAgent_Data.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault());
                    }
                }

                RaisePropertyChanged("Vis_OverSeaTransfer");
                RaisePropertyChanged("IsAutoAdjust");
                RaisePropertyChanged("txtExchangeRemark");


                RaisePropertyChanged("UcAmountFm_Row");
                RaisePropertyChanged("UcAmountTo_Row");

                RaisePropertyChanged("Vis_ChipRtnRateType");
                RaisePropertyChanged("Vis_WithStore");
            }
        }

        public List<Option> AreaTypeLst {
            get {
                List<Option> _Rtn = new List<Option>();

                _Rtn.Add(new Option() { Key = "L", Title = Lang.txtLocal });
                _Rtn.Add(new Option() {
                    Key = "O",
                    Title = Lang.txtOverSea,
                    IsEnabled =
                    (FinancialServiceType == "TRANSFER"
                    || (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "CHIPB" && FinancialActionType == "REPAYMENT")
                    || (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "CHIPB" && FinancialActionType == "CASH")
                    || (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "CHIPB" && FinancialActionType == "FREEZE"))
                });

                return _Rtn;
            }
        }

        //====================================================================

        //存款",Lang.global_txtTypeCode,"
        private string __ChipStoreType = "STORE_C";
        public string ChipStoreType {
            get { return __ChipStoreType; }
            set {
                Set(() => ChipStoreType, ref __ChipStoreType, value);
            }
        }

        public List<Option> ChipStoreTypeLst {
            get {
                List<Option> _Rtn = null;

                if (FinancialTranType == "CHIPB") {
                    _Rtn = Share.Global.OptionLst.ChipStoreTypeLst.Options_B;

                    if (AreaType == "O") {
                        foreach (var item in _Rtn.Where(q => q.Key == "STORE_C")) {
                            item.IsEnabled = false;
                        }
                    }
                }

                if (FinancialTranType == "CHIPI") {
                    _Rtn = Share.Global.OptionLst.ChipStoreTypeLst.Options_I;
                }

                return _Rtn;
            }
        }


        //還款",Lang.global_txtTypeCode,"
        private string __RepaymentType = "C";
        public string RepaymentType {
            get { return __RepaymentType; }
            set {
                Set(() => RepaymentType, ref __RepaymentType, value);
            }
        }

        public List<Option> RepaymentTypeLst {
            get {
                List<Option> _Rtn = Share.Global.OptionLst.ChipStoreTypeLst.Options_O_REPAYMENT;


                if (FinancialTranType == "CHIPB") {
                    _Rtn = Share.Global.OptionLst.ChipStoreTypeLst.Options_B_REPAYMENT;

                    //if (AreaType == "O") {
                    //    foreach (var item in _Rtn.Where(q => q.Key == "C")) {
                    //        item.IsEnabled = false;
                    //    }
                    //}
                }

                if (FinancialTranType == "CHIPI") {
                    _Rtn = Share.Global.OptionLst.ChipStoreTypeLst.Options_I_REPAYMENT;
                }

                return _Rtn;
            }
        }


        //還款對像
        private string __ChipRtnPType = "N";
        public string ChipRtnPType {
            get { return __ChipRtnPType; }
            set {
                Set(() => ChipRtnPType, ref __ChipRtnPType, value);

                if (ChipRtnPType != "O") {
                    UcAgentVM_Repayment.wAgentCodeIn = null;
                    UcAgentVM_Repayment.Reset();
                } else {
                    Repayment_Full_Data = null;
                    Repayment_Data = null;
                }

                RaisePropertyChanged("Vis_UcAgentVM_Repayment");
                Load_Data();
            }
        }

        public List<Option> ChipRtnPTypeList {
            get {
                List<Option> _rtn = new List<Option>();
                _rtn.Add(new Option() { Key = "N", Title = Lang.txtOwn });
                _rtn.Add(new Option() { Key = "Y", Title = Lang.txtUnderAgent });
                _rtn.Add(new Option() { Key = "O", Title = Lang.global_txtAuOther });
               
                return _rtn;
            }
        }

        //================================================================================

        private string wLocationGrp_forOS { get { return Vis_OverSeaTransfer ? UcAmountVM_To.wLocationGrp : LoginInfo.wCompLocationGrp; } }

        private string wCurrCode_forOS { get { return Vis_OverSeaTransfer ? UcAmountVM_To.wCurrCode : UcAmountVM.wCurrCode; } }

        //================================================================================


        public int UcAmountFm_Row {
            get { return FinancialServiceType == "WITHDRAWAL" && AreaType == "O" ? 22 : 16; }
        }

        public int UcAmountTo_Row {
            get { return FinancialServiceType == "WITHDRAWAL" && AreaType == "O" ? 16 : 22; }
        }

        //================================================================================

        public string txtDetailHeader {
            get {
                if (Vis_AgentChipsByCage) {
                    return Lang.txt_ChipBCageBalance;
                }
                if (Vis_AgentChipI) {
                    return Lang.txt_ChipIData;
                }
                if (Vis_IOURefNo) {
                    return Lang.txt_IOUData;
                }
                if (Vis_MthInterest_Detail) {
                    return Lang.txt_MthInterestData;
                }
                if (Vis_Store_Detail) {
                    return Lang.txt_CapitalData;
                }
                if (Vis_Freeze_Detail) {
                    return Lang.txt_FreezeData;
                }
                if (Vis_Hold_Detail) {
                    return Lang.txt_HoldData;
                }
                if (Vis_IOUStore_Detail) {
                    return Lang.global_txtIOUStore;
                }
                if (Vis_GroupM_Detail) {
                    return Lang.txt_GROUPMData;
                }

                return "";
            }
        }

        public string txtAvailableAmt10K {
            get {
                return string.Concat(UcAmountVM.wCurrCodeCName, " ", Lang.wAvailableAmt10K);
            }
        }

        public string txtCurrCode {
            get {
                return string.Concat(UcAmountVM.wCurrCodeCName);
            }
        }

        public string txtLocalHoldAmt10K {
            get {
                return string.Concat(UcAmountVM.wCurrCodeCName, " ", Lang.global_txtHoldChipAmt, "(", Lang.tenk, ")");
            }
        }

        public string txtOtherHoldAmt10K {
            get {
                return string.Concat(Lang.txtOther, Lang.wCurrCode, Lang.txtExchangeSimple, " ", UcAmountVM.wCurrCodeCName, " ", Lang.global_txtHoldChipAmt, "(", Lang.tenk, ")");
            }
        }

        private string __ChipType_Label = Lang.txtBChipStoreType;
        public string ChipType_Label {
            get { return __ChipType_Label; }
            set { Set(() => ChipType_Label, ref __ChipType_Label, value); }
        }




        private string __wRemark = "";
        public string wRemark { get { return __wRemark; } set { Set(() => wRemark, ref __wRemark, value); } }

        private string __wSysRemark = "";
        public string wSysRemark { get { return __wSysRemark; } set { Set(() => wSysRemark, ref __wSysRemark, value); } }

        private bool __NotIncludeSysRemark = true;
        public bool NotIncludeSysRemark { get { return __NotIncludeSysRemark; } set { Set(() => NotIncludeSysRemark, ref __NotIncludeSysRemark, value); } }

        private string __wSysRemark_Org = "";
        public string wSysRemark_Org { get { return __wSysRemark_Org; } set { Set(() => wSysRemark_Org, ref __wSysRemark_Org, value); } }


        public string wChipIRemark { get { return ChipTran_I_Data_Item == null ? "" : ChipTran_I_Data_Item.wRemark; } }

        private string __wChipIIOURefNo = "";
        public string wChipIIOURefNo { get { return __wChipIIOURefNo; } set { Set(() => wChipIIOURefNo, ref __wChipIIOURefNo, value); } }

        /// <summary>
        /// add Counter need to check
        /// </summary>
        private string __ChipHideColumns = "";
        public string ChipHideColumns { get { return __ChipHideColumns; } set { Set(() => ChipHideColumns, ref __ChipHideColumns, value); } }


        private string __FilterText = "";
        public string FilterText {
            get { return __FilterText; }
            set {
                Set(() => FilterText, ref __FilterText, value);
                Search_View();
            }
        }


        private string __FilterText_RefNo = "";
        public string FilterText_RefNo {
            get { return __FilterText_RefNo; }
            set {
                Set(() => FilterText_RefNo, ref __FilterText_RefNo, value);
                Search_View_Repayment();
                Search_View_AllowFreeze();
            }
        }


        private string __FilterText_AC = "";
        public string FilterText_AC {
            get { return __FilterText_AC; }
            set {
                Set(() => FilterText_AC, ref __FilterText_AC, value);
                Search_View_Repayment();
                Search_View_AllowFreeze();
            }
        }

        public string txtExchangeRemark {
            get {
                if (FinancialServiceType == "TRANSFER") {
                    return Lang.txtTransferRemark;
                } else {
                    return Lang.txtCurrCodeExchangeRemark;
                }
            }
        }

        private long? __wProgramCentreRID;
        public long? wProgramCentreRID { get { return __wProgramCentreRID; } set { Set(() => wProgramCentreRID, ref __wProgramCentreRID, value); } }

        private long? __wCashOutAuthRid;
        public long? wCashOutAuthRid { get { return __wCashOutAuthRid; } set { Set(() => wCashOutAuthRid, ref __wCashOutAuthRid, value); } }

        private ObservableCollection<GetAgentChipsByCageResult> __AgentChipsByCage_Full_Data;
        public ObservableCollection<GetAgentChipsByCageResult> AgentChipsByCage_Full_Data {
            get { return __AgentChipsByCage_Full_Data; }
            set {
                Set(() => AgentChipsByCage_Full_Data, ref __AgentChipsByCage_Full_Data, value);
                RaisePropertyChanged("wTotalWithDraw");
            }
        }

        private GetAgentChipsByCageResult __AgentChipsByCage_Data_Item;
        public GetAgentChipsByCageResult AgentChipsByCage_Data_Item {
            get { return __AgentChipsByCage_Data_Item; }
            set { Set(() => AgentChipsByCage_Data_Item, ref __AgentChipsByCage_Data_Item, value); }
        }

        private ObservableCollection<GetAgentChipsByCageResult> __AgentChipsByCage_Data;
        public ObservableCollection<GetAgentChipsByCageResult> AgentChipsByCage_Data {
            get { return __AgentChipsByCage_Data; }
            set {
                Set(() => AgentChipsByCage_Data, ref __AgentChipsByCage_Data, value);

                if (__AgentChipsByCage_Data != null) {
                    __GroupingAgentChipsByCage_Data = (CollectionView)CollectionViewSource.GetDefaultView(__AgentChipsByCage_Data);
                    PropertyGroupDescription groupDescription = new PropertyGroupDescription("wAgentCodeIn");
                    __GroupingAgentChipsByCage_Data.GroupDescriptions.Add(groupDescription);
                }

                RaisePropertyChanged("wStoreNegativeAmt");
                //RaisePropertyChanged("wHoldAmt");
                RaisePropertyChanged("wTotalStore");
                RaisePropertyChanged("wTotalAmount_Store");
                RaisePropertyChanged("wTotalAmount_Win");
                RaisePropertyChanged("wAvailableAmt");
            }
        }


        private GetChipIIOURefNo_ByAgentResult _wIOURefNo;
        public GetChipIIOURefNo_ByAgentResult wIOURefNo {
            get { return _wIOURefNo; }
            set {
                Set(() => wIOURefNo, ref _wIOURefNo, value);

                //if (_wIOURefNo != null) {
                //    // Auto Fill Amount
                //    UcAmountVM.wAmount = wIOURefNo.wAmount ?? 0;
                //} else {
                //    UcAmountVM.wAmount = 0;
                //}

                //Gen_Remark();
            }
        }

        private ObservableCollection<GetChipIIOURefNo_ByAgentResult> __SelectedIOULst;
        public ObservableCollection<GetChipIIOURefNo_ByAgentResult> SelectedIOULst {
            get {
                if (__SelectedIOULst == null) {
                    __SelectedIOULst = new ObservableCollection<GetChipIIOURefNo_ByAgentResult>();
                    __SelectedIOULst.CollectionChanged += _selectedIOULst_CollectionChanged;
                }
                return __SelectedIOULst;
            }
            set {
                Set(() => SelectedIOULst, ref __SelectedIOULst, value);
            }
        }

        public List<ChipTranMappingDtl> __ChipTranMappingDtlLst;

        private void _selectedIOULst_CollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
            Gen_Remark();
            GenChipMapping();
        }

        private ObservableCollection<GetChipIIOURefNo_ByAgentResult> __ChipIIOU_Data;
        public ObservableCollection<GetChipIIOURefNo_ByAgentResult> ChipIIOU_Data { get { return __ChipIIOU_Data; } set { Set(() => ChipIIOU_Data, ref __ChipIIOU_Data, value); } }

        private ObservableCollection<GetProgramCentreAgentResult> _ProgramCentreAgentLst;
        public ObservableCollection<GetProgramCentreAgentResult> ProgramCentreAgentLst {
            get {
                return _ProgramCentreAgentLst;
            }

            set {
                Set(() => ProgramCentreAgentLst, ref _ProgramCentreAgentLst, value);
            }
        }

        private ObservableCollection<GetRollingApplication_ByAgentCodeInResult> _RollingApplicationLst;
        public ObservableCollection<GetRollingApplication_ByAgentCodeInResult> RollingApplicationLst {
            get {
                return _RollingApplicationLst;
            }

            set {
                Set(() => RollingApplicationLst, ref _RollingApplicationLst, value);
            }
        }

        private ObservableCollection<GetRollingApplicationAgent_ByAPPRIDResult> _RollingApplicationAgentLst;
        public ObservableCollection<GetRollingApplicationAgent_ByAPPRIDResult> RollingApplicationAgentLst {
            get {
                return _RollingApplicationAgentLst;
            }

            set {
                Set(() => RollingApplicationAgentLst, ref _RollingApplicationAgentLst, value);
            }
        }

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
                    decimal _TempFxRate = 1;
                    if (SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM.wCurrCode).Any()) {
                        _TempFxRate = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM.wCurrCode).FirstOrDefault().wFxRate ?? 1;
                    }
                    return (UcAgentVM.AgentData.wStoreNegativeAmt * -1) * _TempFxRate;
                }
            }
        }

        private decimal _wHoldAmt;
        public decimal wHoldAmt {
            get {
                return _wHoldAmt;
                //if (AgentChipsByCage_Full_Data == null) {
                //    return 0;
                //} else {
                //    return AgentChipsByCage_Full_Data.Sum(q => q.wBHoldAmount);
                //}
            }
            set {
                Set(() => wHoldAmt, ref _wHoldAmt, value);
                RaisePropertyChanged("wAvailableAmt");
            }
        }

        private decimal _wLocalHoldAmt;
        public decimal wLocalHoldAmt {
            get {
                return _wLocalHoldAmt;
            }
            set {
                Set(() => wLocalHoldAmt, ref _wLocalHoldAmt, value);
            }
        }

        private decimal _wOtherHoldAmt;
        public decimal wOtherHoldAmt {
            get {
                return _wOtherHoldAmt;
            }
            set {
                Set(() => wOtherHoldAmt, ref _wOtherHoldAmt, value);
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

        public decimal wTotalAmount_Store {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return AgentChipsByCage_Full_Data.Sum(q => q.wBAmount_Store);
                }
            }
        }

        public decimal wTotalAmount_Win {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return AgentChipsByCage_Full_Data.Sum(q => q.wBAmount_Win);
                }
            }
        }

        public decimal wTotalWithDraw {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    if (!IsAutoAdjust && (!IsWithStore && Vis_WithStore) && AreaType == "O") {
                        return AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt_Win > 0 || q.wWithdrawAmt_Win_C > 0).Sum(q => q.wWithdrawAmt_Win + q.wWithdrawAmt_Win_C) ?? 0;
                    } else {
                        return AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0).Sum(q => q.wWithdrawAmt) ?? 0;
                    }

                }
            }
        }

        private bool __IsShowAllChipbyCage;
        public bool IsShowAllChipbyCage {
            get { return __IsShowAllChipbyCage; }
            set {
                Set(() => IsShowAllChipbyCage, ref __IsShowAllChipbyCage, value);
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

        private bool __IsAutoAdjust = true;
        public bool IsAutoAdjust {
            get {
                if (!new string[] { "WITHDRAWAL", "TRANSFER" }.Contains(FinancialServiceType)) {
                    ChipHideColumns = "";
                    ChipHideColumns = "5,6,7,8,9,10,11";
                } else {
                    if (__IsAutoAdjust || (IsWithStore && Vis_WithStore)) {
                        ChipHideColumns = "6,7,8,9,10,11";
                    } else {
                        if (AreaType == "L") {
                            ChipHideColumns = "5";
                        } else {
                            ChipHideColumns = "5,6,7,8";
                        }

                    }
                }
                //Not Display when Month Rate
                if (Vis_RtnPenalty) {
                    ChipHideColumns = "5,6,7,8,9,10,11";
                }

                RaisePropertyChanged("IsShowWithdrawalChip");
                RaisePropertyChanged("IsShowWithdrawalChip_Dtl");
                RaisePropertyChanged("IsShowWithdrawalChip_Dtl_STORE");
                return __IsAutoAdjust;
            }
            set {
                Set(() => IsAutoAdjust, ref __IsAutoAdjust, value);
                RaisePropertyChanged("IsAutoAdjust");
                RaisePropertyChanged("wTotalWithDraw");
            }
        }

        private bool __IsWithStore = false;

        public bool IsWithStore {
            get { return __IsWithStore; }
            set {
                Set(() => IsWithStore, ref __IsWithStore, value);
                RaisePropertyChanged("IsAutoAdjust");
                RaisePropertyChanged("wTotalWithDraw");
            }
        }

        public bool IsShowWithdrawalChip {
            get {
                bool _rtn = true;
                if (!new string[] { "WITHDRAWAL", "TRANSFER" }.Contains(FinancialServiceType)
                    || Vis_RtnPenalty
                    || !(__IsAutoAdjust || (IsWithStore && Vis_WithStore))
                    ) {
                    _rtn = false;
                }

                return _rtn;
            }

        }

        public bool IsShowWithdrawalChip_Dtl {
            get {
                bool _rtn = true;

                if (IsShowWithdrawalChip) {
                    _rtn = false;
                }

                if (!new string[] { "WITHDRAWAL", "TRANSFER" }.Contains(FinancialServiceType)
                    || Vis_RtnPenalty
                    ) {
                    _rtn = false;
                }

                if (AgentChipsByCage_Data != null) {
                    foreach (var item in AgentChipsByCage_Data.Where(q => q.VisDtl == true && _rtn == false)) {
                        item.VisDtl = false;
                    }
                }
                return _rtn;
            }
        }

        public bool IsShowWithdrawalChip_Dtl_STORE {
            get {
                bool _rtn = IsShowWithdrawalChip_Dtl;

                if (AreaType != "L") {
                    _rtn = false;
                }
                return _rtn;
            }
        }

        private bool __IsFreeHandlingFee = false;
        public bool IsFreeHandlingFee {
            get { return __IsFreeHandlingFee; }
            set {
                Set(() => IsFreeHandlingFee, ref __IsFreeHandlingFee, value);
            }
        }


        private string __RollingApplicationMainType = "";


        private GetRollingApplication_ByAgentCodeInResult __RollingApplication;
        public GetRollingApplication_ByAgentCodeInResult RollingApplication {
            get { return __RollingApplication; }
            set {
                Set(() => RollingApplication, ref __RollingApplication, value);

                if (RollingApplication != null) {
                    switch (RollingApplication.MainType) {
                        case "ONETIME_ROLLING":
                            if (AreaType == "O") {
                                UcAmountVM.wAmount_Win = RollingApplication.AppliedAmt;
                            } else {
                                UcAmountVM.wAmount = RollingApplication.AppliedAmt;
                            }
                            break;

                        case "PERIOD_ROLLING":
                            break;
                        case "ONETIME_WITHDRAW":
                            if (AreaType == "O") {
                                UcAmountVM.wAmount_Win = RollingApplication.AppliedAmt;
                            } else {
                                UcAmountVM.wAmount = RollingApplication.AppliedAmt;
                            }
                            break;
                        case "ONETIME_TRANSFER":
                            TransferAgent_Data = null;
                            GetRollingApplicationAgent_ByAPPRID(RollingApplication.RowID);
                            break;
                        case "ONETIME_RTN_OTHERS_IOU":
                            GetRollingApplicationAgent_ByAPPRID(RollingApplication.RowID);
                            break;
                        default:
                            TransferAgent_Data = null;
                            ChipRtnPType = "N";
                            break;
                    }
                }

                RaisePropertyChanged("Vis_Transfer_Agent");
                RaisePropertyChanged("Vis_Repayment_Ageent");
            }
        }

        #endregion

        private GetChipTranResult __ChipTran_I_Data_Item;
        public GetChipTranResult ChipTran_I_Data_Item {
            get { return __ChipTran_I_Data_Item; }
            set {
                Set(() => ChipTran_I_Data_Item, ref __ChipTran_I_Data_Item, value);
                GetRelatedChipIIOURefNo();
                RaisePropertyChanged("wChipIRemark");
            }
        }

        private ObservableCollection<GetChipTranResult> __ChipTran_I_Data;
        public ObservableCollection<GetChipTranResult> ChipTran_I_Data { get { return __ChipTran_I_Data; } set { Set(() => ChipTran_I_Data, ref __ChipTran_I_Data, value); RaisePropertyChanged("wTotalWithDraw_ChipI"); } }

        private ObservableCollection<GetChipTranMapping_ByAgentResult> __ChipTranMapping = new ObservableCollection<GetChipTranMapping_ByAgentResult>();

        public decimal wTotalWithDraw_ChipI {
            get {
                if (ChipTran_I_Data == null) {
                    return 0;
                } else {
                    return ChipTran_I_Data.Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }


        private GetCapitalTran_ByAgent_HoldResult __Capital_Hold_Data_Item;
        public GetCapitalTran_ByAgent_HoldResult Capital_Hold_Data_Item {
            get { return __Capital_Hold_Data_Item; }
            set { Set(() => Capital_Hold_Data_Item, ref __Capital_Hold_Data_Item, value); }
        }

        private ObservableCollection<GetCapitalTran_ByAgent_HoldResult> __Capital_Hold_Data;
        public ObservableCollection<GetCapitalTran_ByAgent_HoldResult> Capital_Hold_Data { get { return __Capital_Hold_Data; } set { Set(() => Capital_Hold_Data, ref __Capital_Hold_Data, value); RaisePropertyChanged("wTotalWithDraw_Hold"); } }

        public decimal wTotalWithDraw_Hold {
            get {
                if (Capital_Hold_Data == null) {
                    return 0;
                } else {
                    return Capital_Hold_Data.Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }


        private GetCapitalTran_ByAgent_MthResult __Capital_Mth_Data_Item;
        public GetCapitalTran_ByAgent_MthResult Capital_Mth_Data_Item {
            get { return __Capital_Mth_Data_Item; }
            set { Set(() => Capital_Mth_Data_Item, ref __Capital_Mth_Data_Item, value); }
        }

        private ObservableCollection<GetCapitalTran_ByAgent_MthResult> __Capital_Mth_Data;
        public ObservableCollection<GetCapitalTran_ByAgent_MthResult> Capital_Mth_Data { get { return __Capital_Mth_Data; } set { Set(() => Capital_Mth_Data, ref __Capital_Mth_Data, value); RaisePropertyChanged("wTotalWithDraw_Mth"); } }

        public decimal wTotalWithDraw_Mth {
            get {
                if (Capital_Mth_Data == null) {
                    return 0;
                } else {
                    return Capital_Mth_Data.Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }


        private GetCapitalTran_ByAgent_StoreResult __Capital_Store_Data_Item;
        public GetCapitalTran_ByAgent_StoreResult Capital_Store_Data_Item {
            get { return __Capital_Store_Data_Item; }
            set { Set(() => Capital_Store_Data_Item, ref __Capital_Store_Data_Item, value); }
        }

        private ObservableCollection<GetCapitalTran_ByAgent_StoreResult> __Capital_Store_Data;
        public ObservableCollection<GetCapitalTran_ByAgent_StoreResult> Capital_Store_Data { get { return __Capital_Store_Data; } set { Set(() => Capital_Store_Data, ref __Capital_Store_Data, value); RaisePropertyChanged("wTotalWithDraw_Store"); } }

        public decimal wTotalWithDraw_Store {
            get {
                if (Capital_Store_Data == null) {
                    return 0;
                } else {
                    return Capital_Store_Data.Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }


        private GetCapitalTran_ByAgent_FreezeResult __Capital_Freeze_Data_Item;
        public GetCapitalTran_ByAgent_FreezeResult Capital_Freeze_Data_Item {
            get { return __Capital_Freeze_Data_Item; }
            set { Set(() => Capital_Freeze_Data_Item, ref __Capital_Freeze_Data_Item, value); }
        }

        private ObservableCollection<GetCapitalTran_ByAgent_FreezeResult> __Capital_Freeze_Data;
        public ObservableCollection<GetCapitalTran_ByAgent_FreezeResult> Capital_Freeze_Data { get { return __Capital_Freeze_Data; } set { Set(() => Capital_Freeze_Data, ref __Capital_Freeze_Data, value); RaisePropertyChanged("wTotalWithDraw_Freeze"); } }

        public decimal wTotalWithDraw_Freeze {
            get {
                if (Capital_Freeze_Data == null) {
                    return 0;
                } else {
                    return Capital_Freeze_Data.Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }


        private GetCapitalTran_ByAgent_GroupMResult __Group_Marker_Data_Item;
        public GetCapitalTran_ByAgent_GroupMResult Group_Marker_Data_Item {
            get { return __Group_Marker_Data_Item; }
            set { Set(() => Group_Marker_Data_Item, ref __Group_Marker_Data_Item, value); }
        }

        private ObservableCollection<GetCapitalTran_ByAgent_GroupMResult> __Group_Marker_Data;
        public ObservableCollection<GetCapitalTran_ByAgent_GroupMResult> Group_Marker_Data { get { return __Group_Marker_Data; } set { Set(() => Group_Marker_Data, ref __Group_Marker_Data, value); RaisePropertyChanged("wTotalWithDraw_GroupM"); } }

        public decimal wTotalWithDraw_GroupM {
            get {
                if (Group_Marker_Data == null) {
                    return 0;
                } else {
                    return Group_Marker_Data.Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }


        #region Exchange Rate

        public string txtExchange {
            get {
                if (Vis_RtnPenalty) {
                    RaisePropertyChanged("txtPen_Exchange");
                    return string.Concat("(", Lang.txtCapital, ")", " ", Lang.txtFr, " ", UcAmountVM.wCurrCodeCName, " ", Lang.wExchangeTo, " ", UcAmountVM_To.wCurrCodeCName, " ", Lang.wFromFxRate);
                } else {
                    return string.Concat(Lang.txtFr, " ", UcAmountVM.wCurrCodeCName, " ", Lang.wExchangeTo, " ", UcAmountVM_To.wCurrCodeCName, " ", Lang.wFromFxRate);
                }
            }
        }

        private decimal? __wExchangeFxRate = 1;

        public decimal? wExchangeFxRate {
            get { return __wExchangeFxRate; }
            set { Set(() => wExchangeFxRate, ref __wExchangeFxRate, value); }
        }


        public string txtPen_Exchange {
            get {
                return string.Concat("(", Lang.txtInterest, ")", " ", Lang.txtFr, " ", UcAmountVM.wCurrCodeCName, " ", Lang.wExchangeTo, " ", UcAmountVM_To.wCurrCodeCName, " ", Lang.wFromFxRate);
            }
        }

        private decimal? __wPen_ExchangeFxRate = 1;

        public decimal? wPen_ExchangeFxRate {
            get { return __wPen_ExchangeFxRate; }
            set { Set(() => wPen_ExchangeFxRate, ref __wPen_ExchangeFxRate, value); }
        }

        #endregion


        private string __wTelbSessionID;
        public string wTelbSessionID { get { return __wTelbSessionID; } set { Set(() => wTelbSessionID, ref __wTelbSessionID, value); } }

        private long __wTelebetRid;
        public long wTelebetRid { get { return __wTelebetRid; } set { Set(() => wTelebetRid, ref __wTelebetRid, value); } }

        private long __wTelebetSessionID;
        public long wTelebetSessionID { get { return __wTelebetSessionID; } set { Set(() => wTelebetSessionID, ref __wTelebetSessionID, value); } }

        private long __wTelebetTranDtlRowID = 0;
        public long wTelebetTranDtlRowID { get { return __wTelebetTranDtlRowID; } set { Set(() => wTelebetTranDtlRowID, ref __wTelebetTranDtlRowID, value); } }

        private long __wTelebetWalletRowID = 0;
        public long wTelebetWalletRowID { get { return __wTelebetWalletRowID; } set { Set(() => wTelebetWalletRowID, ref __wTelebetWalletRowID, value); } }

        private long __wIVRActionVerifyRequestDtlRid;

        //public long wIVRActionVerifyRequestDtlRid { get { return __wIVRActionVerifyRequestDtlRid; } set { Set(() => wIVRActionVerifyRequestDtlRid, ref __wIVRActionVerifyRequestDtlRid, value); } }

        //--------------------------------------------------------------------------------------------------------------------------------------------

        private bool __IsChipBNotify = false;
        public bool IsChipBNotify {
            get {
                return __IsChipBNotify;
            }
            set {
                Set(() => IsChipBNotify, ref __IsChipBNotify, value);
            }
        }
        #endregion

        #region Capital Field Binding

        private string __wRefNo;
        public string wRefNo {
            get { return __wRefNo; }
            set { Set(() => wRefNo, ref __wRefNo, value); }
        }

        private string __wCustIDNo;
        public string wCustIDNo {
            get { return __wCustIDNo; }
            set { Set(() => wCustIDNo, ref __wCustIDNo, value); }
        }

        private short __wDayIssueInterest = (short)DateTime.UtcNow.AddHours(8).Day;
        public short wDayIssueInterest {
            get { return __wDayIssueInterest; }
            set { Set(() => wDayIssueInterest, ref __wDayIssueInterest, value); }
        }

        private decimal __wInterestRate = 1;
        public decimal wInterestRate {
            get { return __wInterestRate; }
            set { Set(() => wInterestRate, ref __wInterestRate, value); }
        }

        private string __wMIType;
        public string wMIType {
            get { return __wMIType; }
            set { Set(() => wMIType, ref __wMIType, value); }
        }

        private bool __iswMIType = false;
        public bool IswMIType { get { return __iswMIType; } set { Set(() => IswMIType, ref __iswMIType, value); } }

        public char wIsInterest {
            get { return (wIsInterest_PJ == 'Y' || wIsInterest_Store == 'Y') ? 'Y' : 'N'; }
        }

        private bool __wIsInterest_Lock = false;

        private char __wIsInterest_PJ = 'N';
        public char wIsInterest_PJ {
            get { return __wIsInterest_PJ; }
            set {
                Set(() => wIsInterest_PJ, ref __wIsInterest_PJ, value);
                if (!__wIsInterest_Lock) {
                    try {
                        __wIsInterest_Lock = true;
                        wIsInterest_Store = 'N';
                    } catch (Exception ex) {

                    } finally {
                        __wIsInterest_Lock = false;
                    }
                }
            }
        }

        private char __wIsInterest_Store = 'N';
        public char wIsInterest_Store {
            get { return __wIsInterest_Store; }
            set {
                Set(() => wIsInterest_Store, ref __wIsInterest_Store, value);
                if (!__wIsInterest_Lock) {
                    try {
                        __wIsInterest_Lock = true;
                        wIsInterest_PJ = 'N';
                    } catch (Exception ex) {

                    } finally {
                        __wIsInterest_Lock = false;
                    }
                }
            }
        }


        public bool Vis_IsInterest {
            get { return FinancialServiceType == "DEPOSIT" && FinancialTranType == "HOLD"; }
        }


        private string __wOperateRefNo;
        public string wOperateRefNo {
            get { return __wOperateRefNo; }
            set {
                Set(() => wOperateRefNo, ref __wOperateRefNo, value);
                if (!RefNoLock) {
                    RefNoLock = true;
                    wForeignRefNo = "";
                    wBPlayRefNo = "";
                    RefNoLock = false;
                }

            }
        }

        private string __wForeignRefNo;
        public string wForeignRefNo {
            get { return __wForeignRefNo; }
            set {
                Set(() => wForeignRefNo, ref __wForeignRefNo, value);
                if (!RefNoLock) {
                    RefNoLock = true;
                    wOperateRefNo = "";
                    wBPlayRefNo = "";
                    RefNoLock = false;
                }

            }
        }

        private string __wBPlayRefNo;
        public string wBPlayRefNo {
            get { return __wBPlayRefNo; }
            set {
                Set(() => wBPlayRefNo, ref __wBPlayRefNo, value);
                if (!RefNoLock) {
                    RefNoLock = true;
                    wOperateRefNo = "";
                    wForeignRefNo = "";
                    RefNoLock = false;
                }
            }
        }

        #endregion

        #region Transfer Binding

        private UcAgentViewModel __UcAgentVM_Transfer;
        public UcAgentViewModel UcAgentVM_Transfer {
            get {
                if (__UcAgentVM_Transfer == null) {
                    __UcAgentVM_Transfer = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM_Transfer.isVisCName = Visibility.Collapsed;
                    __UcAgentVM_Transfer.PropertyChanged += __UcAgentVM_Transfer_PropertyChanged;
                }
                return __UcAgentVM_Transfer;
            }
        }
        void __UcAgentVM_Transfer_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "AgentData") {
                if (__UcAgentVM_Transfer.AgentData != null) {
                    if (TransferAgent_Data.Where(q => q.wAgentCodeIn == __UcAgentVM_Transfer.AgentData.wAgentCodeIn).Any()) {
                        ShowMessage(DialogType.Caution, Lang.global_msgDuplicateAgent);
                    } else if (UcAgentVM.wAgentCodeIn == __UcAgentVM_Transfer.AgentData.wAgentCodeIn && AreaType == "L") {
                        ShowMessage(DialogType.Caution, Lang.txtSameAgentTransfer);
                    } else {
                        try {
                            IsBusy3 = true;

                            decimal _transferAmt = 0;
                            if (((FinancialCentreModel)ParamIn).bFlowCd == "Telebet_V2" || ((FinancialCentreModel)ParamIn).bFlowCd == "TelebetB_V2"
                                || ((FinancialCentreModel)ParamIn).bFlowCd == "EasyBet" || ((FinancialCentreModel)ParamIn).bFlowCd == "BPlay"
                                || ((FinancialCentreModel)ParamIn).bFlowCd == "EasyBetWallet" || ((FinancialCentreModel)ParamIn).bFlowCd == "EasyBetWallet_V3" //2018-11-14 R#52752  SCM V3 
                                || ((FinancialCentreModel)ParamIn).bFlowCd == "SCMv3_EasyBet" || ((FinancialCentreModel)ParamIn).bFlowCd == "IVR_Chip_transfer"
                                || ((FinancialCentreModel)ParamIn).bFlowCd == "SCMv3_APlay" || ((FinancialCentreModel)ParamIn).bFlowCd == "SCMv3_BPlay"
                                || ((FinancialCentreModel)ParamIn).bFlowCd == "PITREQUESTLST") {
                                _transferAmt = ((FinancialCentreModel)ParamIn).wAmount;
                            }

                            TransferAgent_Data.Add(new TransferAgentModel() {
                                wAgentCodeIn = __UcAgentVM_Transfer.AgentData.wAgentCodeIn,
                                wAgentCode = __UcAgentVM_Transfer.AgentData.wAgentCode,
                                wAgentCodeDisplay = __UcAgentVM_Transfer.AgentData.wAgentCode_Display,
                                wCName = __UcAgentVM_Transfer.AgentData.wCName,
                                wCurrCode = wCurrCode_forOS,
                                wAmount = _transferAmt
                            });
                        } finally {
                            IsBusy3 = false;
                        }
                    }
                    if (((FinancialCentreModel)ParamIn).bFlowCd == "Telebet_V2" || ((FinancialCentreModel)ParamIn).bFlowCd == "TelebetB_V2" 
                        || ((FinancialCentreModel)ParamIn).bFlowCd == "EasyBet" || ((FinancialCentreModel)ParamIn).bFlowCd == "EasyBetWallet" 
                        || ((FinancialCentreModel)ParamIn).bFlowCd == "IVR_Chip_transfer" || RollingApplication != null) {
                        UcAgentVM_Transfer.Reset();
                    }
                }
            } else if (((FinancialCentreModel)ParamIn).bFlowCd != "Telebet_V2" && ((FinancialCentreModel)ParamIn).bFlowCd != "TelebetB_V2" && ((FinancialCentreModel)ParamIn).bFlowCd != "EasyBet"
                && ((FinancialCentreModel)ParamIn).bFlowCd != "EasyBetWallet" && ((FinancialCentreModel)ParamIn).bFlowCd != "EasyBetWallet_V3" && ((FinancialCentreModel)ParamIn).bFlowCd != "SCMv3_EasyBet"
                && ((FinancialCentreModel)ParamIn).bFlowCd != "IVR_Chip_transfer" && (((FinancialCentreModel)ParamIn).bFlowCd != "IVR_ChipB_Roll")
                && ((FinancialCentreModel)ParamIn).bFlowCd != "SCMv3_APlay" && ((FinancialCentreModel)ParamIn).bFlowCd != "SCMv3_BPlay" && ((FinancialCentreModel)ParamIn).bFlowCd != "PITREQUESTLST"
                && RollingApplication == null
                ) {
                if (e.PropertyName == "wAgentCodeIn") {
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

        private void TransferAgent_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (TransferAgentModel item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= TransferAgent_Data_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (TransferAgentModel item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += TransferAgent_Data_PropertyChanged;
                }
            }
        }

        private void TransferAgent_Data_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAmount") {
                Cal_TotalTransfer();
                Gen_Remark();
            }
        }


        private ICommand __delGrid;
        public ICommand delGrid {
            get {
                if (__delGrid == null) {
                    __delGrid = new RelayCommand<object>((param) => Del_TransferAgent_Data((TransferAgentModel)param));
                }
                return __delGrid;
            }
        }

        #endregion

        #region Repayment Binding

        private UcAgentViewModel __UcAgentVM_Repayment;
        public UcAgentViewModel UcAgentVM_Repayment {
            get {
                if (__UcAgentVM_Repayment == null) {
                    __UcAgentVM_Repayment = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM_Repayment.isVisCName = Visibility.Collapsed;
                    __UcAgentVM_Repayment.VisAgentCodeText = Visibility.Collapsed;
                    __UcAgentVM_Repayment.PropertyChanged += __UcAgentVM_Repayment_PropertyChanged;
                }
                return __UcAgentVM_Repayment;
            }
        }

        void __UcAgentVM_Repayment_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(__UcAgentVM_Repayment.wAgentCodeIn)) {
                    Load_IOUOutstandingByAgent(UcAgentVM_Repayment.wAgentCodeIn, 0, wLocationGrp_forOS, wCurrCode_forOS);
                } else {
                    Repayment_Full_Data = null;
                    Repayment_Data = null;
                }
            }

        }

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

        private ObservableCollection<GetIOUOutstandingByAgentResult> __Repayment_Full_Data;
        public ObservableCollection<GetIOUOutstandingByAgentResult> Repayment_Full_Data {
            get {
                return __Repayment_Full_Data;
            }
            set {
                Set(() => Repayment_Full_Data, ref __Repayment_Full_Data, value);
                RaisePropertyChanged("wTllRtnAmt");
                RaisePropertyChanged("wTllRtmPenalty");
            }
        }

        private GetIOUOutstandingByAgentResult __Repayment_Data_Item;
        public GetIOUOutstandingByAgentResult Repayment_Data_Item { get { return __Repayment_Data_Item; } set { Set(() => Repayment_Data_Item, ref __Repayment_Data_Item, value); } }

        private ObservableCollection<GetIOUOutstandingByAgentResult> __Repayment_Data;
        public ObservableCollection<GetIOUOutstandingByAgentResult> Repayment_Data { get { return __Repayment_Data; } set { Set(() => Repayment_Data, ref __Repayment_Data, value); } }

        private string __ChipRtnMType = "IOU";
        public string ChipRtnMType {
            get { return __ChipRtnMType; }
            set {
                Set(() => ChipRtnMType, ref __ChipRtnMType, value);
                Load_IOUOutstandingByAgent();
            }
        }

        private string __ChipRtnRateType = "D";
        public string ChipRtnRateType {
            get { return __ChipRtnRateType; }
            set {
                Set(() => ChipRtnRateType, ref __ChipRtnRateType, value);
                Load_IOUOutstandingByAgent();
                RaisePropertyChanged("Vis_ChipRtnRate");
                RaisePropertyChanged("Vis_RtnPenalty");
                RaisePropertyChanged("Vis_AutoAdjust");
                RaisePropertyChanged("txtExchange");
                Reset_ExchangeRate();
                Reset_UcAmountVm_SepcialCurr();
                Reset_Detail_data();
            }
        }

        //Month Rate Rtn CurrCode 

        private string __ChipRtnCurrCode;
        public string ChipRtnCurrCode {
            get { return __ChipRtnCurrCode; }
            set {
                Set(() => ChipRtnCurrCode, ref __ChipRtnCurrCode, value);
                RaisePropertyChanged("ChipRtnRateList");
            }
        }
        public List<Option> ChipRtnCurrCodeList {
            get {

                List<Option> _rtn = new List<Option>();

                if (Vis_Repayment) {
                    if (Repayment_Full_Data != null) {
                        foreach (var item in Repayment_Full_Data.Where(q => q.wRateType == 'M').OrderBy(o => o.wSourceCurrCode).GroupBy(g => g.wSourceCurrCode)) {
                            _rtn.Add(new Option() { Key = item.Key, Title = Share.Global.OptionLst.CurrCodeLst.Options.Where(q => q.Key == item.Key).Select(s => s.Title).FirstOrDefault() });
                        }
                        if (_rtn.Count > 0) {
                            ChipRtnCurrCode = _rtn.FirstOrDefault().Key;
                        }
                    }
                }

                if (Vis_Allow_Freeze) {
                    if (IOUAllowFreeze_Full_Data != null) {
                        foreach (var item in IOUAllowFreeze_Full_Data.Where(q => q.wRateType == 'M').OrderBy(o => o.wSourceCurrCode).GroupBy(g => g.wSourceCurrCode)) {
                            _rtn.Add(new Option() { Key = item.Key, Title = Share.Global.OptionLst.CurrCodeLst.Options.Where(q => q.Key == item.Key).Select(s => s.Title).FirstOrDefault() });
                        }
                        if (_rtn.Count > 0) {
                            ChipRtnCurrCode = _rtn.FirstOrDefault().Key;
                        }
                    }
                }



                return _rtn;
            }
        }

        private decimal? __ChipRtnRate;
        public decimal? ChipRtnRate {
            get { return __ChipRtnRate; }
            set {
                if (__ChipRtnRate != value) {
                    __UcAmountVM_To.wAmount_Win = 0;
                }
                Set(() => ChipRtnRate, ref __ChipRtnRate, value);
                if (Vis_Repayment) {
                    Load_IOUOutstandingByAgent();
                }

                if (Vis_Allow_Freeze) {
                    Load_IOU_AllowFreeze();
                }

                Reset_ExchangeRate();


            }
        }

        public List<Option> ChipRtnRateList {
            get {

                List<Option> _rtn = new List<Option>();

                if (Vis_Repayment) {
                    if (Repayment_Full_Data != null) {
                        foreach (var item in Repayment_Full_Data.Where(q => q.wRateType == 'M' && q.wSourceCurrCode == ChipRtnCurrCode).OrderBy(o => o.wSourceFxRate).GroupBy(g => g.wSourceFxRate)) {
                            _rtn.Add(new Option() { Key = ((decimal)item.Key).ToString("#,##0.######"), Title = ((decimal)item.Key).ToString("#,##0.######") });
                        }
                        if (_rtn.Count > 0) {
                            ChipRtnRate = decimal.Parse(_rtn.FirstOrDefault().Key);
                        }
                    }
                }

                if (Vis_Allow_Freeze) {
                    if (IOUAllowFreeze_Full_Data != null) {
                        foreach (var item in IOUAllowFreeze_Full_Data.Where(q => q.wRateType == 'M' && q.wSourceCurrCode == ChipRtnCurrCode).OrderBy(o => o.wSourceFxRate).GroupBy(g => g.wSourceFxRate)) {
                            _rtn.Add(new Option() { Key = ((decimal)item.Key).ToString("#,##0.######"), Title = ((decimal)item.Key).ToString("#,##0.######") });
                        }
                        if (_rtn.Count > 0) {
                            ChipRtnRate = decimal.Parse(_rtn.FirstOrDefault().Key);
                        }
                    }
                }

                return _rtn;
            }
        }

        public bool Enable_Repayment { get { return FinancialActionType == "I" ? false : true; } }

        #endregion

        #region Freeze Binding

        private ObservableCollection<GetIOUAllowFreeze_ByAgentResult> __IOUAllowFreeze_Full_Data;
        public ObservableCollection<GetIOUAllowFreeze_ByAgentResult> IOUAllowFreeze_Full_Data { get { return __IOUAllowFreeze_Full_Data; } set { Set(() => IOUAllowFreeze_Full_Data, ref __IOUAllowFreeze_Full_Data, value); RaisePropertyChanged("wTtlFreezeAmt"); } }

        private GetIOUAllowFreeze_ByAgentResult __IOUAllowFreeze_Data_Item;
        public GetIOUAllowFreeze_ByAgentResult IOUAllowFreeze_Data_Item { get { return __IOUAllowFreeze_Data_Item; } set { Set(() => IOUAllowFreeze_Data_Item, ref __IOUAllowFreeze_Data_Item, value); } }

        private ObservableCollection<GetIOUAllowFreeze_ByAgentResult> __IOUAllowFreeze_Data;
        public ObservableCollection<GetIOUAllowFreeze_ByAgentResult> IOUAllowFreeze_Data { get { return __IOUAllowFreeze_Data; } set { Set(() => IOUAllowFreeze_Data, ref __IOUAllowFreeze_Data, value); } }

        public decimal wTtlFreezeAmt {
            get {
                if (IOUAllowFreeze_Full_Data == null) {
                    return 0;
                } else {
                    return IOUAllowFreeze_Full_Data.Sum(q => q.wFreezeAmt) ?? 0;
                }
            }
        }

        private string __Freeze_MType = "IOU";
        public string Freeze_MType {
            get { return __Freeze_MType; }
            set {
                Set(() => Freeze_MType, ref __Freeze_MType, value);
                Load_IOU_AllowFreeze();
            }
        }

        #endregion

        #region IOU Store Binding

        private ObservableCollection<GetIOUOutstandingByAgent_IOUStoreResult> __IOUStore_Data;
        public ObservableCollection<GetIOUOutstandingByAgent_IOUStoreResult> IOUStore_Data { get { return __IOUStore_Data; } set { Set(() => IOUStore_Data, ref __IOUStore_Data, value); } }

        private GetIOUOutstandingByAgent_IOUStoreResult __IOUStore_Data_Item;
        public GetIOUOutstandingByAgent_IOUStoreResult IOUStore_Data_Item { get { return __IOUStore_Data_Item; } set { Set(() => IOUStore_Data_Item, ref __IOUStore_Data_Item, value); } }


        public decimal wTotalWithDraw_IOUStore {
            get {
                if (IOUStore_Data == null) {
                    return 0;
                } else {
                    return IOUStore_Data.Where(q => q.wIsChecked == "Y").Sum(q => q.wAmount) ?? 0;
                }
            }
        }

        #endregion

        #region Function

        private void Load_Data() {

            string _currcode = IsShowUCAmtDepositType ? UcAmount_DepositTypeVM.wCurrCode : UcAmountVM.wCurrCode;


            if (Vis_IOURefNo) {
                Load_ChipIIOURefNo(UcAgentVM.wAgentCodeIn, _currcode, wLocationGrp_forOS);
            }

            if (Vis_AgentChipsByCage && !IsBusy1) {
                Load_AgentChipsByCage(UcAgentVM.wAgentCodeIn, _currcode);
                Load_AgentHoldAmount_ByCurrCode(UcAgentVM.wAgentCodeIn, _currcode);
            }

            if (Vis_AgentChipI) {
                Load_ChipTran_I_Data(UcAgentVM.wAgentCodeIn, _currcode);
            }

            if (Vis_Hold_Detail) {
                Load_Capital_Hold_Data(UcAgentVM.wAgentCodeIn, _currcode);
            }

            if (Vis_MthInterest_Detail) {
                Load_Capital_Mth_Data(UcAgentVM.wAgentCodeIn, _currcode);
            }

            if (Vis_Store_Detail) {
                Load_Capital_Store_Data(UcAgentVM.wAgentCodeIn, _currcode);
            }

            if (Vis_Freeze_Detail) {
                Load_Capital_Freeze_Data(UcAgentVM.wAgentCodeIn, _currcode);
            }

            if (Vis_Allow_Freeze) {
                if (string.IsNullOrEmpty(__UcAgentVM_Freeze.wAgentCodeIn)) {
                    Load_IOU_AllowFreeze(UcAgentVM.wAgentCodeIn, wCurrCode_forOS, 'Y');
                } else {
                    __UcAgentVM_Freeze.wAgentCodeIn = null;
                }
            }

            if (Vis_Repayment) {
                if (ChipRtnPType == "O") {
                    if (!string.IsNullOrEmpty(UcAgentVM_Repayment.wAgentCodeIn))
                        Load_IOUOutstandingByAgent(UcAgentVM_Repayment.wAgentCodeIn, 0, wLocationGrp_forOS, wCurrCode_forOS);
                } else {
                    Load_IOUOutstandingByAgent(UcAgentVM.wAgentCodeIn, 0, wLocationGrp_forOS, wCurrCode_forOS);
                }
            }

            if (Vis_IOUStore_Detail) {
                Load_IOUOutstandingByAgent_IOUStore(UcAgentVM.wAgentCodeIn, 0, wLocationGrp_forOS, wCurrCode_forOS);
            }

            if (Vis_GroupM_Detail) {
                Load_Group_Marker_Data(UcAgentVM.wAgentCodeIn, _currcode);
            }
        }

        private bool Before_Save() {
            /*
             Check List
             //* 1. Agent Code In
             //* 2. Amount > 0
             //* 3. 存卡提款額 > 0 及 = Amount
             //* 4. 月息單提款額 = Amount
             //* 5. 股本提款額 = Amount
             //* 6. 凍M提款額 = Amount
             //* 7. 凍結提款額 = Amount
             //* 8. 轉帳 額 = Amount
             //* 10. 存單提款額 = Amount
             //* 11. 還款額不能大過 Amount
             //* 12. 暫存未取 = Amount
             //* 13. SCM, EasyBet 出碼貨幣同Amount 要一樣
             //* 14. ONETIME_ROLLING - 金額必需一樣

             //* 66. ZZS1 不能用綜合提存月息

             //* 77. 還款單數 MAX 15
             //* 88. 自己轉自己 - Checking
             //* 99. 沒有存款人 - 自動填上AGENT

             // 證件號碼
             */

            if (string.IsNullOrEmpty(FinancialServiceType)) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + Lang.txtServiceType);
                return false;
            }

            if (string.IsNullOrEmpty(AreaType)) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + Lang.txtArea);
                return false;
            }

            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + Lang.wAgent);
                return false;
            }

            //Check Amount
            if (IsShowUCAmtDepositType) {
                if (UcAmount_DepositTypeVM.wAmount + UcAmount_DepositTypeVM.wAmount_Win + UcAmount_DepositTypeVM.wAmountHKD_CashChip
                        + UcAmount_DepositTypeVM.wAmountHKD_Cheque + UcAmount_DepositTypeVM.wAmountHKD_Commission + UcAmount_DepositTypeVM.wAmountHKD_RemittanceTran < 1) {
                    ShowMessage(DialogType.Caution, Lang.global_msgInputAmountError);
                    return false;
                }
            } else {
                if (UcAmountVM.wAmount + UcAmountVM.wAmount_Win < 1) {
                    ShowMessage(DialogType.Caution, Lang.global_msgInputAmountError);
                    return false;
                }
            }

            //Check 存卡提款額
            if (Vis_AgentChipsByCage) {
                if (wTotalWithDraw > 0 && wTotalWithDraw != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.ChipTranTypeB));
                    return false;
                }
            }

            //* 4. 月息單提款額 > 0 及 = Amount
            if (Vis_MthInterest_Detail) {
                if (wTotalWithDraw_Mth != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.typeChipTran_MTHINTEREST));
                    return false;
                }
            }

            //* 5. 股本提款額 > 0 及 = Amount
            if (Vis_Store_Detail) {
                if (wTotalWithDraw_Store != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.typeChipTran_CAPITAL));
                    return false;
                }
            }

            //* 6. 凍M提款額 > 0 及 = Amount
            if (Vis_Freeze_Detail) {
                if (wTotalWithDraw_Freeze != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.typeChipTran_FREEZE));
                    return false;
                }
            }

            //* 7. 凍結提款額 > 0 及 = Amount
            if (Vis_Hold_Detail) {
                if (wTotalWithDraw_Hold != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.typeChipTran_HOLD));
                    return false;
                }
            }

            //* 8. 團M提款額 > 0 及 = Amount
            if (Vis_GroupM_Detail) {
                if (wTotalWithDraw_GroupM != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.global_txtGROUPM));
                    return false;
                }
            }

            //Check Transfer amount equal to amount
            if (Vis_Transfer) {
                if (TransferAgent_Data.Sum(q => q.wAmount) != (AreaType == "L" ? Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win) : Math.Round(UcAmountVM_To.wAmount) + Math.Round(UcAmountVM_To.wAmount_Win))) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.typeChipService_TRANSFER));
                    return false;
                }
            }

            //Check 存單提款額
            if (Vis_AgentChipI) {
                if (wTotalWithDraw_ChipI != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.typeChipTran_CHIPI));
                    return false;
                }
            }

            //* 11. 還款額不能大過 Amount
            if (Vis_Repayment) {
                if ((wTllRtnAmt + wTllRtmPenalty) >
                    (AreaType == "L" ?
                    Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win) :
                    Math.Round(UcAmountVM_To.wAmount) + Math.Round(UcAmountVM_To.wAmount_Win) + (Vis_RtnPenalty ? Math.Round(UcAmountVM_To_Penalty.wAmount) + Math.Round(UcAmountVM_To_Penalty.wAmount_Win) : 0)
                    )
                    || wTllRtnAmt + wTllRtmPenalty <= 0) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.typeChipAction_REPAYMENT));
                    return false;
                }
            }

            //* 12. 暫存/未取 > 0 及 = Amount
            if (Vis_IOUStore_Detail) {
                if (wTotalWithDraw_IOUStore != Math.Round(UcAmountVM.wAmount) + Math.Round(UcAmountVM.wAmount_Win)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.global_txtIOUStore));
                    return false;
                }
            }

            //* 13. SCM, EasyBet 出碼貨幣同Amount 要一樣
            if (ParamIn.bFlowCd == "Telebet" || ParamIn.bFlowCd == "TelebetB"
             || ParamIn.bFlowCd == "Telebet_V2" || ParamIn.bFlowCd == "TelebetB_V2"
             || ParamIn.bFlowCd == "EasyBet" || ParamIn.bFlowCd == "EasyBetWallet"
             || ParamIn.bFlowCd == "EasyBetWallet_V3" || ParamIn.bFlowCd == "SCMv3_EasyBet") {
                if (AreaType == "O") {
                    if (UcAmountVM_To.wCurrCode != ((FinancialCentreModel)ParamIn).wCurrCode) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInputCurrCodeError);
                        return false;
                    }
                } else {
                    if (UcAmountVM.wCurrCode != ((FinancialCentreModel)ParamIn).wCurrCode) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInputCurrCodeError);
                        return false;
                    }
                }
            }


            //* 14. ONETIME_ROLLING - 金額必需一樣
            if (RollingApplication != null && RollingApplication.MainType != "PERIOD_ROLLING") {

                if (AreaType == "O") {
                    if (Math.Round(UcAmountVM.wAmount_Win) != RollingApplication.AppliedAmt) {
                        ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.txRollingApplicationAmt));
                        return false;
                    }
                } else {
                    if (Math.Round(UcAmountVM.wAmount) != RollingApplication.AppliedAmt) {
                        ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.txRollingApplicationAmt));
                        return false;
                    }
                }
            }

            //* 66. ZZS1 不能用綜合提存月息
            if (FinancialActionType == "MTHINTEREST" || FinancialTranType == "MTHINTEREST") {
                if (UcAgentVM.wAgentCodeIn == SysInfo.mSysTable.Where(q => q.wItemCode == "AGENTFORUSR").Select(s => s.wValue).FirstOrDefault()) {
                    ShowMessage(DialogType.Caution, Lang.global_msgZZS1_MTHINT_Check);
                    return false;
                }
            }

            //* 77.還款單數不能大於15
            if (Vis_Repayment) {
                if (Repayment_Full_Data.Where(q => q.wInputIOURtnAmt > 0 || q.wInputPenaltyRtnAmt > 0).Count() > 15) {
                    ShowMessage(DialogType.Caution, Lang.msgRepaymentMorethan15);
                    return false;
                }
            }

            //* 88. 自己轉自己 - Checking
            // 相同貨幣不能轉
            if (Vis_Transfer) {
                if (TransferAgent_Data.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Any()) {
                    if (UcAmountVM.wCurrCode == UcAmountVM_To.wCurrCode) {
                        ShowMessage(DialogType.Caution, Lang.txtSameCurrCodeTransfer);
                        return false;
                    }
                }
            }

            //* 99. 沒有存款人 - 自動填上AGENT
            if (string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                //UcCustomerVM.wCustCName = UcAgentVM.wAgentCName;

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustCName));
                return false;

            }


            if (string.IsNullOrEmpty(wCustIDNo)) {

                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.IDNo));
                return false;

            }



            //2018-09-04 OP#20576,會計開戶條件，wIsSpecialCreateQualified為I提款或者轉賬的時候需要check存款提完之後是否滿足條件
            if (__isCheckAgentIsCreateQualified) {
                __isCheckAgentIsCreateQualified = false;
            }

            if ((FinancialServiceType == "WITHDRAWAL" || FinancialServiceType == "TRANSFER") && FinancialTranType == "CHIPB") {
                List<GetAgentIsCreateQualifiedCashChipModel> _cashChipList = new List<GetAgentIsCreateQualifiedCashChipModel>();
                if (wTotalWithDraw > 0) {
                    //Base on User assign to input compno
                    // 提卡 User Assign
                    foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                        if (IsAutoAdjust || (IsWithStore && Vis_WithStore)) {
                            _cashChipList.Add(new GetAgentIsCreateQualifiedCashChipModel() {
                                wCashChipCurrCode = UcAmountVM.wCurrCode,
                                wCashChipAmount = item.wWithdrawAmt ?? 0
                            });
                        } else {
                            if (item.wWithdrawAmt_Store > 0) {
                                _cashChipList.Add(new GetAgentIsCreateQualifiedCashChipModel() {
                                    wCashChipCurrCode = UcAmountVM.wCurrCode,
                                    wCashChipAmount = item.wWithdrawAmt_Store ?? 0
                                });
                            }

                            if (item.wWithdrawAmt_Win > 0) {
                                _cashChipList.Add(new GetAgentIsCreateQualifiedCashChipModel() {
                                    wCashChipCurrCode = UcAmountVM.wCurrCode,
                                    wCashChipAmount = item.wWithdrawAmt_Win ?? 0
                                });
                            }
                        }


                    }
                } else {

                    //月RATE 回M 同時 回息
                    if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmount_Win > 0) {

                        decimal __tmpRtnCapital = 0;
                        decimal __tmpRtnPenalty = 0;

                        __tmpRtnCapital = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                        __tmpRtnPenalty = UcAmountVM.wAmount_Win - __tmpRtnCapital;

                        if (__tmpRtnCapital > 0) {
                            _cashChipList.Add(new GetAgentIsCreateQualifiedCashChipModel() {
                                wCashChipCurrCode = UcAmountVM.wCurrCode,
                                wCashChipAmount = __tmpRtnCapital
                            });
                        }

                        if (__tmpRtnPenalty > 0) {
                            _cashChipList.Add(new GetAgentIsCreateQualifiedCashChipModel() {
                                wCashChipCurrCode = UcAmountVM.wCurrCode,
                                wCashChipAmount = __tmpRtnPenalty
                            });

                        }

                    } else {
                        //Comp No 0 Cal in SP
                        // 提卡 (沒有COMPNO) 
                        _cashChipList.Add(new GetAgentIsCreateQualifiedCashChipModel() {
                            wCashChipCurrCode = UcAmountVM.wCurrCode,
                            wCashChipAmount = UcAmountVM.wAmount
                        });
                    }
                }

                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SPECIALCREATEACCT", "") == "Y") {
                    GetAgentIsCreateQualifiedRp _rp = __repository.GetAgentIsCreateQualified(new GetAgentIsCreateQualifiedRt {
                        pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        pCheckType = "CASHCHIP",
                        pCashChipXML = _cashChipList.ToArray()

                    });

                    if (_rp.msg == "OK") {
                        if (_rp.wResult != null && _rp.wResult.wIsQualified == "N" && _rp.wResult.wIsShowRemindMessage == "Y") {
                            if (MessageBox.Show(Lang.global_msgAskWithdrawMayResutInCreateUnqualified, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) == MessageBoxResult.Yes) {
                                __isCheckAgentIsCreateQualified = true;
                            } else {
                                return false;
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                        return false;
                    }
                }
            }

            //OP#28265,2019-05-17,SCMv3出碼兩種來源，check金額相符
            if (ParamIn.bFlowCd == "SCMv3_APlay" && ParamIn.bType == "CHIPB_MARKER") {
                var inputAmt = IsShowUCAmtDepositType ? UcAmount_DepositTypeVM.wAmount + UcAmount_DepositTypeVM.wAmount_Win + UcAmount_DepositTypeVM.wAmount_CashChip
                                        + UcAmount_DepositTypeVM.wAmount_Cheque + UcAmount_DepositTypeVM.wAmount_Commission + UcAmount_DepositTypeVM.wAmount_RemittanceTran
                                        : UcAmountVM.wAmount + UcAmountVM.wAmount_Win;
                if (UcAmountVM.wCurrCode != ((FinancialCentreModel)ParamIn).wCurrCode || inputAmt != ((FinancialCentreModel)ParamIn).wAmount) {
                    ShowMessage(DialogType.Warning, Lang.msgInputCurrCodeAmtError);
                    return false;
                }
            }

            if (_CheckedCustomer != UcCustomerVM.wCustCName && UcCustomerVM.wIsEnabled) {
                //2019-09-17 如果沒有check過，這裡check一次
                var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = UcCustomerVM.wCustomerRID, CustName = UcCustomerVM.wCustCName, CustIDNo = UcCustomerVM.wIDNo } };
                LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist, true);
                _CheckedCustomer = UcCustomerVM.wCustCName;
            }

            Set_FunctionEvent("wAmountHKD", UcAmountVM.wAmountHKD + UcAmountVM.wAmountHKD_Win, typeof(decimal));

            //OP#24155,取款/轉賬提示 2019-01-04
            if ((FinancialServiceType == "TRANSFER" || FinancialServiceType == "WITHDRAWAL" || FinancialServiceType == "DEPOSIT") && IsChipBNotify) {
                return MessageBox.Show(Lang.msgAskConfirmTelInformUpLvl, "", MessageBoxButton.OKCancel) == MessageBoxResult.OK;
            }



            return true;
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn != null && pRtn.bFunctionCd == "POPUPMESSAGECONFIRMCASHOUT") {
                Dictionary<string, long> _user = (Dictionary<string, long>)pRtn.bData;
                if (_user.ContainsKey("AuthRid")) {
                    wCashOutAuthRid = _user["AuthRid"];
                }
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private async void Save(bool isPrint = false) {
            if (!__SaveImage) {
                WithdrawLimitSMSRequest _jsonRequest = new WithdrawLimitSMSRequest();
                SendSunERPSMSResultRt pRt = new SendSunERPSMSResultRt();
                bool IsWithdraw = false;
                decimal __dailyCashOutAmt = decimal.Zero;
                decimal __dailyCashInAmt = decimal.Zero;

                string __CashOutCurrCode = (AreaType == "O") ? UcAmountVM_To.wCurrCode : UcAmountVM.wCurrCode;
                decimal __CashOutAmountHKD = (AreaType == "O") ? UcAmountVM_To.wAmountHKD_Win : UcAmountVM.wAmountHKD;
                decimal __CashOutAmount = (AreaType == "O") ? UcAmountVM_To.wAmount_Win : UcAmountVM.wAmount;

                if ((AreaType == "O") && (new string[] { "TRANSFER" }.Contains(FinancialServiceType))) {
                    __CashOutCurrCode = UcAmountVM.wCurrCode;
                    __CashOutAmountHKD = UcAmountVM.wAmountHKD_Win;
                    __CashOutAmount = UcAmountVM.wAmount_Win;
                }

                //Check CashOut
                if (new string[] { "CHIPB", "MTHINTEREST", "CAPITAL" }.Contains(FinancialTranType)
                    && (FinancialActionType == "CASH" || FinancialServiceType == "TRANSFER")
                    && wRollingBatchGuid is null && IsFlow == false) {

                    StoreRepository _repository = new StoreRepository();

                    List<GetAgentDailyCashOut_AgentListRt> TranAgentList = new List<GetAgentDailyCashOut_AgentListRt>() { };

                    if (FinancialServiceType == "TRANSFER") {
                        foreach (TransferAgentModel item in TransferAgent_Data.Where(q => q.wAmount > 0)) {
                            TranAgentList.Add(new GetAgentDailyCashOut_AgentListRt() { wAgentCodeIn = item.wAgentCodeIn });
                        }
                    }

                    GetAgentDailyCashOutRp _rtn = _repository.GetAgentDailyCashOut(new GetAgentDailyCashOutRt() {
                        pAgentCodeIn = UcAgentVM.wAgentCodeIn
                        , pTranAgentList = TranAgentList.ToArray()
                        , pCashOut = ((new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? __CashOutAmount : UcAmount_DepositTypeVM.wAmount_Ttl * -1)
                        , pCashOutHKD = ((new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? __CashOutAmountHKD : UcAmount_DepositTypeVM.wAmountHKD_Ttl * -1)
                        , pCurrCode = ((new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? __CashOutCurrCode : UcAmount_DepositTypeVM.wCurrCode)
                        , pCustCName = UcCustomerVM.wCustCName
                        , pCustIDNo = wCustIDNo
                        , pIsTransfer = FinancialServiceType == "TRANSFER" ? 'Y' : 'N'
                    });

                    if ((_rtn.wRecordCount ?? 0) > 0) {

                        //if (FinancialServiceType == "WITHDRAWAL") {
                        //    //取款累計超過500萬彈出要戶主提示 (不數算存入數) OP#38846
                        //    if ((UcAmountVM.wAmountHKD + _rtn.wLst.FirstOrDefault().wOutAmountHKD) > 5000000) {
                        //        ShowDialogMessage(string.Concat(Lang.txtWarningCashOutOverDailyLimit_500,
                        //            "\r\n",
                        //            string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_Out, (_rtn.wLst.FirstOrDefault().wOutAmountHKD / 10000).ToString(ConstantString.STR_AMT_FORMAT)),
                        //            "\r\n",
                        //            string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_In, (_rtn.wLst.FirstOrDefault().wInAmountHKD / 10000).ToString(ConstantString.STR_AMT_FORMAT)),
                        //            "\r\n",
                        //            string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_Diff, ((_rtn.wLst.FirstOrDefault().wInAmountHKD - _rtn.wLst.FirstOrDefault().wOutAmountHKD) / 10000).ToString(ConstantString.STR_AMT_FORMAT)),
                        //            "\r\n",
                        //            string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_Current
                        //            , ((FinancialServiceType == "WITHDRAWAL") ? Lang.txtWithdrawal : Lang.txtDeposit)
                        //            , (((FinancialServiceType == "WITHDRAWAL") ? UcAmountVM.wAmountHKD : UcAmount_DepositTypeVM.wAmountHKD_Ttl) / 10000).ToString(ConstantString.STR_AMT_FORMAT)))
                        //            , DialogType.Warning);
                        //    }
                        //}

                        if (_rtn.wLst.FirstOrDefault().wIsShowAlert == "Y") {
                            IsWithdraw = true;
                            __dailyCashOutAmt = _rtn.wLst.FirstOrDefault().wOutAmountHKD;
                            __dailyCashInAmt = _rtn.wLst.FirstOrDefault().wInAmountHKD;
                            //string _DailyLimitWarningMsg = "";
                            //string _DailyLimitWarningMsg2 = "";
                            //switch (_rtn.wLst.FirstOrDefault().wType) {
                            //    case "1":
                            //        _DailyLimitWarningMsg = Lang.txtWarningCashOutOverDailyLimitDtl_Case1;
                            //        break;
                            //    case "2":
                            //        _DailyLimitWarningMsg = Lang.txtWarningCashOutOverDailyLimitDtl_Case2;
                            //        break;
                            //    case "3":
                            //        _DailyLimitWarningMsg = Lang.txtWarningCashOutOverDailyLimitDtl_Case3;
                            //        break;
                            //    case "4":
                            //        _DailyLimitWarningMsg = Lang.txtWarningCashOutOverDailyLimitDtl_Case4;
                            //        break;
                            //    default:
                            //        _DailyLimitWarningMsg = Lang.txtWarningCashOutOverDailyLimitDtl_Case4;
                            //        break;
                            //}

                            //if (_rtn.wLst.FirstOrDefault().wType != "4") {
                            //    _DailyLimitWarningMsg2 = string.Concat(
                            //    "\r\n",
                            //    string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_MD, _rtn.wLst.FirstOrDefault().wMDCName, _rtn.wLst.FirstOrDefault().wMDTel),
                            //    "\r\n",
                            //    string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_VIP, _rtn.wLst.FirstOrDefault().wVIPCName, _rtn.wLst.FirstOrDefault().wVIPTel));
                            //}

                            if (!CreatePopup(typeof(View.Popup.PopupMessageConfirmCashOutView), "", new MessageModel() {
                                dialogType = DialogType.Warning
                                , pMessage = string.Concat(_rtn.wLst.FirstOrDefault().wAlertHeader,
                                "\r\n",
                                string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_Out, (_rtn.wLst.FirstOrDefault().wOutAmountHKD / 10000).ToString(ConstantString.STR_AMT_FORMAT)),
                                "\r\n",
                                string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_In, (_rtn.wLst.FirstOrDefault().wInAmountHKD / 10000).ToString(ConstantString.STR_AMT_FORMAT)),
                                "\r\n",
                                //string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_Bal
                                //    , ((((_rtn.wLst.FirstOrDefault().wDailyLimit) - ((new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? UcAmountVM.wAmountHKD : UcAmount_DepositTypeVM.wAmountHKD_Ttl)) / 10000) * -1).ToString(ConstantString.STR_AMT_FORMAT)),
                                //"\r\n",
                                string.Format(Lang.txtWarningCashOutOverDailyLimitDtl_Current
                                    , ((FinancialServiceType == "WITHDRAWAL") ? Lang.txtWithdrawal : (FinancialServiceType == "TRANSFER") ? Lang.txtTransfer : Lang.txtDeposit)
                                    , (((new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? __CashOutAmountHKD : UcAmount_DepositTypeVM.wAmountHKD_Ttl) / 10000).ToString(ConstantString.STR_AMT_FORMAT)),
                                "\r\n",
                                "\r\n",
                                //_DailyLimitWarningMsg,
                                //_DailyLimitWarningMsg2,
                                "\r\n")
                            })) {
                                IsWithdraw = false;
                            }

                            if (!IsWithdraw) {
                                _jsonRequest = new WithdrawLimitSMSRequest();
                                _jsonRequest.pSMSType = "WITHDRAW_LIMIT";
                                _jsonRequest.pAgentCodeIn = UcAgentVM.wAgentCodeIn;
                                _jsonRequest.pRowID = 0;
                                _jsonRequest.pUUID = "";
                                _jsonRequest.pCageCName = LoginInfo.wCageCName;
                                _jsonRequest.pCageEName = LoginInfo.wCageEName;
                                _jsonRequest.pCompNo = UcCompanyVM.wCompNo;
                                _jsonRequest.pCageCodeIn = UcCompanyVM.wCageCodeIn;
                                _jsonRequest.pUpdBy = base.UpdateUserRid ?? 0;
                                _jsonRequest.pAuthBy = base.UpdateAuthRid ?? 0;
                                _jsonRequest.pCashOutAmt = (new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? __CashOutAmountHKD : UcAmount_DepositTypeVM.wAmountHKD_Ttl;
                                _jsonRequest.pDailyCashOutAmt = (decimal)10000000 + ((new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? ((__dailyCashOutAmt * -1) + __dailyCashInAmt) : ((__dailyCashInAmt * -1) + __dailyCashOutAmt));
                                _jsonRequest.pRemark = "";
                                _jsonRequest.pIsWithdraw = IsWithdraw;
                                //_jsonRequest.pDailyCashOutAmt = _rtn.wLst.FirstOrDefault().wOutAmountHKD;
                                _jsonRequest.pFinancialServiceType = FinancialServiceType;
                                _jsonRequest.pUpdDT = DateTime.UtcNow.AddHours(8);

                                pRt = new SendSunERPSMSResultRt();
                                pRt.RowID = 0;
                                pRt.CompNo = UcCompanyVM.wCompNo;
                                pRt.SMSType = "WITHDRAW_LIMIT";
                                pRt.ReferRID = UcAgentVM.AgentData.RowID;
                                pRt.UUID = "";
                                pRt.JsonRequest = JsonConvert.SerializeObject(_jsonRequest);
                                pRt.JsonContent = "";
                                pRt.RecStatus = "O";
                                pRt.CrtDT = DateTime.UtcNow.AddHours(8);
                                pRt.CrtBy = base.UpdateUserRid ?? 0;
                                pRt.UpdDT = DateTime.UtcNow.AddHours(8);
                                pRt.UpdBy = base.UpdateUserRid ?? 0;
                                pRt.Response = "";
                                pRt.Priority = 5;
                                pRt.ActionDT = DateTime.UtcNow.AddHours(8);

                                //SendSunERPSMSResultRp _u = await _repository.SendSunERPSMSResultAsync(pRt);

                                return;
                            }
                        }
                    }
                }

                TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
                pTCM.pGUID = TransferGuid;

                TransferModel pTM = new TransferModel();
                pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
                pTM.wDepositor = UcCustomerVM.wCustCName;
                //pTM.wIDNo = UcCustomerVM.CustomerData == null ? "" : UcCustomerVM.CustomerData.wIDNo;
                pTM.wIDNo = wCustIDNo;
                pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
                pTM.wSearchOverSea = AreaType == "O" ? 'Y' : 'N';
                pTM.wRemark = wRemark;
                pTM.wSMSRemark = wSysRemark;
                pTM.wRateBase = !Vis_ChipRtnRateType ? 'D' : ChipRtnRateType.First();
                pTM.wCanVoid = FinancialServiceType == "TRANSFER" ? 'N' : 'Y';
                pTM.wRollingBatchGuid = wRollingBatchGuid;
                pTM.wRollingCentreRefNo = wRollingCentreRefNo;
                pTM.wRollingCentrePlayType = wRollingCentrePlayType;
                pTM.wRollingAgentCodeIn = wRollingAgentCodeIn;
                pTM.wProgramCentreRID = wProgramCentreRID;
                pTM.wRequestRID = wRequestRID;
                pTM.wRequestSkipIVR = RequestDtl != null ? RequestDtl.HaveIVR : 'N';
                pTM.wCRMSkipAuth = _wCRMSkipAuth ? 'Y' : 'N'; // CRM 凍結SKIP 二次 OP#36973
                pTM.wCRMSkipIVR = _wCRMSkipIVR ? 'Y' : 'N'; // CRM 凍結SKIP IVR OP#36973
                //是否中了黑名單
                pTM.wIsBlackListTran = CheckIsBlackListTran(UcAgentVM.wAgentCodeIn, UcCustomerVM.wCustomerRID, UcCustomerVM.wCustCName);
                pTM.RollingDtl = RollingDtl;
                if (Vis_WithStore && (IsWithStore && Vis_WithStore)) {
                    pTM.wWithStore = 'Y';
                    pTM.wWinFirst = 'Y';
                }
                if (FinancialServiceType == "TRANSFER") {
                    pTM.wIsRecalStoreType = 'Y';
                }

                if (IsShowUCAmtDepositType) {
                    pTM.wIsFreeHandlingFee = IsFreeHandlingFee ? 'Y' : 'N';
                }

                if (UcAgentVM.AgentData != null && RollingApplication != null && UcAgentVM.AgentData.wIsCF_NON_STANDARD == 'Y') {
                    pTM.wAppRID = RollingApplication.RowID;
                }

                TransferModelExtend TCME = new TransferModelExtend();
                TCME.FinancialTranType = FinancialTranType;
                TCME.ActionType = FinancialActionType;
                int _tmpDtlCount = 1;

                //====================================================================
                int _SpecialTran = 1;
                int _Fm_CompNo = UcCompanyVM.wCompNo;
                string _Fm_CageCodeIn = UcCompanyVM.wCageCodeIn;
                string _Fm_Counter = LoginInfo.wCounter;
                decimal _Fm_Amount = UcAmountVM.wAmount;
                string _Fm_CurrCode = UcAmountVM.wCurrCode;
                decimal _Fm_FxRate = UcAmountVM.wFxRate;
                decimal _Fm_FxRateToHKD = UcAmountVM.wFxRate;

                int _To_CompNo = UcCompanyVM.wCompNo;
                string _To_CageCodeIn = UcCompanyVM.wCageCodeIn;
                string _To_Counter = LoginInfo.wCounter;
                decimal _To_Amount = UcAmountVM.wAmount;
                string _To_CurrCode = UcAmountVM.wCurrCode;
                decimal _To_FxRate = UcAmountVM.wFxRate;
                decimal _To_FxRateToHKD = UcAmountVM.wFxRate;

                string _Final_Remark = NotIncludeSysRemark ? wRemark : string.Concat(wRemark, "\r\n", wSysRemark);

                //暫存/未取必為WIN
                if (FinancialTranType == "IOUSTORE") {
                    _Fm_Amount = UcAmountVM.wAmount_Win;
                    _To_Amount = UcAmountVM.wAmount_Win;
                }

                //如果跨區
                if (AreaType == "O") {

                    _Fm_FxRate = wExchangeFxRate ?? 0;
                    _Fm_Amount = UcAmountVM.wAmount_Win;

                    _To_CompNo = UcAmountVM_To.wCompNo;
                    _To_CageCodeIn = UcAmountVM_To.wCageCodeIn;
                    _To_Counter = "1";

                    _To_Amount = UcAmountVM_To.wAmount_Win;
                    _To_CurrCode = UcAmountVM_To.wCurrCode;
                    _To_FxRate = UcAmountVM_To.wFxRate;
                    _To_FxRateToHKD = UcAmountVM_To.wFxRate;

                }

                //如果凍結存款, 因為可以凍全球, 要用貨幣搵返對應COMPNO,如果現場有區貨幣則現場
                //另外現場模擬 當地
                if (FinancialServiceType == "DEPOSIT" && FinancialTranType == "HOLD") {
                    if (!SysInfo.UcCompany.Where(q => q.wCompNo == LoginInfo.wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(_To_CurrCode)) {
                        _To_CageCodeIn = SysInfo.UcCompany.Where(q => q.wCurrCodeAvailable != null && q.wCurrCodeAvailable.Contains(_To_CurrCode)).FirstOrDefault().wCageCodeIn;
                        _To_CompNo = SysInfo.UcCompany.Where(q => q.wCageCodeIn == _To_CageCodeIn).Select(s => s.wCompNo).FirstOrDefault();
                        _Fm_CompNo = _To_CompNo;
                        _Fm_CageCodeIn = _To_CageCodeIn;

                        _Fm_Counter = _To_Counter = "1";

                        pTM.wCompNo = _To_CompNo;
                        pTM.wCageCodeIn = _To_CageCodeIn;
                        pTM.wCounter = "1";
                    }
                }

                //*******************************************************
                // 提單提全部, 回部份M
                // 月息單
                // 股本卡
                // 以上需要先存卡,再用存卡做後續部份...需要使用TRAN 2.....
                //*******************************************************
                // 內部卡轉帳
                // 要跳過SP 內部數
                // 所以改為獨立做...TRAN 1 TRAN 2....
                //*******************************************************
                // 自己轉自己, 因為SP 處理唔到...
                // 原因為其他TRAN 當中會有多餘自己轉自己記錄
                // 所以最後會FILTER 走...
                // 最後做法為,介面加入Tran 2
                //*******************************************************
                // 回M分日月RATE如同時回罰息
                // 罰息為日RATE
                // 需要分開處理
                //
                // 2016-0921加入
                // 其他貨幣回月RATE M單
                // 做法為 統一以日RATE 轉為HKD 再用月RATE 轉成M單貨幣
                //*******************************************************
                // 暫存未取 SP 存回為正數,實際為負數
                // Save 時SP要再處理(SetTransferCentre)
                //*******************************************************

                //==============================================================================================================

                #region Gen From Record

                /*
                 *  轉帳 只可能為存卡 WIN
                 * ------------------------- 
                 *  提款 
                 *    
                 * 1. 提卡 有CompNo
                 * 2. 提卡 冇CompNo SP自動搵mAgentBal 
                 * 3. 提單
                 * 4. 提 CAPITAL (M,S,F,H)
                 * -------------------------
                 * 
                 * 存款 只可能為CASH
                 * 
                 */

                switch (FinancialServiceType) {
                    case "TRANSFER":
                    case "WITHDRAWAL":
                        switch (FinancialTranType) {
                            case "CHIPB":
                                #region Chip B 
                                if (wTotalWithDraw > 0) {
                                    //Base on User assign to input compno
                                    // 提卡 User Assign
                                    foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                                        if (IsAutoAdjust || (IsWithStore && Vis_WithStore)) {
                                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                                TranID = 1,
                                                DtlID = _tmpDtlCount,
                                                wTranSeq = _tmpDtlCount,
                                                wTransferTranType = TransferTranType.FROM,
                                                wTransferType = TransferType.CHIP,
                                                RowID = 0,
                                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                wType = "B",
                                                wCompNo = item.wCompNo,
                                                wCageCodeIn = item.wCageCodeIn,
                                                wCounter = item.wCounter,
                                                wAmount = item.wWithdrawAmt ?? 0,
                                                wCurrCode = _Fm_CurrCode,
                                                wFxRate = _Fm_FxRate,
                                                wFxRateToHKD = _Fm_FxRateToHKD,
                                                wRefNo = "",
                                                wRemark = _Final_Remark,
                                                wSysRemark = wSysRemark_Org,
                                                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "" }
                                            });

                                            _tmpDtlCount++;

                                        } else {

                                            if (item.wWithdrawAmt_Store > 0) {
                                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                                    TranID = 1,
                                                    DtlID = _tmpDtlCount,
                                                    wTranSeq = _tmpDtlCount,
                                                    wTransferTranType = TransferTranType.FROM,
                                                    wTransferType = TransferType.CHIP,
                                                    RowID = 0,
                                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                    wType = "B",
                                                    wCompNo = item.wCompNo,
                                                    wCageCodeIn = item.wCageCodeIn,
                                                    wCounter = item.wCounter,
                                                    wAmount = item.wWithdrawAmt_Store ?? 0,
                                                    wCurrCode = _Fm_CurrCode,
                                                    wFxRate = _Fm_FxRate,
                                                    wFxRateToHKD = _Fm_FxRateToHKD,
                                                    wRefNo = "",
                                                    wRemark = _Final_Remark,
                                                    wSysRemark = wSysRemark_Org,
                                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                                });

                                                _tmpDtlCount++;
                                            }

                                            if (item.wWithdrawAmt_Store_CC > 0) {
                                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                                    TranID = 1,
                                                    DtlID = _tmpDtlCount,
                                                    wTranSeq = _tmpDtlCount,
                                                    wTransferTranType = TransferTranType.FROM,
                                                    wTransferType = TransferType.CHIP,
                                                    RowID = 0,
                                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                    wType = "B",
                                                    wCompNo = item.wCompNo,
                                                    wCageCodeIn = item.wCageCodeIn,
                                                    wCounter = item.wCounter,
                                                    wAmount = item.wWithdrawAmt_Store_CC ?? 0,
                                                    wCurrCode = _Fm_CurrCode,
                                                    wFxRate = _Fm_FxRate,
                                                    wFxRateToHKD = _Fm_FxRateToHKD,
                                                    wRefNo = "",
                                                    wRemark = _Final_Remark,
                                                    wSysRemark = wSysRemark_Org,
                                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_CC" }
                                                });

                                                _tmpDtlCount++;
                                            }

                                            if (item.wWithdrawAmt_Store_CH > 0) {
                                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                                    TranID = 1,
                                                    DtlID = _tmpDtlCount,
                                                    wTranSeq = _tmpDtlCount,
                                                    wTransferTranType = TransferTranType.FROM,
                                                    wTransferType = TransferType.CHIP,
                                                    RowID = 0,
                                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                    wType = "B",
                                                    wCompNo = item.wCompNo,
                                                    wCageCodeIn = item.wCageCodeIn,
                                                    wCounter = item.wCounter,
                                                    wAmount = item.wWithdrawAmt_Store_CH ?? 0,
                                                    wCurrCode = _Fm_CurrCode,
                                                    wFxRate = _Fm_FxRate,
                                                    wFxRateToHKD = _Fm_FxRateToHKD,
                                                    wRefNo = "",
                                                    wRemark = _Final_Remark,
                                                    wSysRemark = wSysRemark_Org,
                                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_CH" }
                                                });

                                                _tmpDtlCount++;
                                            }

                                            if (item.wWithdrawAmt_Win_R > 0) {
                                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                                    TranID = 1,
                                                    DtlID = _tmpDtlCount,
                                                    wTranSeq = _tmpDtlCount,
                                                    wTransferTranType = TransferTranType.FROM,
                                                    wTransferType = TransferType.CHIP,
                                                    RowID = 0,
                                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                    wType = "B",
                                                    wCompNo = item.wCompNo,
                                                    wCageCodeIn = item.wCageCodeIn,
                                                    wCounter = item.wCounter,
                                                    wAmount = item.wWithdrawAmt_Win_R ?? 0,
                                                    wCurrCode = _Fm_CurrCode,
                                                    wFxRate = _Fm_FxRate,
                                                    wFxRateToHKD = _Fm_FxRateToHKD,
                                                    wRefNo = "",
                                                    wRemark = _Final_Remark,
                                                    wSysRemark = wSysRemark_Org,
                                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "WIN_R" }
                                                });

                                                _tmpDtlCount++;
                                            }

                                            if (item.wWithdrawAmt_Win_C > 0) {
                                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                                    TranID = 1,
                                                    DtlID = _tmpDtlCount,
                                                    wTranSeq = _tmpDtlCount,
                                                    wTransferTranType = TransferTranType.FROM,
                                                    wTransferType = TransferType.CHIP,
                                                    RowID = 0,
                                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                    wType = "B",
                                                    wCompNo = item.wCompNo,
                                                    wCageCodeIn = item.wCageCodeIn,
                                                    wCounter = item.wCounter,
                                                    wAmount = item.wWithdrawAmt_Win_C ?? 0,
                                                    wCurrCode = _Fm_CurrCode,
                                                    wFxRate = _Fm_FxRate,
                                                    wFxRateToHKD = _Fm_FxRateToHKD,
                                                    wRefNo = "",
                                                    wRemark = _Final_Remark,
                                                    wSysRemark = wSysRemark_Org,
                                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "WIN_C" }
                                                });

                                                _tmpDtlCount++;
                                            }

                                            if (item.wWithdrawAmt_Win > 0) {
                                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                                    TranID = 1,
                                                    DtlID = _tmpDtlCount,
                                                    wTranSeq = _tmpDtlCount,
                                                    wTransferTranType = TransferTranType.FROM,
                                                    wTransferType = TransferType.CHIP,
                                                    RowID = 0,
                                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                    wType = "B",
                                                    wCompNo = item.wCompNo,
                                                    wCageCodeIn = item.wCageCodeIn,
                                                    wCounter = item.wCounter,
                                                    wAmount = item.wWithdrawAmt_Win ?? 0,
                                                    wCurrCode = _Fm_CurrCode,
                                                    wFxRate = _Fm_FxRate,
                                                    wFxRateToHKD = _Fm_FxRateToHKD,
                                                    wRefNo = "",
                                                    wRemark = _Final_Remark,
                                                    wSysRemark = wSysRemark_Org,
                                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "WIN" }
                                                });

                                                _tmpDtlCount++;
                                            }
                                        }


                                    }
                                } else {

                                    //月RATE 回M 同時 回息
                                    if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmount_Win > 0) {

                                        decimal __tmpRtnCapital = 0;
                                        decimal __tmpRtnPenalty = 0;

                                        __tmpRtnCapital = UcAmountVM_To.wAmount_Win / wExchangeFxRate ?? 1;
                                        __tmpRtnPenalty = UcAmountVM.wAmount_Win - __tmpRtnCapital;

                                        if (__tmpRtnCapital > 0) {
                                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                                TranID = 1,
                                                DtlID = _tmpDtlCount,
                                                wTranSeq = _tmpDtlCount,
                                                wTransferTranType = TransferTranType.FROM,
                                                wTransferType = TransferType.CHIP,
                                                RowID = 0,
                                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                wType = "B",
                                                wCompNo = 0,
                                                wCageCodeIn = "",
                                                wCounter = "",
                                                wAmount = __tmpRtnCapital,
                                                wCurrCode = _Fm_CurrCode,
                                                wFxRate = _Fm_FxRate,
                                                wFxRateToHKD = _Fm_FxRateToHKD,
                                                wRefNo = "",
                                                wRemark = _Final_Remark,
                                                wSysRemark = wSysRemark_Org,
                                                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "" }
                                            });

                                            _tmpDtlCount++;
                                        }

                                        if (__tmpRtnPenalty > 0) {
                                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                                TranID = 2,
                                                DtlID = _tmpDtlCount,
                                                wTranSeq = _tmpDtlCount,
                                                wTransferTranType = TransferTranType.FROM,
                                                wTransferType = TransferType.CHIP,
                                                RowID = 0,
                                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                                wType = "B",
                                                wCompNo = 0,
                                                wCageCodeIn = "",
                                                wCounter = "",
                                                wAmount = __tmpRtnPenalty,
                                                wCurrCode = _Fm_CurrCode,
                                                wFxRate = wPen_ExchangeFxRate ?? 1,
                                                wFxRateToHKD = _Fm_FxRateToHKD,
                                                wRefNo = "",
                                                wRemark = _Final_Remark,
                                                wSysRemark = wSysRemark_Org,
                                                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "" }
                                            });

                                            _tmpDtlCount++;
                                        }

                                    } else {
                                        //Comp No 0 Cal in SP
                                        // 提卡 (沒有COMPNO) 
                                        pTM.TransferDtl.Add(new TransferModelDtl() {
                                            TranID = 1,
                                            DtlID = _tmpDtlCount,
                                            wTranSeq = _tmpDtlCount,
                                            wTransferTranType = TransferTranType.FROM,
                                            wTransferType = TransferType.CHIP,
                                            RowID = 0,
                                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                            wType = "B",
                                            wCompNo = 0,
                                            wCageCodeIn = "",
                                            wCounter = "",
                                            wAmount = _Fm_Amount,
                                            wCurrCode = _Fm_CurrCode,
                                            wFxRate = _Fm_FxRate,
                                            wFxRateToHKD = _Fm_FxRateToHKD,
                                            wRefNo = "",
                                            wRemark = _Final_Remark,
                                            wSysRemark = wSysRemark_Org,
                                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "" }
                                        });

                                        _tmpDtlCount++;
                                    }
                                }

                                #endregion
                                break;
                            case "CHIPI":
                                #region Chip I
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
                                        wType = "I",
                                        wCompNo = item.wCompNo,
                                        wCageCodeIn = item.wCageCodeIn,
                                        wCounter = item.wCounter,
                                        wAmount = item.wWithdrawAmt ?? 0,
                                        wCurrCode = _Fm_CurrCode,
                                        wFxRate = _Fm_FxRate,
                                        wFxRateToHKD = _Fm_FxRateToHKD,
                                        wRefNo = item.wRefNo,
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = item.wStoreType, wIOURefNo = item.wIOURefNo, wTtlAmt = item.wCashChip }
                                    });

                                    _tmpDtlCount++;
                                }

                                // 提單提全部而回M 不足, 需要加入存卡
                                if (FinancialActionType == "REPAYMENT") {

                                    decimal _RepaymentAmt = Repayment_Full_Data.Where(q => q.wInputIOURtnAmt > 0 || q.wInputPenaltyRtnAmt > 0).Sum(s => s.wInputIOURtnAmt + s.wInputPenaltyRtnAmt) ?? 0;

                                    if (_Fm_Amount != _RepaymentAmt) {
                                        pTM.TransferDtl.Add(new TransferModelDtl() {
                                            TranID = 2,
                                            DtlID = _tmpDtlCount,
                                            wTranSeq = _tmpDtlCount,
                                            wTransferTranType = TransferTranType.TO,
                                            wTransferType = TransferType.CHIP,
                                            RowID = 0,
                                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                            wType = "B",
                                            wCompNo = _To_CompNo,
                                            wCageCodeIn = _To_CageCodeIn,
                                            wCounter = _To_Counter,
                                            wAmount = _Fm_Amount - _RepaymentAmt,
                                            wCurrCode = _To_CurrCode,
                                            wFxRate = _To_FxRate,
                                            wFxRateToHKD = _To_FxRateToHKD,
                                            wRefNo = "",
                                            wRemark = _Final_Remark,
                                            wSysRemark = wSysRemark_Org,
                                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "WIN" }
                                        });

                                        _tmpDtlCount++;
                                    }
                                }

                                #endregion
                                break;
                            case "MTHINTEREST":
                                #region MTHINTEREST                                
                                foreach (GetCapitalTran_ByAgent_MthResult item in Capital_Mth_Data.Where(q => q.wWithdrawAmt > 0)) {

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CAPITAL,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "M",
                                        wCompNo = item.wCompNo,
                                        wCageCodeIn = item.wCageCodeIn,
                                        wCounter = item.wCounter,
                                        wAmount = item.wWithdrawAmt ?? 0,
                                        wCurrCode = _Fm_CurrCode,
                                        wFxRate = _Fm_FxRate,
                                        wFxRateToHKD = _Fm_FxRateToHKD,
                                        wRefNo = item.wRefNo,
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        CapitalDtl = new CapitalTranDtl() {
                                            DtlID = _tmpDtlCount
                                            ,
                                            wTtlAmt = item.wAmount
                                        }
                                    });

                                    _tmpDtlCount++;
                                }

                                //如果提月息 回M/現金/存股本/凍M 要先存卡
                                //之後TRAN 2先做 提卡 再 後續
                                if (new string[] { "CASH", "REPAYMENT", "MTHINTEREST", "CAPITAL", "FREEZE" }.Contains(FinancialActionType)) {
                                    if (UcAmountVM.wAmount > 0) {
                                        pTM.TransferDtl.Add(new TransferModelDtl() {
                                            TranID = 1,
                                            DtlID = _tmpDtlCount,
                                            wTranSeq = _tmpDtlCount,
                                            wTransferTranType = TransferTranType.TO,
                                            wTransferType = TransferType.CHIP,
                                            RowID = 0,
                                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                            wType = "B",
                                            wCompNo = _Fm_CompNo,
                                            wCageCodeIn = _Fm_CageCodeIn,
                                            wCounter = _Fm_Counter,
                                            wAmount = UcAmountVM.wAmount,
                                            wCurrCode = _Fm_CurrCode,
                                            wFxRate = _Fm_FxRate,
                                            wFxRateToHKD = _Fm_FxRateToHKD,
                                            wRefNo = "",
                                            wRemark = _Final_Remark,
                                            wSysRemark = wSysRemark_Org,
                                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                        });

                                        _tmpDtlCount++;
                                    }
                                }

                                #endregion
                                break;
                            case "CAPITAL":
                                #region Store                                
                                foreach (GetCapitalTran_ByAgent_StoreResult item in Capital_Store_Data.Where(q => q.wWithdrawAmt > 0)) {

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CAPITAL,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = _Fm_CurrCode == "HKD" ? "S" : "C",
                                        wCompNo = item.wCompNo,
                                        wCageCodeIn = item.wCageCodeIn,
                                        wCounter = item.wCounter,
                                        wAmount = item.wWithdrawAmt ?? 0,
                                        wCurrCode = _Fm_CurrCode,
                                        wFxRate = _Fm_FxRate,
                                        wFxRateToHKD = _Fm_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        CapitalDtl = new CapitalTranDtl() { DtlID = _tmpDtlCount }
                                    });

                                    _tmpDtlCount++;
                                }

                                //如果提股本 回M/現金/存股本/凍M 要先存卡
                                //之後TRAN 2先做 提卡 再 後續
                                if (new string[] { "CASH", "REPAYMENT", "MTHINTEREST", "CAPITAL", "FREEZE" }.Contains(FinancialActionType)) {
                                    if (UcAmountVM.wAmount > 0) {
                                        pTM.TransferDtl.Add(new TransferModelDtl() {
                                            TranID = 1,
                                            DtlID = _tmpDtlCount,
                                            wTranSeq = _tmpDtlCount,
                                            wTransferTranType = TransferTranType.TO,
                                            wTransferType = TransferType.CHIP,
                                            RowID = 0,
                                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                            wType = "B",
                                            wCompNo = _Fm_CompNo,
                                            wCageCodeIn = _Fm_CageCodeIn,
                                            wCounter = _Fm_Counter,
                                            wAmount = UcAmountVM.wAmount,
                                            wCurrCode = _Fm_CurrCode,
                                            wFxRate = _Fm_FxRate,
                                            wFxRateToHKD = _Fm_FxRateToHKD,
                                            wRefNo = "",
                                            wRemark = _Final_Remark,
                                            wSysRemark = wSysRemark_Org,
                                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                        });

                                        _tmpDtlCount++;
                                    }
                                }

                                #endregion
                                break;
                            case "FREEZE":
                                #region Freeze                                
                                foreach (GetCapitalTran_ByAgent_FreezeResult item in Capital_Freeze_Data.Where(q => q.wWithdrawAmt > 0)) {

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CAPITAL,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "F",
                                        wCompNo = UcCompanyVM.wCompNo,
                                        wCageCodeIn = UcCompanyVM.wCageCodeIn,
                                        wCounter = "1",
                                        wAmount = item.wWithdrawAmt ?? 0,
                                        wCurrCode = _Fm_CurrCode,
                                        wFxRate = _Fm_FxRate,
                                        wFxRateToHKD = _Fm_FxRateToHKD,
                                        wRefNo = item.wRefNo,
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        CapitalDtl = new CapitalTranDtl() {
                                            DtlID = _tmpDtlCount
                                            ,
                                            wIOURefNo = item.wIOURefNo
                                            ,
                                            wIOURid = item.wIOURid ?? 0
                                            ,
                                            wIOUType = item.wIOUType
                                            ,
                                            wMType = item.wIOUType
                                        }
                                    });

                                    _tmpDtlCount++;
                                }

                                //如果提月息 回M/現金/存股本/凍M 要先存卡
                                //之後TRAN 2先做 提卡 再 後續
                                if (new string[] { "CASH", "REPAYMENT", "MTHINTEREST", "CAPITAL", "FREEZE" }.Contains(FinancialActionType)) {
                                    if (UcAmountVM.wAmount > 0) {
                                        pTM.TransferDtl.Add(new TransferModelDtl() {
                                            TranID = 1,
                                            DtlID = _tmpDtlCount,
                                            wTranSeq = _tmpDtlCount,
                                            wTransferTranType = TransferTranType.TO,
                                            wTransferType = TransferType.CHIP,
                                            RowID = 0,
                                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                            wType = "B",
                                            wCompNo = _Fm_CompNo,
                                            wCageCodeIn = _Fm_CageCodeIn,
                                            wCounter = _Fm_Counter,
                                            wAmount = UcAmountVM.wAmount,
                                            wCurrCode = _Fm_CurrCode,
                                            wFxRate = _Fm_FxRate,
                                            wFxRateToHKD = _Fm_FxRateToHKD,
                                            wRefNo = "",
                                            wRemark = _Final_Remark,
                                            wSysRemark = wSysRemark_Org,
                                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                        });

                                        _tmpDtlCount++;
                                    }
                                }

                                break;
                            #endregion
                            case "HOLD":
                                #region Hold                                
                                foreach (GetCapitalTran_ByAgent_HoldResult item in Capital_Hold_Data.Where(q => q.wWithdrawAmt > 0)) {

                                    //如果解凍,要以當地解凍

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CAPITAL,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "H",
                                        wCompNo = item.wCompNo,
                                        wCageCodeIn = item.wCageCodeIn,
                                        wCounter = item.wCounter,
                                        wAmount = item.wWithdrawAmt ?? 0,
                                        wCurrCode = _Fm_CurrCode,
                                        wFxRate = _Fm_FxRate,
                                        wFxRateToHKD = _Fm_FxRateToHKD,
                                        wRefNo = item.wRefNo,
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        CapitalDtl = new CapitalTranDtl() {
                                            DtlID = _tmpDtlCount
                                            ,
                                            wTtlAmt = item.wAmount
                                        }
                                    });

                                    _tmpDtlCount++;
                                }
                                #endregion
                                break;
                            case "IOUSTORE":
                                #region IOUSTORE
                                foreach (GetIOUOutstandingByAgent_IOUStoreResult item in IOUStore_Data.Where(q => q.wIsChecked == "Y")) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.IOUSTORE,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "Y",
                                        wCompNo = item.wCompNo,
                                        wCageCodeIn = item.wCageCodeIn,
                                        wCounter = item.wCounter,
                                        wAmount = item.wAmount ?? 0,
                                        wCurrCode = _Fm_CurrCode,
                                        wFxRate = _Fm_FxRate,
                                        wFxRateToHKD = _Fm_FxRateToHKD,
                                        wRefNo = item.wRefNo,
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        IOUDtl = new IOUTranDtl() {
                                            DtlID = _tmpDtlCount
                                        }
                                    });

                                    _tmpDtlCount++;
                                }
                                #endregion
                                break;
                            case "GROUPM":
                                foreach (GetCapitalTran_ByAgent_GroupMResult item in Group_Marker_Data.Where(q => q.wWithdrawAmt > 0)) {

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CAPITAL,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "G",
                                        wCompNo = item.wCompNo,
                                        wCageCodeIn = item.wCageCodeIn,
                                        wCounter = item.wCounter,
                                        wAmount = item.wWithdrawAmt ?? 0,
                                        wCurrCode = _Fm_CurrCode,
                                        wFxRate = _Fm_FxRate,
                                        wFxRateToHKD = _Fm_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        CapitalDtl = new CapitalTranDtl() { DtlID = _tmpDtlCount }
                                    });

                                    _tmpDtlCount++;
                                }
                                break;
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
                            wType = FinancialActionType,
                            wCompNo = _Fm_CompNo,
                            wCageCodeIn = _Fm_CageCodeIn,
                            wCounter = _Fm_Counter,
                            //wAmount = UcAmountVM.wAmount + UcAmountVM.wAmount_Win 
                            wAmount = IsShowUCAmtDepositType ?
                                        UcAmount_DepositTypeVM.wAmount + UcAmount_DepositTypeVM.wAmount_Win + UcAmount_DepositTypeVM.wAmount_CashChip
                                        + UcAmount_DepositTypeVM.wAmount_Cheque + UcAmount_DepositTypeVM.wAmount_Commission + UcAmount_DepositTypeVM.wAmount_RemittanceTran
                                        : UcAmountVM.wAmount + UcAmountVM.wAmount_Win,
                            wCurrCode = IsShowUCAmtDepositType ? UcAmount_DepositTypeVM.wCurrCode : UcAmountVM.wCurrCode,
                            wFxRate = IsShowUCAmtDepositType ? UcAmount_DepositTypeVM.wFxRate : UcAmountVM.wFxRate,
                            wFxRateToHKD = IsShowUCAmtDepositType ? UcAmount_DepositTypeVM.wFxRate : UcAmountVM.wFxRate,
                            wRefNo = "",
                            wRemark = _Final_Remark,
                            wSysRemark = wSysRemark_Org,
                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                        });

                        _tmpDtlCount++;

                        #endregion
                        break;
                }

                #endregion

                //==============================================================================================================

                #region Gen To Record

                switch (FinancialServiceType) {

                    //存 - 存卡 | 存單 | Capital (M,S,F,H)
                    case "DEPOSIT":
                        switch (FinancialTranType) {
                            case "CHIPB":
                                #region Chip B

                                if (UcAmount_DepositTypeVM.wAmount > 0) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = UcAmount_DepositTypeVM.wAmount,
                                        wCurrCode = UcAmount_DepositTypeVM.wCurrCode,
                                        wFxRate = UcAmount_DepositTypeVM.wFxRate,
                                        wFxRateToHKD = UcAmount_DepositTypeVM.wFxRate,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                    });

                                    _tmpDtlCount++;
                                }

                                if (UcAmount_DepositTypeVM.wAmount_CashChip > 0) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = UcAmount_DepositTypeVM.wAmount_CashChip,
                                        wCurrCode = UcAmount_DepositTypeVM.wCurrCode,
                                        wFxRate = UcAmount_DepositTypeVM.wFxRate,
                                        wFxRateToHKD = UcAmount_DepositTypeVM.wFxRate,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_CC" }
                                    });

                                    _tmpDtlCount++;
                                }

                                if (UcAmount_DepositTypeVM.wAmount_Cheque > 0) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = UcAmount_DepositTypeVM.wAmount_Cheque,
                                        wCurrCode = UcAmount_DepositTypeVM.wCurrCode,
                                        wFxRate = UcAmount_DepositTypeVM.wFxRate,
                                        wFxRateToHKD = UcAmount_DepositTypeVM.wFxRate,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_CH" }
                                    });

                                    _tmpDtlCount++;
                                }

                                if (UcAmount_DepositTypeVM.wAmount_Commission > 0) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = UcAmount_DepositTypeVM.wAmount_Commission,
                                        wCurrCode = UcAmount_DepositTypeVM.wCurrCode,
                                        wFxRate = UcAmount_DepositTypeVM.wFxRate,
                                        wFxRateToHKD = UcAmount_DepositTypeVM.wFxRate,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "WIN_C" }
                                    });

                                    _tmpDtlCount++;
                                }

                                if (UcAmount_DepositTypeVM.wAmount_RemittanceTran > 0) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = UcAmount_DepositTypeVM.wAmount_RemittanceTran,
                                        wCurrCode = UcAmount_DepositTypeVM.wCurrCode,
                                        wFxRate = UcAmount_DepositTypeVM.wFxRate,
                                        wFxRateToHKD = UcAmount_DepositTypeVM.wFxRate,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "WIN_R" }
                                    });

                                    _tmpDtlCount++;
                                }

                                if (UcAmount_DepositTypeVM.wAmount_Win > 0) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = UcAmount_DepositTypeVM.wAmount_Win,
                                        wCurrCode = UcAmount_DepositTypeVM.wCurrCode,
                                        wFxRate = UcAmount_DepositTypeVM.wFxRate,
                                        wFxRateToHKD = UcAmount_DepositTypeVM.wFxRate,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "WIN" }
                                    });

                                    _tmpDtlCount++;
                                }

                                #endregion
                                break;
                            case "CHIPI":
                                #region Chip I

                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                    TranID = 1,
                                    DtlID = _tmpDtlCount,
                                    wTranSeq = _tmpDtlCount,
                                    wTransferTranType = TransferTranType.TO,
                                    wTransferType = TransferType.CHIP,
                                    RowID = 0,
                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                    wType = "I",
                                    wCompNo = _To_CompNo,
                                    wCageCodeIn = _To_CageCodeIn,
                                    wCounter = _To_Counter,
                                    wAmount = _To_Amount,
                                    wCurrCode = _To_CurrCode,
                                    wFxRate = _To_FxRate,
                                    wFxRateToHKD = _To_FxRateToHKD,
                                    wRefNo = wRefNo,
                                    wRemark = _Final_Remark,
                                    wSysRemark = wSysRemark_Org,
                                    //ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType, wIOURefNo = (wIOURefNo == null ? "" : wIOURefNo.wRefNo) },
                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType, wIOURefNo = (__ChipTranMappingDtlLst.Select(s => s.wRefNo).FirstOrDefault() ?? "") },
                                    ChipMapping = __ChipTranMappingDtlLst
                                });

                                _tmpDtlCount++;

                                #endregion
                                break;
                            case "MTHINTEREST":
                            case "CAPITAL":
                            case "HOLD":
                            case "GROUPM":
                                #region MTHINTEREST | CAPITAL | HOLD | GROUPM

                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                    TranID = 1,
                                    DtlID = _tmpDtlCount,
                                    wTranSeq = _tmpDtlCount,
                                    wTransferTranType = TransferTranType.TO,
                                    wTransferType = TransferType.CAPITAL,
                                    RowID = 0,
                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                    wType = FinancialTranType == "GROUPM" ? "G" : (FinancialTranType == "MTHINTEREST" ? "M" : (FinancialTranType == "CAPITAL" ? (_To_CurrCode == "HKD" ? "S" : "C") : "H")),
                                    wCompNo = _To_CompNo,
                                    wCageCodeIn = _To_CageCodeIn,
                                    wCounter = _To_Counter,
                                    wAmount = _To_Amount,
                                    wCurrCode = _To_CurrCode,
                                    wFxRate = _To_FxRate,
                                    wFxRateToHKD = _To_FxRateToHKD,
                                    wRefNo = wRefNo,
                                    wRemark = _Final_Remark,
                                    wSysRemark = wSysRemark_Org,
                                    CapitalDtl =
                                    FinancialTranType == "MTHINTEREST" ?
                                    new CapitalTranDtl() {
                                        DtlID = _tmpDtlCount
                                        ,
                                        wRate = wInterestRate
                                        ,
                                        wMIType = IswMIType ? "PHP_XIGANG" : ""
                                        ,
                                        wDayIssueInterest = wDayIssueInterest
                                        ,
                                        wInsertDate = UcDateVM_Insert.wDate
                                    } : FinancialTranType == "HOLD" ?
                                    new CapitalTranDtl() {
                                        DtlID = _tmpDtlCount
                                        ,
                                        wBPlayRefNo = wBPlayRefNo
                                        ,
                                        wForeignRefNo = wForeignRefNo
                                        ,
                                        wOperateRefNo = wOperateRefNo
                                        ,
                                        wIsInterest = wIsInterest
                                        ,
                                        wMIType = (wIsInterest_PJ == 'Y') ? "PJ_HOLD" : (wIsInterest_Store == 'Y') ? "STORE_HOLD" : ""
                                    } :
                                    new CapitalTranDtl() {
                                        DtlID = _tmpDtlCount,
                                        wInsertDate = UcDateVM_Insert.wDate
                                    }
                                });

                                _tmpDtlCount++;

                                #endregion
                                break;
                            case "FREEZE":
                                #region FREEZE
                                if (IOUAllowFreeze_Data != null) {
                                    foreach (GetIOUAllowFreeze_ByAgentResult item in IOUAllowFreeze_Data.Where(q => q.wFreezeAmt > 0)) {

                                        pTM.TransferDtl.Add(new TransferModelDtl() {
                                            TranID = 1,
                                            DtlID = _tmpDtlCount,
                                            wTranSeq = _tmpDtlCount,
                                            wTransferTranType = TransferTranType.TO,
                                            wTransferType = TransferType.CAPITAL,
                                            RowID = 0,
                                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                            wType = "F",
                                            wCompNo = _To_CompNo,
                                            wCageCodeIn = _To_CageCodeIn,
                                            wCounter = _To_Counter,
                                            wAmount = item.wFreezeAmt ?? 0,
                                            wCurrCode = _To_CurrCode,
                                            wFxRate = _To_FxRate,
                                            wFxRateToHKD = _To_FxRateToHKD,
                                            wRefNo = wRefNo,
                                            wRemark = _Final_Remark,
                                            wSysRemark = wSysRemark_Org,
                                            CapitalDtl = new CapitalTranDtl() {
                                                DtlID = _tmpDtlCount
                                                ,
                                                wIOURefNo = item.wRefNo
                                                ,
                                                wIOURid = item.wIOURid
                                                ,
                                                wIOUType = item.wIOUType
                                                ,
                                                wMType = item.wIOUType
                                            }
                                        });

                                        _tmpDtlCount++;

                                    }
                                }

                                #endregion
                                break;
                        }
                        break;
                    //提 - CASH |存卡 | 存單 | Capital (M,S,F,H) | IOU | SPIOU | IOUPENALTY
                    case "WITHDRAWAL":
                        switch (FinancialActionType) {
                            case "CHIPB":
                                #region CHIPB                                
                                if (UcAmountVM.wAmount > 0) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = UcAmountVM.wAmount,
                                        wCurrCode = _To_CurrCode,
                                        wFxRate = _To_FxRate,
                                        wFxRateToHKD = _To_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                    });

                                    _tmpDtlCount++;
                                }

                                if (UcAmountVM.wAmount_Win > 0 && FinancialTranType == "IOUSTORE") {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = 1,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = UcAmountVM.wAmount_Win,
                                        wCurrCode = _To_CurrCode,
                                        wFxRate = _To_FxRate,
                                        wFxRateToHKD = _To_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "WIN" }
                                    });

                                    _tmpDtlCount++;
                                }
                                #endregion
                                break;
                            case "CASH":
                            case "NNCHIP":
                                #region CASH | NNCHIP

                                // 提存卡
                                if (new string[] { "MTHINTEREST", "CAPITAL" }.Contains(FinancialTranType)) {
                                    _SpecialTran = 2;

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = _SpecialTran,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _Fm_CompNo,
                                        wCageCodeIn = _Fm_CageCodeIn,
                                        wCounter = _Fm_Counter,
                                        wAmount = _To_Amount,
                                        wCurrCode = _To_CurrCode,
                                        wFxRate = _To_FxRate,
                                        wFxRateToHKD = _To_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                    });

                                    _tmpDtlCount++;
                                }

                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                    TranID = _SpecialTran,
                                    DtlID = _tmpDtlCount,
                                    wTranSeq = _tmpDtlCount,
                                    wTransferTranType = TransferTranType.TO,
                                    wTransferType = TransferType.CASH,
                                    RowID = 0,
                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                    wType = FinancialActionType,
                                    wCompNo = _To_CompNo,
                                    wCageCodeIn = _To_CageCodeIn,
                                    wCounter = _To_Counter,
                                    wAmount = _To_Amount,
                                    wCurrCode = _To_CurrCode,
                                    wFxRate = _To_FxRate,
                                    wFxRateToHKD = _To_FxRateToHKD,
                                    wRefNo = "",
                                    wRemark = _Final_Remark,
                                    wSysRemark = wSysRemark_Org,
                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = ChipStoreType }
                                });

                                _tmpDtlCount++;

                                #endregion
                                break;
                            case "REPAYMENT":
                                #region REPAYMENT

                                // 提存卡
                                if (new string[] { "MTHINTEREST", "CAPITAL", "FREEZE" }.Contains(FinancialTranType)) {
                                    _SpecialTran = 2;

                                    decimal _RepaymentAmt = Repayment_Full_Data.Where(q => q.wInputIOURtnAmt > 0 || q.wInputPenaltyRtnAmt > 0).Sum(s => s.wInputIOURtnAmt + s.wInputPenaltyRtnAmt) ?? 0;

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = _SpecialTran,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _Fm_CompNo,
                                        wCageCodeIn = _Fm_CageCodeIn,
                                        wCounter = _Fm_Counter,
                                        wAmount = _RepaymentAmt,
                                        wCurrCode = _To_CurrCode,
                                        wFxRate = _To_FxRate,
                                        wFxRateToHKD = _To_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                    });

                                    _tmpDtlCount++;
                                }

                                //轉用韓人/澳人要封左呢段
                                //呢段作用為...舊月RATE 單只對應HKD 如果其他貨幣回M 單..要先作轉換
                                //用其他貨幣回月RATE M 單
                                //if (ChipRtnRateType == "M" && UcAmountVM.wCurrCode != "HKD" && UcAmountVM.wCurrCode != UcAmountVM_To.wCurrCode && FinancialTranType != "CHIPI") {

                                //    pTM.wWithStore = 'Y';
                                //    pTM.wDiffCurrRtnMRate = 'Y';
                                //    if (new string[] { "australia", "korea" }.Contains(LoginInfo.wLocation)) {
                                //        pTM.wHardCodeFlow1 = 'Y';
                                //    }

                                //    //改匯率
                                //    foreach (var item in pTM.TransferDtl) {
                                //        item.wFxRate = item.wFxRateToHKD;
                                //    }

                                //    decimal _RepaymentAmt = Math.Ceiling(UcAmountVM.wAmountHKD + UcAmountVM.wAmountHKD_Win);

                                //    pTM.TransferDtl.Add(new TransferModelDtl() {
                                //        TranID = 1,
                                //        DtlID = _tmpDtlCount,
                                //        wTranSeq = _tmpDtlCount,
                                //        wTransferTranType = TransferTranType.TO,
                                //        wTransferType = TransferType.CHIP,
                                //        RowID = 0,
                                //        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                //        wType = "B",
                                //        wCompNo = _Fm_CompNo,
                                //        wCageCodeIn = _Fm_CageCodeIn,
                                //        wCounter = _Fm_Counter,
                                //        wAmount = _RepaymentAmt,
                                //        wCurrCode = "HKD",
                                //        wFxRate = 1,　
                                //        wFxRateToHKD = 1,
                                //        wRefNo = "",
                                //        wRemark = _Final_Remark,
                                //        wSysRemark = wSysRemark_Org,
                                //        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                //    });

                                //    _tmpDtlCount++;

                                //    //對應SP寫死 
                                //    _SpecialTran = 3;

                                //    pTM.TransferDtl.Add(new TransferModelDtl() {
                                //        TranID = _SpecialTran,
                                //        DtlID = _tmpDtlCount,
                                //        wTranSeq = _tmpDtlCount,
                                //        wTransferTranType = TransferTranType.FROM,
                                //        wTransferType = TransferType.CHIP,
                                //        RowID = 0,
                                //        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                //        wType = "B",
                                //        wCompNo = _Fm_CompNo,
                                //        wCageCodeIn = _Fm_CageCodeIn,
                                //        wCounter = _Fm_Counter,
                                //        wAmount = _RepaymentAmt,
                                //        wCurrCode = "HKD",
                                //        wFxRate = 1 / _To_FxRate,
                                //        wFxRateToHKD = 1,
                                //        wRefNo = "",
                                //        wRemark = _Final_Remark,
                                //        wSysRemark = wSysRemark_Org,
                                //        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                //    });

                                //    _tmpDtlCount++;
                                //}

                                foreach (GetIOUOutstandingByAgentResult item in Repayment_Full_Data.Where(q => q.wInputIOURtnAmt > 0 || q.wInputPenaltyRtnAmt > 0)) {

                                    //月RATE 回M 同時 回息
                                    if (Vis_RtnPenalty && UcAmountVM_To_Penalty.wAmount_Win > 0) {

                                        if (item.wInputIOURtnAmt > 0) {
                                            // IOU | SPIOU
                                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                                TranID = 1,
                                                DtlID = _tmpDtlCount,
                                                wTranSeq = _tmpDtlCount,
                                                wTransferTranType = TransferTranType.TO,
                                                wTransferType = (item.wMType == "F" || item.wMType == "Y") ? TransferType.SPIOU : TransferType.IOU,
                                                RowID = 0,
                                                wAgentCodeIn = "",
                                                wType = item.wMType,
                                                wCompNo = 0,
                                                wCageCodeIn = "",
                                                wCounter = "",
                                                wAmount = item.wInputIOURtnAmt ?? 0,
                                                wPenalty = 0,
                                                wCurrCode = _To_CurrCode,
                                                wFxRate = _To_FxRate,
                                                wFxRateToHKD = _To_FxRateToHKD,
                                                wRefNo = item.wRefNo,
                                                wRemark = NotIncludeSysRemark ? wRemark : string.Concat(wRemark, "\r\n", item.wRemark),
                                                wSysRemark = item.wRemark,
                                                IOUDtl = new IOUTranDtl() {
                                                    DtlID = _tmpDtlCount,
                                                    wReturnType = RepaymentType,
                                                    wRateType = 'M'
                                                }
                                            });

                                            _tmpDtlCount++;
                                        }

                                        if (item.wInputPenaltyRtnAmt > 0) {
                                            // IOU | SPIOU
                                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                                TranID = 2,
                                                DtlID = _tmpDtlCount,
                                                wTranSeq = _tmpDtlCount,
                                                wTransferTranType = TransferTranType.TO,
                                                wTransferType = (item.wMType == "F" || item.wMType == "Y") ? TransferType.SPIOU : TransferType.IOU,
                                                RowID = 0,
                                                wAgentCodeIn = "",
                                                wType = item.wMType,
                                                wCompNo = 0,
                                                wCageCodeIn = "",
                                                wCounter = "",
                                                wAmount = 0,
                                                wPenalty = item.wInputPenaltyRtnAmt ?? 0,
                                                wCurrCode = _To_CurrCode,
                                                wFxRate = UcAmountVM_To_Penalty.wFxRate,
                                                wFxRateToHKD = UcAmountVM_To_Penalty.wFxRate,
                                                wRefNo = item.wRefNo,
                                                wRemark = NotIncludeSysRemark ? wRemark : string.Concat(wRemark, "\r\n", item.wRemark),
                                                wSysRemark = item.wRemark,
                                                IOUDtl = new IOUTranDtl() {
                                                    DtlID = _tmpDtlCount,
                                                    wReturnType = RepaymentType,
                                                    wRateType = 'D'
                                                }
                                            });

                                            _tmpDtlCount++;
                                        }

                                    } else {

                                        // IOU | SPIOU
                                        pTM.TransferDtl.Add(new TransferModelDtl() {
                                            TranID = _SpecialTran,
                                            DtlID = _tmpDtlCount,
                                            wTranSeq = _tmpDtlCount,
                                            wTransferTranType = TransferTranType.TO,
                                            wTransferType = (item.wMType == "F" || item.wMType == "Y") ? TransferType.SPIOU : TransferType.IOU,
                                            RowID = 0,
                                            wAgentCodeIn = "",
                                            wType = item.wMType,
                                            wCompNo = 0,
                                            wCageCodeIn = "",
                                            wCounter = "",
                                            wAmount = item.wInputIOURtnAmt ?? 0,
                                            wPenalty = item.wInputPenaltyRtnAmt ?? 0,
                                            wCurrCode = _To_CurrCode,
                                            wFxRate = _To_FxRate,
                                            wFxRateToHKD = _To_FxRateToHKD,
                                            wRefNo = item.wRefNo,
                                            wRemark = NotIncludeSysRemark ? wRemark : string.Concat(wRemark, "\r\n", item.wRemark),
                                            wSysRemark = item.wRemark,
                                            IOUDtl = new IOUTranDtl() {
                                                DtlID = _tmpDtlCount,
                                                wReturnType = RepaymentType,
                                                wRateType = 'D'
                                            }
                                        });
                                        _tmpDtlCount++;
                                    }

                                }

                                #endregion
                                break;
                            case "MTHINTEREST":
                            case "CAPITAL":
                                #region MTHINTEREST | Store 

                                // 提存卡
                                if (new string[] { "MTHINTEREST", "CAPITAL" }.Contains(FinancialTranType)) {
                                    _SpecialTran = 2;

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = _SpecialTran,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _Fm_CompNo,
                                        wCageCodeIn = _Fm_CageCodeIn,
                                        wCounter = _Fm_Counter,
                                        wAmount = _Fm_Amount,
                                        wCurrCode = _Fm_CurrCode,
                                        wFxRate = _Fm_FxRate,
                                        wFxRateToHKD = _Fm_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                    });

                                    _tmpDtlCount++;
                                }

                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                    TranID = _SpecialTran,
                                    DtlID = _tmpDtlCount,
                                    wTranSeq = _tmpDtlCount,
                                    wTransferTranType = TransferTranType.TO,
                                    wTransferType = TransferType.CAPITAL,
                                    RowID = 0,
                                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                    wType = FinancialActionType == "MTHINTEREST" ? "M" : (_To_CurrCode == "HKD" ? "S" : "C"),
                                    wCompNo = _To_CompNo,
                                    wCageCodeIn = _To_CageCodeIn,
                                    wCounter = _To_Counter,
                                    wAmount = _To_Amount,
                                    wCurrCode = _To_CurrCode,
                                    wFxRate = _To_FxRate,
                                    wFxRateToHKD = _To_FxRateToHKD,
                                    wRefNo = "",
                                    wRemark = _Final_Remark,
                                    wSysRemark = wSysRemark_Org,
                                    CapitalDtl = FinancialActionType == "MTHINTEREST" ?
                                    new CapitalTranDtl() {
                                        DtlID = _tmpDtlCount
                                        ,
                                        wRate = wInterestRate
                                        ,
                                        wMIType = IswMIType ? "PHP_XIGANG" : ""
                                        ,
                                        wDayIssueInterest = wDayIssueInterest
                                        ,
                                        wInsertDate = UcDateVM_Insert.wDate
                                    } :
                                    new CapitalTranDtl() {
                                        DtlID = _tmpDtlCount
                                    }
                                });

                                _tmpDtlCount++;

                                #endregion
                                break;
                            case "FREEZE":
                                #region FREEZE

                                // 提存卡
                                if (new string[] { "MTHINTEREST", "CAPITAL" }.Contains(FinancialTranType)) {
                                    _SpecialTran = 2;

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = _SpecialTran,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = _Fm_CompNo,
                                        wCageCodeIn = _Fm_CageCodeIn,
                                        wCounter = _Fm_Counter,
                                        wAmount = IOUAllowFreeze_Data.Where(q => q.wFreezeAmt > 0).Sum(s => s.wFreezeAmt) ?? 0,
                                        wCurrCode = _To_CurrCode,
                                        wFxRate = _To_FxRate,
                                        wFxRateToHKD = _To_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" }
                                    });

                                    _tmpDtlCount++;
                                }

                                foreach (GetIOUAllowFreeze_ByAgentResult item in IOUAllowFreeze_Data.Where(q => q.wFreezeAmt > 0)) {

                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = _SpecialTran,
                                        DtlID = _tmpDtlCount,
                                        wTranSeq = _tmpDtlCount,
                                        wTransferTranType = TransferTranType.TO,
                                        wTransferType = TransferType.CAPITAL,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "F",
                                        wCompNo = _To_CompNo,
                                        wCageCodeIn = _To_CageCodeIn,
                                        wCounter = _To_Counter,
                                        wAmount = item.wFreezeAmt ?? 0,
                                        wCurrCode = _To_CurrCode,
                                        wFxRate = _To_FxRate,
                                        wFxRateToHKD = _To_FxRateToHKD,
                                        wRefNo = "",
                                        wRemark = _Final_Remark,
                                        wSysRemark = wSysRemark_Org,
                                        CapitalDtl = new CapitalTranDtl() {
                                            DtlID = _tmpDtlCount
                                            ,
                                            wIOURefNo = item.wRefNo
                                            ,
                                            wIOURid = item.wIOURid
                                            ,
                                            wIOUType = item.wIOUType
                                            ,
                                            wMType = item.wIOUType
                                        }
                                    });

                                    _tmpDtlCount++;

                                }

                                #endregion
                                break;
                        }

                        break;
                    //轉 - 存卡 WIN
                    case "TRANSFER":
                        #region TRANSFER

                        if (IsStoreCard) {
                            _SpecialTran = 2;
                        }

                        foreach (TransferAgentModel item in TransferAgent_Data.Where(q => q.wAmount > 0)) {
                            //如果自己轉自己, 需要加入CASH OUT

                            if (item.wAgentCodeIn == UcAgentVM.wAgentCodeIn) {

                                //要Set 返wSelfTransfer = 'Y'

                                pTM.wSelfTransfer = 'Y';

                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                    //自己轉自己..用第二條TRAN
                                    TranID = _SpecialTran,
                                    DtlID = _tmpDtlCount,
                                    wTranSeq = _tmpDtlCount,
                                    wTransferTranType = TransferTranType.TO,
                                    wTransferType = TransferType.CHIP,
                                    RowID = 0,
                                    wAgentCodeIn = item.wAgentCodeIn,
                                    wType = "B",
                                    wCompNo = _To_CompNo,
                                    wCageCodeIn = _To_CageCodeIn,
                                    wCounter = _To_Counter,
                                    wAmount = item.wAmount,
                                    wCurrCode = _To_CurrCode,
                                    wFxRate = _To_FxRate,
                                    wFxRateToHKD = _To_FxRateToHKD,
                                    wRefNo = "",
                                    wRemark = NotIncludeSysRemark ? "" : item.wRemark,
                                    wSysRemark = wSysRemark_Org,
                                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" } //轉帳後一定係STORE_C
                                });

                                _tmpDtlCount++;
                            }

                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                //自己轉自己..用第二條TRAN 存
                                TranID = _SpecialTran + (item.wAgentCodeIn == UcAgentVM.wAgentCodeIn ? 2 : 0),
                                DtlID = _tmpDtlCount,
                                wTranSeq = _tmpDtlCount,
                                wTransferTranType = TransferTranType.TO,
                                wTransferType = TransferType.CHIP,
                                RowID = 0,
                                wAgentCodeIn = item.wAgentCodeIn,
                                wType = "B",
                                wCompNo = _To_CompNo,
                                wCageCodeIn = _To_CageCodeIn,
                                wCounter = _To_Counter,
                                wAmount = item.wAmount,
                                wCurrCode = _To_CurrCode,
                                wFxRate = _To_FxRate,
                                wFxRateToHKD = _To_FxRateToHKD,
                                wRefNo = "",
                                wRemark = NotIncludeSysRemark ? "" : item.wRemark,
                                wSysRemark = wSysRemark_Org,
                                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C" } //轉帳後一定係STORE_C
                            });
                            _tmpDtlCount++;
                        }
                        #endregion
                        break;
                }

                #endregion

                //==============================================================================================================

                pTCM.pTM = pTM;
                pTCM.pTME = TCME;

                // Option Handle EasyBet FundIn Request
                if (IsFlow && __isEnableEasybeyOneTimeSave == "Y") {
                    TransferModelExtend _TME = new TransferModelExtend();
                    switch (((FinancialCentreModel)ParamIn).bFlowCd) {
                        case "EasyBet":
                            _TME.wEasybetData = new EasybetDataModel() { wTelebetTranDtlRowID = wTelebetTranDtlRowID };
                            pTCM.pTME = _TME;
                            break;
                    }
                }

                if (IsFlow) {
                    if (pTCM.pTME == null) {
                        pTCM.pTME = new TransferModelExtend();
                    }
                    pTCM.pTME.FlowCd = ParamIn.bFlowCd;
                }

                if (ParamIn.bFlowCd == "EasyBetWallet") {
                    //賦值rowid 用於發送sms時取數
                    //if (pTCM.pTME == null) {
                    //    pTCM.pTME = new TransferModelExtend();
                    //}
                    pTCM.pTME.wTelebetWalletRowID = wTelebetWalletRowID;
                } else if (ParamIn.bFlowCd == "EasyBetWallet_V3") { //2018-11-14 R#52752  SCM V3 
                    //賦值rowid 用於發送sms時取數
                    //if (pTCM.pTME == null) {
                    //    pTCM.pTME = new TransferModelExtend();
                    //}
                    pTCM.pTME.wTelebetWalletRowID = wTelebetWalletRowID;
                    pTCM.pTME.ActionType = "CHIPB";//這個是動作，可以知道好E投錢包這次的操作，表示要update 到TelebetWalletTran的UUIDChipB
                } else if (ParamIn.bFlowCd == "SCMv3_EasyBet") {
                    pTCM.pTME.TelebetTranDtlRowID = wTelebetTranDtlRowID;
                    pTCM.pTME.wTelebetWalletRowID = wTelebetWalletRowID;
                    pTCM.pTME.ActionType = "CHIPB";//這個是動作，可以知道好E投錢包這次的操作，表示要update 到TelebetWalletTran的UUIDChipB
                    pTCM.pTME.IsFundInComplete = "Y";
                } else if (ParamIn.bFlowCd == "SCMv3_APlay") {
                    //if (pTCM.pTME == null) {
                    //    pTCM.pTME = new TransferModelExtend();
                    //}
                    pTCM.pTME.TelebetTranDtlRowID = wTelebetTranDtlRowID;
                    //pTCM.pTME.FlowCd = "SCMv3_APlay";
                    pTCM.pTME.ActionType = "CHIPB";//這個是動作，代表存卡錢
                    if (ParamIn.bType == "CHIPB_MARKER" && ((FinancialCentreModel)ParamIn).wFinancialServiceType == "TRANSFER") {
                        //是卡錢&出M是,第一步綜合理財不算完成

                    } else {
                        pTCM.pTME.IsFundInComplete = "Y";

                    }

                } else if (ParamIn.bFlowCd == "SCMv3_BPlay") {
                    if (FinancialTranType == "CHIPB" || FinancialTranType == "CHIPI") {
                        //if (pTCM.pTME == null) {
                        //    pTCM.pTME = new TransferModelExtend();
                        //}
                        //pTCM.pTME.FlowCd = "SCMv3_BPlay";
                        pTCM.pTME.FinancialTranType = FinancialTranType;
                        pTCM.pTME.BPlayRefRowID = _BPlayRefRowID;
                        pTCM.pTME.BPlayRefNo = wBPlayRefNo;
                        pTCM.pTME.TelebetTranDtlRowID = wTelebetTranDtlRowID;
                        pTCM.pTME.ActionType = "CHIPB";//這個是動作，代表存卡錢
                        pTCM.pTME.IsFundInComplete = "Y";
                    }
                }

                if (ParamIn.bFunctionCd == ViewModelCode.POKERCENTREDTL) {
                    if (pTCM.pTME == null) {
                        pTCM.pTME = new TransferModelExtend();
                    }
                    string[] _amt = ParamIn.bMsg.Split(';');
                    pTCM.pTME.CardCode = _amt[1];
                    pTCM.pTME.FlowCd = ViewModelCode.POKERCENTREDTL;
                    pTCM.pTME.PokerTranCentreRowID = ((ModelBase)ParamIn.bData).bRowID;
                    pTCM.pTME.RecType = ((ModelBase)ParamIn.bData).bType;
                }

                if (ParamIn.bFunctionCd == ViewModelCode.POKERAGENTROLLLST) {
                    if (pTCM.pTME == null) {
                        pTCM.pTME = new TransferModelExtend();
                    }
                    string[] _amt = ParamIn.bMsg.Split(';');
                    pTCM.pTME.CardCode = _amt[1];
                    pTCM.pTME.FlowCd = ViewModelCode.POKERAGENTROLLLST;
                    pTCM.pTME.PokerTranCentreRowID = ((ModelBase)ParamIn.bData).bRowID;
                    pTCM.pTME.RecType = ((ModelBase)ParamIn.bData).bType;
                }

                if (ParamIn.bFunctionCd == ViewModelCode.AGENTPROFILEHOLDCHIPTRANLST || (String.IsNullOrWhiteSpace(ParamIn.bFlowCd) && __DisplayType == FinancialDisplayType.HOLD_WITHDRAWAL)) {
                    if (pTCM.pTME == null) {
                        pTCM.pTME = new TransferModelExtend();
                    }
                    pTCM.pTME.FlowCd = ViewModelCode.AGENTPROFILEHOLDCHIPTRANLST;
                    pTCM.pTME.RefNo = ParamIn.bRefNo;
                }

                bool _RtnResult = Set_Transfer(ref pTCM, true, isPrint);

                if (_RtnResult) {
                    //if (new string[] { "TRANSFER", "DEPOSIT" }.Contains(FinancialServiceType)) {

                    //    StoreRepository _repository = new StoreRepository();
                    //    List<AgentListRt> AgentList = new List<AgentListRt>() { };

                    //    if (FinancialServiceType == "TRANSFER") {
                    //        foreach (TransferAgentModel item in TransferAgent_Data.Where(q => q.wAmount > 0)) {
                    //            AgentList.Add(new AgentListRt() { wAgentCodeIn = item.wAgentCodeIn });
                    //        }
                    //    } else {
                    //        AgentList.Add(new AgentListRt() { wAgentCodeIn = UcAgentVM.wAgentCodeIn });
                    //    }

                    //    GetUsrSMSTel_CountTelRp _rtn = await _repository.GetUsrSMSTel_CountTelAsync(new GetUsrSMSTel_CountTelRt() {
                    //        pTranAgentList = AgentList.ToArray()
                    //        , pUserLineGrp = LoginInfo.wLineGrp
                    //    });
                    //    string SMSNoticeMsg = "";
                    //    if (_rtn.wLst != null) {
                    //        foreach (GetUsrSMSTel_CountTelResult item in _rtn.wLst.Where(q => q.wTelCount == 0 && q.wExcludeSMSNotice == 'N')) {
                    //            SMSNoticeMsg += string.Format(Lang.global_msgSMSNotice, item.wAgentCode_Old) + "\r\n";
                    //        }
                    //        if (SMSNoticeMsg != "")
                    //            ShowMessage(DialogType.PopupInfo, SMSNoticeMsg, 6, false, Lang.global_msgInformationHeader);
                    //    }
                    //    //ShowMessage(DialogType.Warning, SMSNoticeMsg);
                    //}

                    //OP#38645 超出上限SMS
                    if (IsWithdraw) {
                        _jsonRequest = new WithdrawLimitSMSRequest();
                        _jsonRequest.pSMSType = "WITHDRAW_LIMIT";
                        _jsonRequest.pAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        _jsonRequest.pRowID = 0;
                        _jsonRequest.pUUID = "";
                        _jsonRequest.pCageCName = LoginInfo.wCageCName;
                        _jsonRequest.pCageEName = LoginInfo.wCageEName;
                        _jsonRequest.pCompNo = UcCompanyVM.wCompNo;
                        _jsonRequest.pCageCodeIn = UcCompanyVM.wCageCodeIn;
                        _jsonRequest.pUpdBy = base.UpdateUserRid ?? 0;
                        _jsonRequest.pAuthBy = wCashOutAuthRid ?? 0;
                        _jsonRequest.pCashOutAmt = (new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? __CashOutAmountHKD : UcAmount_DepositTypeVM.wAmountHKD_Ttl;
                        _jsonRequest.pRemark = wSysRemark_Org;
                        _jsonRequest.pIsWithdraw = IsWithdraw;
                        _jsonRequest.pDailyCashOutAmt = (decimal)10000000 + ((new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) ? ((__dailyCashOutAmt * -1) + __dailyCashInAmt) : ((__dailyCashInAmt * -1) + __dailyCashOutAmt));
                        _jsonRequest.pFinancialServiceType = FinancialServiceType;
                        _jsonRequest.pUpdDT = DateTime.UtcNow.AddHours(8);
                        //_jsonRequest.pDailyCashInAmt = __dailyCashInAmt + ((FinancialServiceType != "WITHDRAWAL")? UcAmount_DepositTypeVM.wAmountHKD_Ttl)

                        pRt = new SendSunERPSMSResultRt();
                        pRt.RowID = 0;
                        pRt.CompNo = UcCompanyVM.wCompNo;
                        pRt.SMSType = "WITHDRAW_LIMIT";
                        pRt.ReferRID = UcAgentVM.AgentData.RowID;
                        pRt.UUID = "";
                        pRt.JsonRequest = JsonConvert.SerializeObject(_jsonRequest);
                        pRt.JsonContent = "";
                        pRt.RecStatus = "O";
                        pRt.CrtDT = DateTime.UtcNow.AddHours(8);
                        pRt.CrtBy = base.UpdateUserRid ?? 0;
                        pRt.UpdDT = DateTime.UtcNow.AddHours(8);
                        pRt.UpdBy = base.UpdateUserRid ?? 0;
                        pRt.Response = "";
                        pRt.Priority = 5;
                        pRt.ActionDT = DateTime.UtcNow.AddHours(8);

                        StoreRepository _repository = new StoreRepository();
                        await _repository.SendSunERPSMSResultAsync(pRt);
                    }

                    if ((new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType)) && __CashOutAmountHKD >= 200000 && pTCM.IsByPassIVR) {
                        _jsonRequest = new WithdrawLimitSMSRequest();
                        _jsonRequest.pSMSType = "WITHDRAWAL_BYPASS_IVR";
                        _jsonRequest.pAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        _jsonRequest.pRowID = 0;
                        _jsonRequest.pUUID = "";
                        _jsonRequest.pCageCName = LoginInfo.wCageCName;
                        _jsonRequest.pCageEName = LoginInfo.wCageEName;
                        _jsonRequest.pCompNo = UcCompanyVM.wCompNo;
                        _jsonRequest.pCageCodeIn = UcCompanyVM.wCageCodeIn;
                        _jsonRequest.pUpdBy = base.UpdateUserRid ?? 0;
                        _jsonRequest.pAuthBy = pTM.wAuthBy;
                        _jsonRequest.pCashOutAmt = __CashOutAmountHKD;
                        _jsonRequest.pRemark = wSysRemark_Org;
                        _jsonRequest.pFinancialServiceType = FinancialServiceType;
                        _jsonRequest.pUpdDT = DateTime.UtcNow.AddHours(8);
                        _jsonRequest.pDepositor = UcCustomerVM.wCustCName;
                        //_jsonRequest.pDailyCashInAmt = __dailyCashInAmt + ((FinancialServiceType != "WITHDRAWAL")? UcAmount_DepositTypeVM.wAmountHKD_Ttl)

                        pRt = new SendSunERPSMSResultRt();
                        pRt.RowID = 0;
                        pRt.CompNo = UcCompanyVM.wCompNo;
                        pRt.SMSType = "WITHDRAWAL_BYPASS_IVR";
                        pRt.ReferRID = UcAgentVM.AgentData.RowID;
                        pRt.UUID = "";
                        pRt.JsonRequest = JsonConvert.SerializeObject(_jsonRequest);
                        pRt.JsonContent = "";
                        pRt.RecStatus = "O";
                        pRt.CrtDT = DateTime.UtcNow.AddHours(8);
                        pRt.CrtBy = base.UpdateUserRid ?? 0;
                        pRt.UpdDT = DateTime.UtcNow.AddHours(8);
                        pRt.UpdBy = base.UpdateUserRid ?? 0;
                        pRt.Response = "";
                        pRt.Priority = 5;
                        pRt.ActionDT = DateTime.UtcNow.AddHours(8);

                        StoreRepository _repository = new StoreRepository();
                        await _repository.SendSunERPSMSResultAsync(pRt);
                    }

                    if (FinancialTranType == "CAPITAL" && _Fm_CurrCode == "HKD")
                        BecomeShareHolderSMS();
                    __CustomerRID = pTCM.TransferCentreResult.FirstOrDefault().wCustomerRID.ToString();

                    if (LoginInfo.wIsCounter) {
                        //send message
                        switch (FinancialServiceType) {
                            case "WITHDRAWAL":
                            case "DEPOSIT":
                                SendMessage(pTCM.TransferCentreResult.FirstOrDefault().RowID, pTCM);
                                break;

                        }
                    }

                    if (_RtnResult && UcPhotoVM.NewPhoto) {
                        //Save Image
                        __SaveImage = true;
                        Save_Image();
                    }

                    if (IsPopup && _RtnResult && !__SaveImage) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        //PopupClose(_RtnResult);
                    }


                    if (isPrint) {
                        List<Base.BaseService.SetTransferCentreResult> _printLst = new List<Base.BaseService.SetTransferCentreResult>(pTCM.TransferCentreResult);
                        if (pTCM.pDismissedPrintOutTranIDLst != null && pTCM.pDismissedPrintOutTranIDLst.Count() > 0) {
                            _printLst = new List<Base.BaseService.SetTransferCentreResult>(pTCM.TransferCentreResult.Where(q => !pTCM.pDismissedPrintOutTranIDLst.Contains(q.TranID ?? 0)).ToList());
                        }

                        //方法裏有close
                        BasePrint(_printLst);
                        //LoadPrintData(pTCM.TransferCentreResult.FirstOrDefault().RowID ?? -1, pTCM.TransferCentreResult.FirstOrDefault().wTransferType.ToString());
                    } else {
                        Run_CloseCommand(true);
                    }
                }

                //Flow
                if (IsFlow && _RtnResult) {
                    //Input from Flow, Set default value
                    switch (ParamIn.bFlowCd) {
                        case "Telebet":
                        case "TelebetB":
                            List<GetChipTranDtlTelebetResult> _tmp = new List<GetChipTranDtlTelebetResult>();
                            foreach (var item in pTCM.TransferCentreResult.Where(s => s.wIsInternalTran == 'N' && s.wPrtPage == 1)) {
                                _tmp.Add(new GetChipTranDtlTelebetResult() {
                                    RowID = 0,
                                    wChipTranRid = item.RowID ?? 0,
                                    wTelebetTranRid = wTelebetRid,
                                    wTelebetSessionID = wTelebetSessionID
                                });
                            }

                            SetChipTranDtlTelebetRt _rt = new SetChipTranDtlTelebetRt();
                            _rt.pData = _tmp.ToArray();
                            _rt.bMainCompNo = LoginInfo.wCompNo;
                            SetChipTranDtlTelebet(_rt);

                            if ((FinancialTranType == "CHIPB" || FinancialTranType == "CHIPI") && ((FinancialCentreModel)ParamIn).bFlowCd == "TelebetB") {
                                List<ChipTranMappingDtl> _tmpBPlayMappingLst = new List<ChipTranMappingDtl>();
                                foreach (var item in pTCM.TransferCentreResult.Where(s => s.wIsInternalTran == 'N' && s.wPrtPage == 1)) {
                                    _tmpBPlayMappingLst.Add(new ChipTranMappingDtl() {
                                        RowID = 0,
                                        wChipTranRid = item.RowID ?? 0,
                                        wType = FinancialTranType == "CHIPB" ? "BPLAY" : "BPLAY_B",
                                        wRefRid = _BPlayRefRowID,
                                        wRefNo = wBPlayRefNo,
                                        RecordState = "I"
                                    });
                                }

                                SetChipTranMappingRt _chipMappingRt = new SetChipTranMappingRt();
                                _chipMappingRt.pData = _tmpBPlayMappingLst.ToArray();
                                _chipMappingRt.bMainCompNo = LoginInfo.wCompNo;
                                SetChipTranMapping(_chipMappingRt);
                            }
                            break;
                        case "PropsChip":
                            GetPropsChipTran_StoreResult _data = new GetPropsChipTran_StoreResult();
                            _data.RowID = ((FinancialCentreModel)ParamIn).wPropsChipRowID;
                            _data.wDate = LoginInfo.wInputDate ?? DateTime.Now;
                            _data.wShift = LoginInfo.wInputShift.First();
                            _data.wChipTranRid = pTCM.TransferCentreResult.Where(s => s.wIsInternalTran == 'N' && s.wPrtPage == 1).Select(s => s.RowID).FirstOrDefault() ?? 0;
                            _data.wResponseStatus = 'O';
                            _data.wUpdBy = base.UpdateUserRid ?? 0;

                            SetPropsChipTran(_data);

                            break;
                        case "SCMv3_PropsChip":
                            UpdateTelebetPropsChipTran(((FinancialCentreModel)ParamIn).wPropsChipRowID, pTCM.pGUID, (base.UpdateUserRid ?? 0));

                            break;
                        case "Telebet_V2":
                        case "TelebetB_V2":
                        case "EasyBet":
                            UpdateTelebetTranDtl(pTCM.pGUID);

                            break;
                        case "EasyBetWallet":
                            UpdateTelebetAgentWalletTran(pTCM.pGUID);
                            break;
                        case "EasyBetWallet_V3"://2018-11-14 R#52752  SCM V3 
                            SetProcessTelebetWalletTranComplete(((FinancialCentreModel)ParamIn).wTelebetWalletUUID);
                            break;
                        case "SCMv3_EasyBet":
                            SCMv3EasyBetApprovalFundInComplete(wTelebetTranDtlRowID, ((FinancialCentreModel)ParamIn).wTelebetWalletUUID, UcAgentVM.wAgentCodeIn);
                            break;
                        //2018-07-31 OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wGuid)
                        /*IVR_Chip_WithDrawal
                        IVR_Chip_transfer
                        IVR_ChipB_Roll*/
                        case "IVR_Chip_WithDrawal":
                        case "IVR_Chip_transfer":
                        case "IVR_ChipB_Roll":
                            UpdateIVRActionVerifyRequestDtlGuid(pTCM.pGUID);
                            break;
                        case "BPlay":
                            if (FinancialTranType == "CHIPB" || FinancialTranType == "CHIPI") {
                                List<ChipTranMappingDtl> _tmpBPlayMappingLst = new List<ChipTranMappingDtl>();
                                foreach (var item in pTCM.TransferCentreResult.Where(s => s.wIsInternalTran == 'N' && s.wPrtPage == 1)) {
                                    _tmpBPlayMappingLst.Add(new ChipTranMappingDtl() {
                                        RowID = 0,
                                        wChipTranRid = item.RowID ?? 0,
                                        wType = FinancialTranType == "CHIPB" ? "BPLAY" : "BPLAY_B",
                                        wRefRid = _BPlayRefRowID,
                                        wRefNo = wBPlayRefNo,
                                        RecordState = "I"
                                    });
                                }

                                SetChipTranMappingRt _chipMappingRt = new SetChipTranMappingRt();
                                _chipMappingRt.pData = _tmpBPlayMappingLst.ToArray();
                                _chipMappingRt.bMainCompNo = LoginInfo.wCompNo;
                                SetChipTranMapping(_chipMappingRt);
                            }
                            break;
                        case "SCMv3_APlay":
                        case "SCMv3_BPlay":
                            SCMv3TeleBetApprovalFundInComplete(wTelebetTranDtlRowID);
                            break;
                    }
                    //2019-05-10  SCM V3 (OP#28265, [SCM] 電投出碼可以1次出碼, 兩種本金類型), 有兩種綜合理財, 
                    //wFinancialServiceType = 'DEPOSIT'爲出M後的, 這時要Close
                    if (ParamIn.bFlowCd == "SCMv3_APlay" && ParamIn.bType == "CHIPB_MARKER" && ((FinancialCentreModel)ParamIn).wFinancialServiceType == "DEPOSIT") {
                        Set_FlowPage(new FlowModel() {
                            bFunctionCd = FunctionCd,
                            bFlowCd = FlowCd,
                            bActionType = ActionType.EDIT,
                            pTelebetTranDtlRowID = wTelebetTranDtlRowID
                        }, !(PageActionType == ActionType.INSERT), 999);
                    } else {
                        Set_FlowPage(new FlowModel() {
                            bFunctionCd = FunctionCd,
                            bFlowCd = FlowCd,
                            bActionType = ActionType.EDIT,
                            pTelebetTranDtlRowID = wTelebetTranDtlRowID
                        }, !(PageActionType == ActionType.INSERT));
                    }

                    //check [mFlowSet]-FunctionCD - SCMv3_PropsChip
                    if (ParamIn.bFlowCd == "SCMv3_PropsChip") {
                        GetTelebetPropsChipTranListByRowID_SysStatus(((FinancialCentreModel)ParamIn).wPropsChipRowID);
                    }

                } else if (_RtnResult) {
                    switch (ParamIn.bFlowCd) {
                        case "IVR_Chip_WithDrawal":
                        case "IVR_Chip_transfer":
                        case "IVR_ChipB_Roll":
                            UpdateIVRActionVerifyRequestDtlGuid(pTCM.pGUID);
                            break;
                    }
                }

                //2018-09-04 OP#20576,會計開戶條件，提示有可能導致不達標之後繼續save需要check多一次
                if (_RtnResult && __isCheckAgentIsCreateQualified) {
                    CheckAgentIsCreateQualified(UcAgentVM.wAgentCodeIn);
                }

                if (__isCheckAgentIsCreateQualified) {
                    __isCheckAgentIsCreateQualified = false;
                }

            } else {


                // If First time save image error.....
                Save_Image();
                Run_CloseCommand(true);
            }
        }

        private void Search_View() {

            //ChipB
            if (Vis_AgentChipsByCage && AgentChipsByCage_Data != null) {
                if (AgentChipsByCage_Data.Where(q => q.wCompCName != null && q.wCompCName.Contains(FilterText)).Any()) {
                    AgentChipsByCage_Data_Item = AgentChipsByCage_Data.Where(q => q.wCompCName != null && q.wCompCName.Contains(FilterText)).FirstOrDefault();
                }
            }

            //IOU
            if (Vis_IOURefNo && ChipIIOU_Data != null) {
                if (string.IsNullOrEmpty(FilterText)) {
                    wIOURefNo = null;
                } else if (ChipIIOU_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).Any()) {
                    wIOURefNo = ChipIIOU_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).FirstOrDefault();
                }
            }

            //ChipI
            if (Vis_AgentChipI && ChipTran_I_Data != null) {
                if (ChipTran_I_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).Any()) {
                    ChipTran_I_Data_Item = ChipTran_I_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).FirstOrDefault();
                }
            }

            //Mth
            if (Vis_MthInterest_Detail && Capital_Mth_Data != null) {
                if (Capital_Mth_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).Any()) {
                    Capital_Mth_Data_Item = Capital_Mth_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).FirstOrDefault();
                }
            }

            //Hold
            if (Vis_Hold_Detail && Capital_Hold_Data != null) {
                if (Capital_Hold_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).Any()) {
                    Capital_Hold_Data_Item = Capital_Hold_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).FirstOrDefault();
                }
            }

            //Store
            if (Vis_Store_Detail && Capital_Store_Data != null) {
                if (Capital_Store_Data.Where(q => q.wCompCName != null && q.wCompCName.Contains(FilterText)).Any()) {
                    Capital_Store_Data_Item = Capital_Store_Data.Where(q => q.wCompCName != null && q.wCompCName.Contains(FilterText)).FirstOrDefault();
                }
            }

            //Freeze
            if (Vis_Freeze_Detail && Capital_Freeze_Data != null) {
                if (Capital_Freeze_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).Any()) {
                    Capital_Freeze_Data_Item = Capital_Freeze_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).FirstOrDefault();
                }
            }

            //IOUStore
            if (Vis_IOUStore_Detail && IOUStore_Data != null) {
                if (IOUStore_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).Any()) {
                    IOUStore_Data_Item = IOUStore_Data.Where(q => q.wRefNo != null && q.wRefNo.Contains(FilterText)).FirstOrDefault();
                }
            }

            //GroupM
            if (Vis_GroupM_Detail && Group_Marker_Data != null) {
                if (Group_Marker_Data.Where(q => q.wCompCName != null && q.wCompCName.Contains(FilterText)).Any()) {
                    Group_Marker_Data_Item = Group_Marker_Data.Where(q => q.wCompCName != null && q.wCompCName.Contains(FilterText)).FirstOrDefault();
                }
            }
        }

        private void Search_View_Repayment() {
            if (Vis_Repayment && Repayment_Data != null) {

                Repayment_Data_Item = null;

                var Query = Repayment_Data.Where(q =>
                (q.wRefNo != null && q.wRefNo.Contains(FilterText_RefNo))
                && ((q.wAgentCode_Display != null && q.wAgentCode_Display.Contains(FilterText_AC))
                || (q.wAgentCode_Old != null && q.wAgentCode_Old.Contains(FilterText_AC))
                || (q.wAgentCode_Src != null && q.wAgentCode_Src.Contains(FilterText_AC)))
                );

                if (Query.Any()) {
                    Repayment_Data_Item = Query.FirstOrDefault();
                }
            }

        }

        private void Search_View_AllowFreeze() {
            if (Vis_Allow_Freeze && IOUAllowFreeze_Data != null) {

                var Query = IOUAllowFreeze_Data.Where(q =>
                (q.wRefNo != null && q.wRefNo.Contains(FilterText_RefNo))
                && ((q.wAgentCode_Display != null && q.wAgentCode_Display.Contains(FilterText_AC))
                || (q.wAgentCode_Old != null && q.wAgentCode_Old.Contains(FilterText_AC))
                || (q.wAgentCode_Src != null && q.wAgentCode_Src.Contains(FilterText_AC)))
                );

                if (Query.Any()) {
                    IOUAllowFreeze_Data_Item = Query.FirstOrDefault();
                }
            }
        }

        private void Gen_Remark() {

            string _Remark_Fm = "";
            string _Remark_To = "";

            #region Fm

            switch (FinancialServiceType) {
                case "WITHDRAWAL":
                    switch (FinancialTranType) {
                        case "CHIPB":
                            _Remark_Fm = string.Concat("[", Lang.global_btnWithdraw, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                        case "CHIPI":
                            if (ChipTran_I_Data != null) {
                                foreach (GetChipTranResult item in ChipTran_I_Data.Where(q => q.wWithdrawAmt > 0)) {
                                    _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), "[", Lang.global_btnWithdraw, Lang.txtRefNo, " #", item.wRefNo, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wWithdrawAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                }
                            }
                            break;
                        case "MTHINTEREST":
                            if (Capital_Mth_Data != null) {
                                foreach (GetCapitalTran_ByAgent_MthResult item in Capital_Mth_Data.Where(q => q.wWithdrawAmt > 0)) {
                                    _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), "[", Lang.global_btnWithdraw, Lang.wMonthlyRefNo, " #", item.wRefNo, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wWithdrawAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                }
                            }
                            break;
                        case "CAPITAL":
                            if (Capital_Store_Data != null) {
                                foreach (GetCapitalTran_ByAgent_StoreResult item in Capital_Store_Data.Where(q => q.wWithdrawAmt > 0)) {
                                    _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), "[", Lang.global_btnWithdraw, Lang.global_txtIOUTran_SO, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wWithdrawAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                }
                            }
                            break;
                        case "FREEZE":
                            if (Capital_Freeze_Data != null) {
                                foreach (GetCapitalTran_ByAgent_FreezeResult item in Capital_Freeze_Data.Where(q => q.wWithdrawAmt > 0)) {
                                    _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), "[", Lang.global_btnWithdraw, Lang.txtFreezeRefNo, " #", item.wRefNo, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wWithdrawAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                }
                            }
                            break;
                        case "HOLD":
                            if (Capital_Hold_Data != null) {
                                foreach (GetCapitalTran_ByAgent_HoldResult item in Capital_Hold_Data.Where(q => q.wWithdrawAmt > 0)) {
                                    _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), "[", Lang.txtRelease, Lang.txtFDeSlip, " #", item.wRefNo, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wWithdrawAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                }
                            }
                            break;
                        case "IOUSTORE":
                            if (IOUStore_Data != null) {
                                foreach (GetIOUOutstandingByAgent_IOUStoreResult item in IOUStore_Data.Where(q => q.wIsChecked == "Y")) {
                                    _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), "[", Lang.global_btnWithdraw, " ", Lang.global_txtIOUStore, " #", item.wRefNo, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wAmount), " ", UcAmountVM.wCurrCodeCName, "]");
                                }
                            }
                            break;
                        case "GROUPM":
                            if (Group_Marker_Data != null) {
                                foreach (GetCapitalTran_ByAgent_GroupMResult item in Group_Marker_Data.Where(q => q.wWithdrawAmt > 0)) {
                                    _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), "[", Lang.global_btnWithdraw, Lang.global_txtGROUPM, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wWithdrawAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                }
                            }
                            break;
                    }

                    break;
                case "TRANSFER":
                    if (TransferAgent_Data != null) {
                        foreach (TransferAgentModel item in TransferAgent_Data.Where(q => q.wAmount > 0)) {
                            if (AreaType == "O") {
                                _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), Convert_10K(item.wAmount), Lang.tenk, " ", UcAmountVM_To.wCurrCodeCName, Lang.global_btnTransfer, Lang.txtTo, "[", item.wAgentCodeDisplay, item.wCName, "]");
                            } else {
                                _Remark_Fm = string.Concat((string.IsNullOrEmpty(_Remark_Fm) ? "" : _Remark_Fm + "\r\n"), Convert_10K(item.wAmount), Lang.tenk, " ", UcAmountVM.wCurrCodeCName, Lang.global_btnTransfer, Lang.txtTo, "[", item.wAgentCodeDisplay, item.wCName, "]");
                            }
                        }
                    }
                    break;
            }

            #endregion

            #region To

            switch (FinancialServiceType) {
                case "DEPOSIT":
                    switch (FinancialTranType) {
                        case "CHIPB":
                            if (AreaType == "L") {
                                if (UcAmount_DepositTypeVM.wAmount > 0) {
                                    _Remark_To = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmount_DepositTypeVM.wAmount), " ", UcAmount_DepositTypeVM.wCurrCodeCName, " ", Lang.typeChip_StoreC, "]");
                                }

                                if (UcAmount_DepositTypeVM.wAmount_Win > 0) {
                                    _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmount_DepositTypeVM.wAmount_Win), " ", UcAmount_DepositTypeVM.wCurrCodeCName, " ", Lang.typeChip_Win, "]");
                                }

                                if (UcAmount_DepositTypeVM.wAmount_CashChip > 0) {
                                    _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmount_DepositTypeVM.wAmount_CashChip), " ", UcAmount_DepositTypeVM.wCurrCodeCName, " ", Lang.txtCashTypeCC, "]");
                                }

                                if (UcAmount_DepositTypeVM.wAmount_Cheque > 0) {
                                    _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmount_DepositTypeVM.wAmount_Cheque), " ", UcAmount_DepositTypeVM.wCurrCodeCName, " ", Lang.txtCashierCheck, "]");
                                }

                                if (UcAmount_DepositTypeVM.wAmount_RemittanceTran > 0) {
                                    _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmount_DepositTypeVM.wAmount_RemittanceTran), " ", UcAmount_DepositTypeVM.wCurrCodeCName, " ", Lang.txtRemittanceTran, "]");
                                }
                                if (UcAmount_DepositTypeVM.wAmount_Commission > 0) {
                                    _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmount_DepositTypeVM.wAmount_Commission), " ", UcAmount_DepositTypeVM.wCurrCodeCName, " ", Lang.txtCommission, "]");
                                }
                            } else {
                                _Remark_To = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM_To.wAmount_Ttl), " ", UcAmountVM_To.wCurrCodeCName, "]");
                            }
                            //if (AreaType == "L") {
                            //    _Remark_To = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            //} else {
                            //    _Remark_To = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM_To.wAmount_Ttl), " ", UcAmountVM_To.wCurrCodeCName, "]");
                            //}
                            break;
                        case "CHIPI":
                            //if (wIOURefNo != null) {
                            //    _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.global_txtChipTranTypeI, " ", Lang.txtRelateIOU, Lang.wRefNo, " ", Get_IOURemark(wIOURefNo.wRefNo, wIOURefNo.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(wIOURefNo.wAmount), " ", UcAmountVM.wCurrCodeCName, "]");
                            //}

                            var _tmpRemark = "";

                            foreach (var _iou in SelectedIOULst) {
                                _tmpRemark += string.Concat("[", Lang.global_btnAdd, Lang.global_txtChipTranTypeI, " ", Lang.txtRelateIOU, Lang.wRefNo, " ", Get_IOURemark(_iou.wRefNo, _iou.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(_iou.wAmount), " ", UcAmountVM.wCurrCodeCName, "]");
                                _tmpRemark += Environment.NewLine;
                            }

                            _Remark_To = _tmpRemark;
                            break;
                        case "MTHINTEREST":
                            _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.typeChipTran_MTHINTEREST, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                        case "CAPITAL":
                            _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.global_txtIOUTran_SO, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                        case "FREEZE":
                            if (IOUAllowFreeze_Data != null) {
                                if (AreaType == "L") {
                                    _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.typeCAPITALTRAN_F_DTL_Core, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                                    foreach (GetIOUAllowFreeze_ByAgentResult item in IOUAllowFreeze_Data.Where(q => q.wFreezeAmt > 0)) {
                                        _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeMARKER_Core, Lang.wRefNo, " ", Get_IOURemark(item.wRefNo, item.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wFreezeAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                    }
                                } else {
                                    _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.typeCAPITALTRAN_F_DTL_Core, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM_To.wAmount_Ttl), " ", UcAmountVM_To.wCurrCodeCName, "]");
                                    foreach (GetIOUAllowFreeze_ByAgentResult item in IOUAllowFreeze_Data.Where(q => q.wFreezeAmt > 0)) {
                                        _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeMARKER_Core, Lang.wRefNo, " ", Get_IOURemark(item.wRefNo, item.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wFreezeAmt), " ", UcAmountVM_To.wCurrCodeCName, "]");
                                    }
                                }
                            }
                            break;
                        case "HOLD":
                            _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.txtFDeSlip, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                        case "GROUPM":
                            _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.global_txtGROUPM, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                    }
                    break;
                case "WITHDRAWAL":
                    switch (FinancialActionType) {
                        case "REPAYMENT":
                            if (Repayment_Full_Data != null) {
                                foreach (GetIOUOutstandingByAgentResult item in Repayment_Full_Data.Where(q => q.wInputIOURtnAmt > 0 || q.wInputPenaltyRtnAmt > 0)) {

                                    if (AreaType == "L") {
                                        _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeMARKER_Core, Lang.wRefNo, " ", Get_IOURemark(item.wRefNo, item.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wInputIOURtnAmt > item.wAmount ? item.wAmount : item.wInputIOURtnAmt), " ", UcAmountVM.wCurrCodeCName, "，", Lang.txtPenaltyRtnAmount10k, " ", Convert_10K(item.wInputPenaltyRtnAmt), " ", UcAmountVM.wCurrCodeCName, "]");

                                        //Special Remark
                                        string _Special_Remark = string.Concat("[", Lang.global_btnWithdraw, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wInputIOURtnAmt + item.wInputPenaltyRtnAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                        item.wRemark = string.Concat(_Special_Remark, "\r\n", "[", Lang.typeMARKER_Core, Lang.wRefNo, " ", Get_IOURemark(item.wRefNo, item.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wInputIOURtnAmt > item.wAmount ? item.wAmount : item.wInputIOURtnAmt), " ", UcAmountVM.wCurrCodeCName, "，", Lang.txtPenaltyRtnAmount10k, " ", Convert_10K(item.wInputPenaltyRtnAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                    } else {
                                        _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeMARKER_Core, Lang.wRefNo, " ", Get_IOURemark(item.wRefNo, item.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wInputIOURtnAmt > item.wAmount ? item.wAmount : item.wInputIOURtnAmt), " ", UcAmountVM_To.wCurrCodeCName, "，", Lang.txtPenaltyRtnAmount10k, " ", Convert_10K(item.wInputPenaltyRtnAmt), " ", UcAmountVM_To.wCurrCodeCName, "]");

                                        //Special Remark
                                        string _Special_Remark = string.Concat("[", Lang.global_btnWithdraw, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wInputIOURtnAmt + item.wInputPenaltyRtnAmt), " ", UcAmountVM_To.wCurrCodeCName, "]");
                                        item.wRemark = string.Concat(_Special_Remark, "\r\n", "[", Lang.typeMARKER_Core, Lang.wRefNo, " ", Get_IOURemark(item.wRefNo, item.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wInputIOURtnAmt > item.wAmount ? item.wAmount : item.wInputIOURtnAmt), " ", UcAmountVM_To.wCurrCodeCName, "，", Lang.txtPenaltyRtnAmount10k, " ", Convert_10K(item.wInputPenaltyRtnAmt), " ", UcAmountVM_To.wCurrCodeCName, "]");
                                    }
                                }
                            }
                            break;
                        case "CHIPB":
                            _Remark_To = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                        case "MTHINTEREST":
                            _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.typeChipTran_MTHINTEREST, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                        case "CAPITAL":
                            _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.global_txtIOUTran_SO, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                        case "FREEZE":
                            if (IOUAllowFreeze_Data != null) {
                                if (AreaType == "L") {
                                    _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.typeCAPITALTRAN_F_DTL_Core, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                                    foreach (GetIOUAllowFreeze_ByAgentResult item in IOUAllowFreeze_Data.Where(q => q.wFreezeAmt > 0)) {
                                        _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeMARKER_Core, Lang.wRefNo, " ", Get_IOURemark(item.wRefNo, item.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wFreezeAmt), " ", UcAmountVM.wCurrCodeCName, "]");
                                    }
                                } else {
                                    _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.typeCAPITALTRAN_F_DTL_Core, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM_To.wAmount_Ttl), " ", UcAmountVM_To.wCurrCodeCName, "]");
                                    foreach (GetIOUAllowFreeze_ByAgentResult item in IOUAllowFreeze_Data.Where(q => q.wFreezeAmt > 0)) {
                                        _Remark_To = string.Concat((string.IsNullOrEmpty(_Remark_To) ? "" : _Remark_To + "\r\n"), "[", Lang.typeMARKER_Core, Lang.wRefNo, " ", Get_IOURemark(item.wRefNo, item.wTranType), " ", Lang.global_txtAmount10k, " ", Convert_10K(item.wFreezeAmt), " ", UcAmountVM_To.wCurrCodeCName, "]");
                                    }
                                }
                            }
                            break;
                        case "GROUPM":
                            _Remark_To = string.Concat("[", Lang.global_btnAdd, Lang.global_txtGROUPM, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM.wAmount_Ttl), " ", UcAmountVM.wCurrCodeCName, "]");
                            break;
                    }

                    break;
                case "TRANSFER":
                    _Remark_To = string.Concat(Lang.txtFrom, "[", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, "]", Lang.txtTransferIn);
                    break;
            }

            #endregion

            //Special for Transfer
            foreach (var item in TransferAgent_Data) {
                item.wRemark = _Remark_To;
            }





            //wRemark = string.Concat(_Remark_Fm, string.IsNullOrEmpty(_Remark_Fm) ? "" : "\r\n", _Remark_To);
            if (FinancialServiceType == "TRANSFER") {
                wSysRemark = _Remark_Fm;
            } else {
                wSysRemark = string.Concat(_Remark_Fm, string.IsNullOrEmpty(_Remark_Fm) ? "" : "\r\n", _Remark_To);
            }

            if (ParamIn is FinancialCentreModel && ((FinancialCentreModel)ParamIn).bFlowCd == "EasyBetWallet") {
                wSysRemark = string.Concat(wSysRemark, ((FinancialCentreModel)ParamIn).wExtendSysRemark);
            }
            //2018-11-14 R#52752  SCM V3 
            if (ParamIn is FinancialCentreModel && ((FinancialCentreModel)ParamIn).bFlowCd == "EasyBetWallet_V3") {
                wSysRemark = string.Concat(wSysRemark, ((FinancialCentreModel)ParamIn).wExtendSysRemark);
            }

            if (ParamIn is FinancialCentreModel && ((FinancialCentreModel)ParamIn).bFlowCd == "SCMv3_EasyBet") {
                wSysRemark = string.Concat(wSysRemark, ((FinancialCentreModel)ParamIn).wExtendSysRemark);
            }

            if (ParamIn.bFlowCd == "BPlay" || ParamIn.bFlowCd == "SCMv3_BPlay") {
                var _radioText = (((FinancialCentreModel)ParamIn).wRemark ?? "").Replace("<Ratio>", Lang.txtBPlayRatio);

                wSysRemark = string.Concat(
                                               _radioText,
                                               !string.IsNullOrEmpty(_radioText) && !string.IsNullOrEmpty(wSysRemark) ? Environment.NewLine : String.Empty,
                                                wSysRemark
                                          );
            }

            string _extendSysRemark_Org = string.Empty;
            //電投加上系統內部備註, 好E投不用
            if (ParamIn.bFlowCd == "SCMv3_APlay" || ParamIn.bFlowCd == "SCMv3_BPlay") {
                _extendSysRemark_Org = string.Concat(" [", Lang.txtSession, ":", ((FinancialCentreModel)ParamIn).wAdmissionID, "]");
            }

            wSysRemark_Org = string.Concat(_Remark_Fm, string.IsNullOrEmpty(_Remark_Fm) ? "" : "\r\n", _Remark_To, _extendSysRemark_Org);


            string _exchangeRateRemark = string.Empty;

            if (!string.IsNullOrEmpty(UcAmountVM.wCurrCode) &&
                !string.IsNullOrEmpty(UcAmountVM_To.wCurrCode) &&
                UcAmountVM.wCurrCode != UcAmountVM_To.wCurrCode &&
                AreaType == "O") {
                _exchangeRateRemark = string.Concat("(", UcAmountVM.wCurrCodeCName.First(), Lang.txtExchangeSimple, UcAmountVM_To.wCurrCodeCName.First(), "@", wExchangeFxRate.ToString(), ")");
            }


            if (!string.IsNullOrEmpty(_exchangeRateRemark)) {
                //wSysRemark = string.Concat(wSysRemark, _exchangeRateRemark);
                wSysRemark_Org = string.Concat(wSysRemark_Org, _exchangeRateRemark);
            }

        }

        private string Get_IOURemark(string pRefNo, string pTranType) {
            string _rtn = "";
            if (pTranType == "SO")
                _rtn = "M";
            else if (pTranType == "IO")
                _rtn = "U";
            else if (pTranType == "CIO")
                _rtn = Lang.txtRollTypeCodeCIOU;
            return _rtn + "#" + pRefNo;
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        private async void LoadAuth() {
            GetAgentAuthByCodeInRt _rt = new GetAgentAuthByCodeInRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pType = "IOU" };
            GetAgentAuthByCodeInRp _rp = await __repository.GetAgentAuthByCodeIn(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                __AuthLst = new ObservableCollection<GetAgentAuthByCodeInResult>(_rp.wLst);
            }
        }

        private void Update_TransferAgent_Data_CurrCode() {
            foreach (var item in TransferAgent_Data) {
                item.wCurrCode = wCurrCode_forOS;
            }
        }

        private void Del_TransferAgent_Data(TransferAgentModel pdata) { TransferAgent_Data.Remove(pdata); Cal_TotalTransfer(); Gen_Remark(); }

        //Chip By Cage--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_AgentChipsByCage(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy1 = true;
                GetAgentChipsByCageRp _u = await __repository.GetAgentChipsByCageAsync(new GetAgentChipsByCageRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    pLocationGrp = Vis_OverSeaTransfer ? "" : LoginInfo.wCompLocationGrp,
                    puserRid = LoginInfo.wUserRid
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (AgentChipsByCage_Full_Data != null) {
                            AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                        }

                        AgentChipsByCage_Full_Data = new ObservableCollection<GetAgentChipsByCageResult>();
                        AgentChipsByCage_Full_Data.CollectionChanged += AgentChipsByCage_Full_Data_CollectionChanged;

                        foreach (GetAgentChipsByCageResult item in new ObservableCollection<GetAgentChipsByCageResult>(_u.wLst)) {
                            // 如果內部卡 只顯示同館
                            //if (IsStoreCard) {
                            //    if (LoginInfo.wCompNo == item.wCompNo ) {
                            //        AgentChipsByCage_Full_Data.Add(item);
                            //    }                                
                            //} else {
                            AgentChipsByCage_Full_Data.Add(item);
                            //}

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
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy1 = false;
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

            GetAgentChipsByCageResult _data = (GetAgentChipsByCageResult)sender;

            if (e.PropertyName == "wWithdrawAmt") {
                RaisePropertyChanged("wTotalWithDraw");

                if (!IsStoreCard && !IsStoreNegative) {
                    if (_data.wWithdrawAmt > _data.wBAmount) {
                        _data.wWithdrawAmt = _data.wBAmount;
                    }
                }

                //如果只係提CASH 先做互動
                if (FinancialServiceType == "WITHDRAWAL" && FinancialActionType == "CASH") {
                    if (AreaType == "L") {
                        UcAmountVM.wAmount = wTotalWithDraw;
                    } else {
                        UcAmountVM.wAmount_Win = wTotalWithDraw;
                    }

                }
            }
            if (new string[] { "wWithdrawAmt_Store", "wWithdrawAmt_Store_CC", "wWithdrawAmt_Store_CH", "wWithdrawAmt_Win_R", "wWithdrawAmt_Win_C", "wWithdrawAmt_Win" }.Contains(e.PropertyName)) {

                if (!IsStoreCard) {
                    if (_data.wWithdrawAmt_Store > _data.wBAmount_S_Cash) {
                        _data.wWithdrawAmt_Store = _data.wBAmount_S_Cash;
                    }
                    if (_data.wWithdrawAmt_Store_CC > _data.wBAmount_S_CashChip) {
                        _data.wWithdrawAmt_Store_CC = _data.wBAmount_S_CashChip;
                    }
                    if (_data.wWithdrawAmt_Store_CH > _data.wBAmount_S_Cheque) {
                        _data.wWithdrawAmt_Store_CH = _data.wBAmount_S_Cheque;
                    }
                    if (_data.wWithdrawAmt_Win_R > _data.wBAmount_W_Remittance) {
                        _data.wWithdrawAmt_Win_R = _data.wBAmount_W_Remittance;
                    }
                    if (_data.wWithdrawAmt_Win_C > _data.wBAmount_W_Comm) {
                        _data.wWithdrawAmt_Win_C = _data.wBAmount_W_Comm;
                    }
                    if (_data.wWithdrawAmt_Win > _data.wBAmount_W_Win) {
                        _data.wWithdrawAmt_Win = _data.wBAmount_W_Win;
                    }
                }

                _data.wWithdrawAmt = _data.wWithdrawAmt_Store + _data.wWithdrawAmt_Store_CC + _data.wWithdrawAmt_Store_CH + _data.wWithdrawAmt_Win_R + _data.wWithdrawAmt_Win_C + _data.wWithdrawAmt_Win;
            }
        }

        //Hold By CurrCode-----------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_AgentHoldAmount_ByCurrCode(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy1 = true;
                GetAgentHoldAmount_ByCurrCodeRp _u = await __repository.GetAgentHoldAmount_ByCurrCodeAsync(new GetAgentChipsByCageRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode
                });
                if (_u.msg == "OK") {

                    //自己CurrCode wHoldAmount + 其他CurrCode ExtHoldAmount
                    if (_u.wRecordCount > 0) {
                        wHoldAmt = 0;
                        wLocalHoldAmt = 0;
                        wOtherHoldAmt = 0;
                        foreach (GetAgentHoldAmount_ByCurrCodeResult item in _u.wLst) {
                            if (item.wCurrCode == pCurrCode) {
                                wHoldAmt = wHoldAmt + item.wHoldAmount ?? 0;
                                wLocalHoldAmt = wLocalHoldAmt + item.wHoldAmount ?? 0;
                            } else {
                                wHoldAmt = wHoldAmt + item.wExtHoldAmount ?? 0;
                                wOtherHoldAmt = wOtherHoldAmt + item.wExtHoldAmount ?? 0;
                            }
                        }
                    } else {
                        wHoldAmt = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy1 = false;
            }
        }

        //IOU for Chip I--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_ChipIIOURefNo(string pAgentCodeIn, string pCurrCode, string pLocationGrp) {
            GetChipIIOURefNo_ByAgentRp _u = await __repository.GetChipIIOURefNo_ByAgentAsync(new GetChipIIOURefNo_ByAgentRt() { pAgentCodeIn = pAgentCodeIn, pCurrCode = pCurrCode, pLocationGrp = pLocationGrp });
            SelectedIOULst.Clear();

            if (_u.wRecordCount > 0) {
                ChipIIOU_Data = new ObservableCollection<GetChipIIOURefNo_ByAgentResult>(_u.wLst.OrderByDescending(o => o.wCurDateTime));
            } else {
                ChipIIOU_Data = null;
            }

        }

        private void GenChipMapping() {
            List<ChipTranMappingDtl> _lst = new List<ChipTranMappingDtl>();

            foreach (var _iou in SelectedIOULst) {
                _lst.Add(new ChipTranMappingDtl() {
                    DtlID = 2,
                    wType = "IOU",
                    wRefNo = _iou.wRefNo,
                    wRefRid = _iou.RowID
                });
            }

            __ChipTranMappingDtlLst = _lst;
        }

        //Outstanding IOU--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_IOUOutstandingByAgent(string pAgentCodeIn, int pCompNo, string pLocationGrp, string pCurrCode) {
            try {
                IsBusy4 = true;
                GetIOUOutstandingByAgentRp _u = await __repository.GetIOUOutstandingByAgentAsync(new GetIOUOutstandingByAgentRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCompNo = pCompNo,
                    pCurrCode = pCurrCode,
                    pLocationGrp = pLocationGrp,
                    pLineGrp = LoginInfo.wLineGrp,
                    pShowSubsidiary = ChipRtnPType.First() == 'O' ? 'N' : ChipRtnPType.First()
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (Repayment_Full_Data != null) {
                            Repayment_Full_Data.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                        }

                        Repayment_Full_Data = new ObservableCollection<GetIOUOutstandingByAgentResult>();
                        Repayment_Full_Data.CollectionChanged += Repayment_Full_Data_CollectionChanged;

                        foreach (GetIOUOutstandingByAgentResult item in new ObservableCollection<GetIOUOutstandingByAgentResult>(_u.wLst.OrderByDescending(o => o.wCurDateTime))) {
                            Repayment_Full_Data.Add(item);
                        }

                        RaisePropertyChanged("wTllRtnAmt");
                        RaisePropertyChanged("wTllRtmPenalty");

                        Load_IOUOutstandingByAgent();
                    } else {

                        if (Repayment_Full_Data != null) {
                            Repayment_Full_Data.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                        }

                        Repayment_Full_Data = null;
                        Repayment_Data = null;

                        if (Vis_Repayment) {
                            UcAmountVM.wAmount = 0;
                            UcAmountVM.wAmount_Win = 0;


                            UcAmount_DepositTypeVM.wAmount = 0;
                            UcAmount_DepositTypeVM.wAmount_Win = 0;
                            UcAmount_DepositTypeVM.wAmount_CashChip = 0;
                            UcAmount_DepositTypeVM.wAmount_Cheque = 0;
                            UcAmount_DepositTypeVM.wAmount_Commission = 0;
                            UcAmount_DepositTypeVM.wAmount_RemittanceTran = 0;

                        }
                    }

                    RaisePropertyChanged("Vis_ChipRtnRateType");
                    RaisePropertyChanged("ChipRtnCurrCodeList");
                    RaisePropertyChanged("ChipRtnRateList");

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy4 = false;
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

            if ((__UcAmountVM.wAmount == wTllRtnAmt + wTllRtmPenalty) || (__UcAmountVM_To.wAmount_Win == wTllRtnAmt + wTllRtmPenalty)) {
                if (e.PropertyName != "wRemark") {
                    Gen_Remark();
                }
            }

            if (e.PropertyName == "wInputIOURtnAmt") {
                GetIOUOutstandingByAgentResult _data = (GetIOUOutstandingByAgentResult)sender;

                if (_data.wInputIOURtnAmt > _data.wOutstanding) {
                    _data.wInputIOURtnAmt = _data.wOutstanding;
                }

                RaisePropertyChanged("wTllRtnAmt");
                // 如果提卡,提單,月息單,股本等有數..唔做互動
                if (Vis_Repayment && wTotalWithDraw_ChipI == 0 && wTotalWithDraw_Freeze == 0 && wTotalWithDraw_Mth == 0 && wTotalWithDraw_Store == 0) {
                    if (!Vis_OverSeaTransfer) {
                        __UcAmountVM.wAmount = wTllRtnAmt + wTllRtmPenalty;
                    } else {
                        if (Vis_RtnPenalty) {
                            __UcAmountVM_To.wAmount_Win = wTllRtnAmt;
                        } else {
                            __UcAmountVM_To.wAmount_Win = wTllRtnAmt + wTllRtmPenalty;
                        }
                    }
                }

            }
            if (e.PropertyName == "wInputPenaltyRtnAmt") {

                GetIOUOutstandingByAgentResult _data = (GetIOUOutstandingByAgentResult)sender;

                if (_data.wInputPenaltyRtnAmt > _data.wPenaltyAmt) {
                    _data.wInputPenaltyRtnAmt = _data.wPenaltyAmt;
                }

                RaisePropertyChanged("wTllRtmPenalty");
                if (Vis_Repayment && wTotalWithDraw_ChipI == 0 && wTotalWithDraw_Freeze == 0 && wTotalWithDraw_Mth == 0 && wTotalWithDraw_Store == 0) {
                    if (!Vis_OverSeaTransfer) {
                        __UcAmountVM.wAmount = wTllRtnAmt + wTllRtmPenalty;
                    } else {
                        if (Vis_RtnPenalty) {
                            __UcAmountVM_To_Penalty.wAmount_Win = wTllRtmPenalty;
                        } else {
                            __UcAmountVM_To.wAmount_Win = wTllRtnAmt + wTllRtmPenalty;
                        }
                    }
                }
            }
        }

        private void Load_IOUOutstandingByAgent() {
            if (Repayment_Full_Data != null) {
                foreach (var item in Repayment_Full_Data.Where(q => q.wInputIOURtnAmt > 0 || q.wInputPenaltyRtnAmt > 0)) {
                    item.wInputIOURtnAmt = item.wInputPenaltyRtnAmt = 0;
                }
                if (ChipRtnRateType == "D") {
                    Repayment_Data = new ObservableCollection<GetIOUOutstandingByAgentResult>(Repayment_Full_Data.Where(q => q.wMType == ChipRtnMType && q.wRateType == ChipRtnRateType.First()).ToList());
                } else {
                    Repayment_Data = new ObservableCollection<GetIOUOutstandingByAgentResult>(Repayment_Full_Data.Where(q => q.wMType == ChipRtnMType && q.wRateType == ChipRtnRateType.First() && q.wSourceCurrCode == ChipRtnCurrCode && q.wSourceFxRate == ChipRtnRate).ToList());
                }
            }
        }

        //Outstanding IOU Store 暫存/未取--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_IOUOutstandingByAgent_IOUStore(string pAgentCodeIn, int pCompNo, string pLocationGrp, string pCurrCode) {
            try {
                IsBusy_IOUStore = true;
                GetIOUOutstandingByAgent_IOUStoreRp _u = await __repository.GetIOUOutstandingByAgent_IOUStoreAsync(new GetIOUOutstandingByAgentRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCompNo = pCompNo,
                    bCageCodeIn = "",
                    pCurrCode = pCurrCode,
                    pLocationGrp = pLocationGrp,
                    pLineGrp = LoginInfo.wLineGrp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (IOUStore_Data != null) {
                            IOUStore_Data.CollectionChanged -= IOUStore_Data_CollectionChanged;
                        }

                        IOUStore_Data = new ObservableCollection<GetIOUOutstandingByAgent_IOUStoreResult>();
                        IOUStore_Data.CollectionChanged += IOUStore_Data_CollectionChanged;

                        foreach (GetIOUOutstandingByAgent_IOUStoreResult item in new ObservableCollection<GetIOUOutstandingByAgent_IOUStoreResult>(_u.wLst.OrderByDescending(o => o.wCurDateTime))) {
                            IOUStore_Data.Add(item);
                        }

                    } else {

                        if (IOUStore_Data != null) {
                            IOUStore_Data.CollectionChanged -= IOUStore_Data_CollectionChanged;
                        }

                        IOUStore_Data = null;

                        if (Vis_IOUStore_Detail) {
                            UcAmountVM.wAmount_Win = 0;

                            UcAmount_DepositTypeVM.wAmount_Win = 0;
                            UcAmount_DepositTypeVM.wAmount_CashChip = 0;
                            UcAmount_DepositTypeVM.wAmount_Cheque = 0;
                            UcAmount_DepositTypeVM.wAmount_Commission = 0;
                            UcAmount_DepositTypeVM.wAmount_RemittanceTran = 0;



                        }
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy_IOUStore = false;
            }

        }

        private void IOUStore_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetIOUOutstandingByAgent_IOUStoreResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= IOUStore_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetIOUOutstandingByAgent_IOUStoreResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += IOUStore_Data_item_PropertyChanged;
                }
            }
        }

        private void IOUStore_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wIsChecked") {

                GetIOUOutstandingByAgent_IOUStoreResult _data = (GetIOUOutstandingByAgent_IOUStoreResult)sender;

                if (__UcAmountVM.wAmount_Win == wTotalWithDraw_IOUStore) {
                    Gen_Remark();
                }

                RaisePropertyChanged("wTotalWithDraw_IOUStore");
                __UcAmountVM.wAmount_Win = wTotalWithDraw_IOUStore;
            }
        }


        //Chip I--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_ChipTran_I_Data(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy2 = true;
                Load_ChipTran_IOU_Mapping(pAgentCodeIn, pCurrCode);

                GetChipTranRp _u = await __repository.GetChipTranAsync(new GetChipTranRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    pType = 'I',
                    pStatus = 'O',
                    pTranType = "CS",
                    pIsShowBPlay_B = IsShowBPlayChip_I ? "Y" : "N",
                    pLocationGrp = LoginInfo.wCompLocationGrp,
                    pIsSysTran = "Y",
                    bPageNum = 1,
                    bPageSize = 100000
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (ChipTran_I_Data != null) {
                            ChipTran_I_Data.CollectionChanged -= ChipTran_I_Data_CollectionChanged;
                        }

                        ChipTran_I_Data = new ObservableCollection<GetChipTranResult>();
                        ChipTran_I_Data.CollectionChanged += ChipTran_I_Data_CollectionChanged;

                        foreach (GetChipTranResult item in new ObservableCollection<GetChipTranResult>(_u.wLst.OrderByDescending(o => o.wCurDateTime))) {
                            // 提指定
                            if (__DisplayType != FinancialDisplayType.ALL && ((FinancialCentreModel)ParamIn).bRowID == item.RowID) {
                                item.wWithdrawAmt = item.wCashChip;
                                ChipTran_I_Data.Add(item);
                            }

                            // 綜合全部
                            if (__DisplayType == FinancialDisplayType.ALL) {
                                ChipTran_I_Data.Add(item);
                            }
                        }
                        RaisePropertyChanged("wTotalWithDraw_ChipI");

                        if (Vis_AgentChipI) {
                            __UcAmountVM.wAmount = wTotalWithDraw_ChipI;
                            __UcAmountVM.wAmount_Win = 0;


                            UcAmount_DepositTypeVM.wAmount_Win = 0;
                            UcAmount_DepositTypeVM.wAmount_CashChip = 0;
                            UcAmount_DepositTypeVM.wAmount_Cheque = 0;
                            UcAmount_DepositTypeVM.wAmount_Commission = 0;
                            UcAmount_DepositTypeVM.wAmount_RemittanceTran = 0;

                        }
                    } else {
                        if (ChipTran_I_Data != null) {
                            ChipTran_I_Data.CollectionChanged -= ChipTran_I_Data_CollectionChanged;
                        }
                        ChipTran_I_Data = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy2 = false;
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
            if (e.PropertyName == "wWithdrawAmt" && !ChipILock) {

                GetChipTranResult _data = (GetChipTranResult)sender;

                //Clear another Chip I 提單只可以提單張
                foreach (var item in ChipTran_I_Data.Where(q => q.wRefNo != _data.wRefNo && q.wWithdrawAmt > 0)) {
                    ChipILock = true;
                    item.wWithdrawAmt = null;
                    item.wWithdrawAmt_Store = null;
                    item.wWithdrawAmt_Win = null;
                    ChipILock = false;
                }
                //Clear Repayment Input
                if (Repayment_Full_Data != null)
                    Repayment_Full_Data.ToList().ForEach(m => { m.wInputIOURtnAmt = 0; m.wInputPenaltyRtnAmt = 0; });

                if (_data.wWithdrawAmt > _data.wCashChip) {
                    _data.wWithdrawAmt = _data.wCashChip;
                }

                RaisePropertyChanged("wTotalWithDraw_ChipI");

                if (__UcAmountVM.wAmount == wTotalWithDraw_ChipI) {
                    Gen_Remark();
                }

                __UcAmountVM.wAmount = wTotalWithDraw_ChipI;

                List<string> _refNoLst = GetRelatedChipIIOU(_data.RowID).Select(s => s.wRefNo).ToList();
                decimal _WithdrawAmtBal = _data.wWithdrawAmt ?? 0;
                string _orgRefNo = _data.wIOURefNo;
                List<GetIOUOutstandingByAgentResult> _payBackLst = new List<GetIOUOutstandingByAgentResult>();

                if (Repayment_Full_Data != null)
                    _payBackLst = Repayment_Full_Data.Where(q => _refNoLst.Contains(q.wRefNo)).OrderBy(o => o.wRefNo).ToList();

                // handle the old record
                if (!_refNoLst.Contains(_orgRefNo))
                    _refNoLst.Add(_orgRefNo);

                //Search and fill back the amt to iou
                if (FinancialServiceType == "WITHDRAWAL" && FinancialActionType == "REPAYMENT") {
                    foreach (GetIOUOutstandingByAgentResult item in _payBackLst) {
                        if (_WithdrawAmtBal - item.wOutstanding > 0) {
                            item.wInputIOURtnAmt = item.wOutstanding;
                            _WithdrawAmtBal -= item.wOutstanding;
                        } else {
                            item.wInputIOURtnAmt = _WithdrawAmtBal;
                            _WithdrawAmtBal = 0;
                        }

                    }
                }
            }
        }

        private async void Load_ChipTran_IOU_Mapping(string pAgentCodeIn, string pCurrCode, string pType = "IOU") {
            GetChipTranMapping_ByAgentRp _rp = await __repository.GetChipTranMapping_ByAgentAsync(new GetChipTranMapping_ByAgentRt() {
                pAgentCodeIn = pAgentCodeIn,
                pCurrCode = pCurrCode,
                pType = pType
            });

            if (_rp.msg == "OK") {
                __ChipTranMapping = new ObservableCollection<GetChipTranMapping_ByAgentResult>(_rp.wLst.ToList());
            }
        }

        private void GetRelatedChipIIOURefNo() {
            if (ChipTran_I_Data_Item != null) {
                wChipIIOURefNo = "";

                var _refNoLst = GetRelatedChipIIOU(ChipTran_I_Data_Item.RowID);

                wChipIIOURefNo = string.Join(",", _refNoLst.Select(s => Get_IOURemark(s.wRefNo, s.wTranType)));
            }

        }

        private List<GetChipTranMapping_ByAgentResult> GetRelatedChipIIOU(long ChipTranRID) {
            var _rtn = new List<GetChipTranMapping_ByAgentResult>();

            _rtn = __ChipTranMapping.Where(m => m.wChipTranRid == ChipTranRID).OrderBy(o => o.wRefNo).ToList();

            return _rtn;
        }

        private void OnChipIIOUSelected(object record) {
            GetChipIIOURefNo_ByAgentResult _r = record as GetChipIIOURefNo_ByAgentResult;

            if (_r.wSelected)
                SelectedIOULst.Add(_r);
            else
                SelectedIOULst.Remove(_r);
        }

        //Capital Hold--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_Capital_Hold_Data(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy_Hold = true;
                GetCapitalTran_ByAgent_HoldRp _u = await __repository.GetCapitalTran_ByAgent_HoldAsync(new GetCapitalTranRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    pLocationGrp = LoginInfo.wCompLocationGrp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        if (Capital_Hold_Data != null) {
                            Capital_Hold_Data.CollectionChanged -= Capital_Hold_Data_CollectionChanged;
                        }

                        Capital_Hold_Data = new ObservableCollection<GetCapitalTran_ByAgent_HoldResult>();
                        Capital_Hold_Data.CollectionChanged += Capital_Hold_Data_CollectionChanged;

                        foreach (GetCapitalTran_ByAgent_HoldResult item in new ObservableCollection<GetCapitalTran_ByAgent_HoldResult>(_u.wLst.OrderByDescending(o => o.wRefNo))) {
                            // 提指定
                            if (__DisplayType != FinancialDisplayType.ALL && ((FinancialCentreModel)ParamIn).bRefNo == item.wRefNo) {
                                item.wWithdrawAmt = item.wAmount;
                                Capital_Hold_Data.Add(item);
                            }

                            // 綜合全部
                            if (__DisplayType == FinancialDisplayType.ALL) {
                                Capital_Hold_Data.Add(item);
                            }
                        }

                        RaisePropertyChanged("wTotalWithDraw_Hold");
                        if (Vis_Hold_Detail) {
                            __UcAmountVM.wAmount = wTotalWithDraw_Hold;
                        }

                    } else {
                        if (Capital_Hold_Data != null) {
                            Capital_Hold_Data.CollectionChanged -= Capital_Hold_Data_CollectionChanged;
                        }
                        Capital_Hold_Data = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy_Hold = false;
            }
        }

        private void Capital_Hold_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetCapitalTran_ByAgent_HoldResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Capital_Hold_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetCapitalTran_ByAgent_HoldResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Capital_Hold_Data_item_PropertyChanged;
                }
            }
        }

        private void Capital_Hold_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wWithdrawAmt") {

                GetCapitalTran_ByAgent_HoldResult _data = (GetCapitalTran_ByAgent_HoldResult)sender;

                if (_data.wWithdrawAmt > _data.wAmount) {
                    _data.wWithdrawAmt = _data.wAmount;
                }

                if (__UcAmountVM.wAmount == wTotalWithDraw_Hold) {
                    Gen_Remark();
                }

                RaisePropertyChanged("wTotalWithDraw_Hold");
                __UcAmountVM.wAmount = wTotalWithDraw_Hold;
            }
        }

        //Capital Mth Interest--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_Capital_Mth_Data(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy_Mth = true;
                GetCapitalTran_ByAgent_MthRp _u = await __repository.GetCapitalTran_ByAgent_MthAsync(new GetCapitalTranRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    pLocationGrp = LoginInfo.wCompLocationGrp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (Capital_Mth_Data != null) {
                            Capital_Mth_Data.CollectionChanged -= Capital_Mth_Data_CollectionChanged;
                        }

                        Capital_Mth_Data = new ObservableCollection<GetCapitalTran_ByAgent_MthResult>();
                        Capital_Mth_Data.CollectionChanged += Capital_Mth_Data_CollectionChanged;

                        foreach (GetCapitalTran_ByAgent_MthResult item in new ObservableCollection<GetCapitalTran_ByAgent_MthResult>(_u.wLst.OrderByDescending(o => o.wOrgDate))) {

                            // 提指定
                            if (__DisplayType != FinancialDisplayType.ALL && ((FinancialCentreModel)ParamIn).bRefNo == item.wRefNo) {
                                item.wWithdrawAmt = item.wAmount;
                                Capital_Mth_Data.Add(item);
                            }

                            // 綜合全部
                            if (__DisplayType == FinancialDisplayType.ALL) {
                                Capital_Mth_Data.Add(item);
                            }
                        }

                        RaisePropertyChanged("wTotalWithDraw_Mth");
                        if (Vis_MthInterest_Detail) {
                            __UcAmountVM.wAmount = wTotalWithDraw_Mth;
                        }

                    } else {
                        if (Capital_Mth_Data != null) {
                            Capital_Mth_Data.CollectionChanged -= Capital_Mth_Data_CollectionChanged;
                        }
                        Capital_Mth_Data = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy_Mth = false;
            }
        }

        private void Capital_Mth_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetCapitalTran_ByAgent_MthResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Capital_Mth_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetCapitalTran_ByAgent_MthResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Capital_Mth_Data_item_PropertyChanged;
                }
            }
        }

        private void Capital_Mth_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wWithdrawAmt") {

                GetCapitalTran_ByAgent_MthResult _data = (GetCapitalTran_ByAgent_MthResult)sender;

                if (_data.wWithdrawAmt > _data.wAmount) {
                    _data.wWithdrawAmt = _data.wAmount;
                }

                if (__UcAmountVM.wAmount == wTotalWithDraw_Mth) {
                    Gen_Remark();
                }

                RaisePropertyChanged("wTotalWithDraw_Mth");
                __UcAmountVM.wAmount = wTotalWithDraw_Mth;
            }
        }

        //Capital Store--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_Capital_Store_Data(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy_Store = true;
                GetCapitalTran_ByAgent_StoreRp _u = await __repository.GetCapitalTran_ByAgent_StoreAsync(new GetCapitalTranRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    pLocationGrp = LoginInfo.wCompLocationGrp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (Capital_Store_Data != null) {
                            Capital_Store_Data.CollectionChanged -= Capital_Store_Data_CollectionChanged;
                        }

                        Capital_Store_Data = new ObservableCollection<GetCapitalTran_ByAgent_StoreResult>();
                        Capital_Store_Data.CollectionChanged += Capital_Store_Data_CollectionChanged;

                        foreach (GetCapitalTran_ByAgent_StoreResult item in new ObservableCollection<GetCapitalTran_ByAgent_StoreResult>(_u.wLst)) {
                            Capital_Store_Data.Add(item);
                        }

                        RaisePropertyChanged("wTotalWithDraw_Store");
                        if (Vis_Store_Detail) {
                            __UcAmountVM.wAmount = wTotalWithDraw_Store;
                        }

                    } else {
                        if (Capital_Store_Data != null) {
                            Capital_Store_Data.CollectionChanged -= Capital_Store_Data_CollectionChanged;
                        }
                        Capital_Store_Data = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy_Store = false;
            }
        }

        private void Capital_Store_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetCapitalTran_ByAgent_StoreResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Capital_Store_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetCapitalTran_ByAgent_StoreResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Capital_Store_Data_item_PropertyChanged;
                }
            }
        }

        private void Capital_Store_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wWithdrawAmt") {

                GetCapitalTran_ByAgent_StoreResult _data = (GetCapitalTran_ByAgent_StoreResult)sender;

                if (_data.wWithdrawAmt > _data.wAmount) {
                    _data.wWithdrawAmt = _data.wAmount;
                }

                if (__UcAmountVM.wAmount == wTotalWithDraw_Store) {
                    Gen_Remark();
                }

                RaisePropertyChanged("wTotalWithDraw_Store");
                __UcAmountVM.wAmount = wTotalWithDraw_Store;
            }
        }

        //Capital Freeze--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_Capital_Freeze_Data(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy_Freeze = true;
                GetCapitalTran_ByAgent_FreezeRp _u = await __repository.GetCapitalTran_ByAgent_FreezeAsync(new GetCapitalTranRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (Capital_Freeze_Data != null) {
                            Capital_Freeze_Data.CollectionChanged -= Capital_Freeze_Data_CollectionChanged;
                        }

                        Capital_Freeze_Data = new ObservableCollection<GetCapitalTran_ByAgent_FreezeResult>();
                        Capital_Freeze_Data.CollectionChanged += Capital_Freeze_Data_CollectionChanged;

                        foreach (GetCapitalTran_ByAgent_FreezeResult item in new ObservableCollection<GetCapitalTran_ByAgent_FreezeResult>(_u.wLst.OrderByDescending(o => o.wRefNo))) {
                            Capital_Freeze_Data.Add(item);
                        }

                        RaisePropertyChanged("wTotalWithDraw_Freeze");
                        if (Vis_Freeze_Detail) {
                            __UcAmountVM.wAmount = wTotalWithDraw_Freeze;
                        }

                    } else {
                        if (Capital_Freeze_Data != null) {
                            Capital_Freeze_Data.CollectionChanged -= Capital_Freeze_Data_CollectionChanged;
                        }
                        Capital_Freeze_Data = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy_Freeze = false;
            }
        }

        private void Capital_Freeze_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetCapitalTran_ByAgent_FreezeResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Capital_Freeze_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetCapitalTran_ByAgent_FreezeResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Capital_Freeze_Data_item_PropertyChanged;
                }
            }
        }

        private void Capital_Freeze_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wWithdrawAmt") {

                GetCapitalTran_ByAgent_FreezeResult _data = (GetCapitalTran_ByAgent_FreezeResult)sender;

                if (_data.wWithdrawAmt > _data.wAmount) {
                    _data.wWithdrawAmt = _data.wAmount;
                }

                if (__UcAmountVM.wAmount == wTotalWithDraw_Freeze) {
                    Gen_Remark();
                }

                RaisePropertyChanged("wTotalWithDraw_Freeze");
                __UcAmountVM.wAmount = wTotalWithDraw_Freeze;

                //Search and fill back the amt to iou
                if (FinancialServiceType == "WITHDRAWAL" && FinancialActionType == "REPAYMENT") {
                    if (Repayment_Full_Data != null) {
                        foreach (GetIOUOutstandingByAgentResult item in Repayment_Full_Data.Where(q => q.wRefNo == _data.wIOURefNo)) {
                            item.wInputIOURtnAmt = Capital_Freeze_Data.Where(q => q.wIOURefNo == _data.wIOURefNo && q.wWithdrawAmt > 0).Sum(s => s.wWithdrawAmt);
                        }
                    }
                }
            }
        }

        //Allow Freeze IOU--------------------------------------------------------------------------------------------------------------------------------------------
        private async void Load_IOU_AllowFreeze(string pAgentCodeIn, string pCurrCode, char pSubsidiary) {
            try {
                IsBusy_Allow_Freeze = true;
                GetIOUAllowFreeze_ByAgentRp _u = await __repository.GetIOUAllowFreeze_ByAgentAsync(new GetCapitalTranRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    pLocationGrp = AreaType == "L" ? LoginInfo.wCompLocationGrp : wLocationGrp_forOS,
                    pSubsidiary = pSubsidiary
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (IOUAllowFreeze_Full_Data != null) {
                            IOUAllowFreeze_Full_Data.CollectionChanged -= Load_IOU_AllowFreeze_CollectionChanged;
                        }

                        IOUAllowFreeze_Full_Data = new ObservableCollection<GetIOUAllowFreeze_ByAgentResult>();
                        IOUAllowFreeze_Full_Data.CollectionChanged += Load_IOU_AllowFreeze_CollectionChanged;

                        foreach (GetIOUAllowFreeze_ByAgentResult item in new ObservableCollection<GetIOUAllowFreeze_ByAgentResult>(_u.wLst.OrderByDescending(o => o.wRefNo))) {
                            IOUAllowFreeze_Full_Data.Add(item);
                        }

                        RaisePropertyChanged("wTotalFreeze");
                        Load_IOU_AllowFreeze();

                    } else {
                        if (IOUAllowFreeze_Full_Data != null) {
                            IOUAllowFreeze_Full_Data.CollectionChanged -= Load_IOU_AllowFreeze_CollectionChanged;
                        }
                        IOUAllowFreeze_Full_Data = null;
                        IOUAllowFreeze_Data = null;
                    }

                    if (Vis_Allow_Freeze) {
                        UcAmountVM.wAmount = 0;
                    }


                    RaisePropertyChanged("Vis_ChipRtnRateType");
                    RaisePropertyChanged("ChipRtnCurrCodeList");
                    RaisePropertyChanged("ChipRtnRateList");

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy_Allow_Freeze = false;
            }
        }

        private void Load_IOU_AllowFreeze_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetIOUAllowFreeze_ByAgentResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Load_IOU_AllowFreeze_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetIOUAllowFreeze_ByAgentResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Load_IOU_AllowFreeze_item_PropertyChanged;
                }
            }
        }

        private void Load_IOU_AllowFreeze_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wFreezeAmt") {

                GetIOUAllowFreeze_ByAgentResult _data = (GetIOUAllowFreeze_ByAgentResult)sender;

                if (_data.wFreezeAmt > _data.wAmount) {
                    _data.wFreezeAmt = _data.wAmount;
                }

                if (__UcAmountVM.wAmount == wTtlFreezeAmt && !Vis_OverSeaTransfer) {
                    Gen_Remark();
                } else if (__UcAmountVM_To.wAmount_Win == wTtlFreezeAmt && Vis_OverSeaTransfer) {
                    Gen_Remark();
                }

                RaisePropertyChanged("wTtlFreezeAmt");
                if (Vis_Allow_Freeze) {

                    if (!Vis_OverSeaTransfer) {
                        __UcAmountVM.wAmount = wTtlFreezeAmt;
                    } else {
                        __UcAmountVM_To.wAmount_Win = wTtlFreezeAmt;
                    }


                }

            }
        }

        private void Load_IOU_AllowFreeze() {
            if (IOUAllowFreeze_Full_Data != null) {
                IOUAllowFreeze_Data = new ObservableCollection<GetIOUAllowFreeze_ByAgentResult>(IOUAllowFreeze_Full_Data.Where(q => q.wMType == Freeze_MType).ToList());


                if (ChipRtnRateType == "D") {
                    IOUAllowFreeze_Data = new ObservableCollection<GetIOUAllowFreeze_ByAgentResult>(IOUAllowFreeze_Full_Data.Where(q => q.wMType == Freeze_MType && q.wRateType == ChipRtnRateType.First()).ToList());
                } else {
                    IOUAllowFreeze_Data = new ObservableCollection<GetIOUAllowFreeze_ByAgentResult>(IOUAllowFreeze_Full_Data.Where(q => q.wMType == Freeze_MType && q.wRateType == ChipRtnRateType.First() && q.wSourceCurrCode == ChipRtnCurrCode && q.wSourceFxRate == ChipRtnRate).ToList());
                }
            }


        }

        //Group Marker--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_Group_Marker_Data(string pAgentCodeIn, string pCurrCode) {
            try {
                IsBusy_GroupM = true;
                GetCapitalTran_ByAgent_GroupMRp _u = await __repository.GetCapitalTran_ByAgent_GroupMAsync(new GetCapitalTranRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCurrCode = pCurrCode,
                    pLocationGrp = LoginInfo.wCompLocationGrp
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (Group_Marker_Data != null) {
                            Group_Marker_Data.CollectionChanged -= Group_Marker_Data_CollectionChanged;
                        }

                        Group_Marker_Data = new ObservableCollection<GetCapitalTran_ByAgent_GroupMResult>();
                        Group_Marker_Data.CollectionChanged += Group_Marker_Data_CollectionChanged;

                        foreach (GetCapitalTran_ByAgent_GroupMResult item in new ObservableCollection<GetCapitalTran_ByAgent_GroupMResult>(_u.wLst)) {
                            Group_Marker_Data.Add(item);
                        }

                        RaisePropertyChanged("wTotalWithDraw_GroupM");
                        if (Vis_GroupM_Detail) {
                            __UcAmountVM.wAmount = wTotalWithDraw_GroupM;
                        }

                    } else {
                        if (Group_Marker_Data != null) {
                            Group_Marker_Data.CollectionChanged -= Group_Marker_Data_CollectionChanged;
                        }
                        Group_Marker_Data = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy_GroupM = false;
            }
        }

        private void Group_Marker_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetCapitalTran_ByAgent_GroupMResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Group_Marker_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetCapitalTran_ByAgent_GroupMResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Group_Marker_Data_item_PropertyChanged;
                }
            }
        }

        private void Group_Marker_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wWithdrawAmt") {

                GetCapitalTran_ByAgent_GroupMResult _data = (GetCapitalTran_ByAgent_GroupMResult)sender;

                //if (_data.wWithdrawAmt > _data.wAmount) {
                //    _data.wWithdrawAmt = _data.wAmount;
                //}

                if (__UcAmountVM.wAmount == wTotalWithDraw_GroupM) {
                    Gen_Remark();
                }

                RaisePropertyChanged("wTotalWithDraw_GroupM");
                __UcAmountVM.wAmount = wTotalWithDraw_GroupM;
            }
        }
        //Transfer Agent--------------------------------------------------------------------------------------------------------------------------------------------

        private void Load_TransferAgent() {
            #region Set TransferAgent_Data

            if (TransferAgent_Data != null) {
                TransferAgent_Data.CollectionChanged -= TransferAgent_Data_CollectionChanged;
            }

            TransferAgent_Data = new ObservableCollection<TransferAgentModel>();
            TransferAgent_Data.CollectionChanged += TransferAgent_Data_CollectionChanged;
            #endregion
        }


        private async void LoadProgramCentreAgent(string pAgentCodeIn) {
            try {

                GetProgramCentreAgentRt _rt = new GetProgramCentreAgentRt() {
                    pAgentCodeIn = pAgentCodeIn
                };

                GetProgramCentreAgentRp programCentreRp = await __repository.GetProgramCentreAgentAsync(_rt);
                if (programCentreRp.msg == "OK") {
                    if (programCentreRp.wLst != null && programCentreRp.wLst.Any()) {
                        ProgramCentreAgentLst = new ObservableCollection<GetProgramCentreAgentResult>()
                        { new GetProgramCentreAgentResult() { RowID = 0, ProgramName = string.Empty, RefNo = string.Empty  } };

                        foreach (var item in programCentreRp.wLst) {
                            ProgramCentreAgentLst.Add(item);
                        }

                    } else {
                        ProgramCentreAgentLst = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, programCentreRp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
            }
        }

        //Application RefNo--------------------------------------------------------------------------------------------------------------------------------------------

        private async void GetRollingApplication_ByAgentCodeIn(string pAgentCodeIn, string pCurrCode, string pMainType) {
            try {

                GetRollingApplication_ByAgentCodeInRt _rt = new GetRollingApplication_ByAgentCodeInRt() {
                    pAgentCodeIn = pAgentCodeIn
                    ,pCurrCode = pCurrCode
                    ,pMainType = pMainType
                };

                GetRollingApplication_ByAgentCodeInRp _rp = await __repository.GetRollingApplication_ByAgentCodeInAsync(_rt);
                if (_rp.msg == "OK") {

                    GetRollingApplication_ByAgentCodeInResult _tmpresult = null;
                    if (RollingApplication != null) {
                        _tmpresult = RollingApplication;
                    }

                    if (_rp.wLst != null && _rp.wLst.Any()) {
                        RollingApplicationLst = new ObservableCollection<GetRollingApplication_ByAgentCodeInResult>(){ new GetRollingApplication_ByAgentCodeInResult() { RowID = 0, RefNo = "" } };

                        foreach (var item in _rp.wLst) {
                            RollingApplicationLst.Add(item);
                        }

                        if (_tmpresult != null) {
                            if (RollingApplicationLst.Where(q => q.RowID == _tmpresult.RowID).Count() > 0) {
                                RollingApplication = RollingApplicationLst.Where(q => q.RowID == _tmpresult.RowID).First();
                                RaisePropertyChanged("RollingApplication");
                            }
                        }                        

                    } else {
                        RollingApplicationLst = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
            }
        }
        private async void GetRollingApplicationAgent_ByAPPRID(long pAPPRID) {
            try {

                GetRollingApplicationAgent_ByAPPRIDRt _rt = new GetRollingApplicationAgent_ByAPPRIDRt() {
                    pAPPRID = pAPPRID
                };

                GetRollingApplicationAgent_ByAPPRIDRp _rp = await __repository.GetRollingApplicationAgent_ByAPPRIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Any()) {
                        RollingApplicationAgentLst = new ObservableCollection<GetRollingApplicationAgent_ByAPPRIDResult>() { };

                        foreach (var item in _rp.wLst) {
                            RollingApplicationAgentLst.Add(item);
                        }

                    } else {
                        RollingApplicationAgentLst = null;
                    }

                    //fill agent
                    switch (RollingApplication.MainType) {
                        case "ONETIME_TRANSFER":
                            foreach (var item in RollingApplicationAgentLst) {
                                UcAgentVM_Transfer.wAgentCodeIn = item.AgentCodeIn;
                            }
                            break;
                        case "ONETIME_RTN_OTHERS_IOU":
                            ChipRtnPType = "O";
                            foreach (var item in RollingApplicationAgentLst) {
                                UcAgentVM_Repayment.wAgentCodeIn = item.AgentCodeIn;
                                UcAgentVM_Repayment.Reset();
                            }
                            break;
                        default:                            
                            break;
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
            }
        }

        //--------------------------------------------------------------------------------------------------------------------------------------------
        private void Reset_ChipIIOU() {
            wIOURefNo = null;

            Load_ChipIIOURefNo(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode, wLocationGrp_forOS);
        }

        private void Reset_Detail_data() {

            //Clear Chip By Cage
            if (AgentChipsByCage_Full_Data != null) {
                foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data) {
                    item.wWithdrawAmt = 0;
                }
            }

            //Clear IOU Ref
            Reset_ChipIIOU();

            //Clear Chip I Data 存單
            if (ChipTran_I_Data != null) {
                foreach (GetChipTranResult item in ChipTran_I_Data) {
                    item.wWithdrawAmt = 0;
                }
            }

            //Clear Hold Data 凍結存款
            if (Capital_Hold_Data != null) {
                foreach (GetCapitalTran_ByAgent_HoldResult item in Capital_Hold_Data) {
                    item.wWithdrawAmt = 0;
                }
            }

            //Clear Mth Data 月息
            if (Capital_Mth_Data != null) {
                foreach (GetCapitalTran_ByAgent_MthResult item in Capital_Mth_Data) {
                    item.wWithdrawAmt = 0;
                }
            }

            //Clear Store Data 股本
            if (Capital_Store_Data != null) {
                foreach (GetCapitalTran_ByAgent_StoreResult item in Capital_Store_Data) {
                    item.wWithdrawAmt = 0;
                }
            }

            //Clear Freeze Data 股本
            if (Capital_Freeze_Data != null) {
                foreach (GetCapitalTran_ByAgent_FreezeResult item in Capital_Freeze_Data) {
                    item.wWithdrawAmt = 0;
                }
            }


        }

        private void Reset_Detail_To_data() {
            //Clear Repayment data ",Lang.txtIOURecord,"
            if (Repayment_Full_Data != null) {
                foreach (GetIOUOutstandingByAgentResult item in Repayment_Full_Data) {
                    item.wInputIOURtnAmt = 0;
                    item.wInputPenaltyRtnAmt = 0;
                }
            }

            //Clear Allow Freeze data ",Lang.txtIOURecord,"
            if (IOUAllowFreeze_Full_Data != null) {
                foreach (GetIOUAllowFreeze_ByAgentResult item in IOUAllowFreeze_Full_Data) {
                    item.wFreezeAmt = 0;
                }
            }
        }

        private void Reset_ExchangeRate() {
            UcAmountVM_To.IsMonthRate = false;
            if ((Vis_Repayment || Vis_Allow_Freeze) && ChipRtnRateType == "M" && ChipRtnRate != null && ChipRtnCurrCode != null) {

                //if (UcAmountVM.wCurrCode == wCurrCode_forOS) {
                //    wExchangeFxRate = 1;
                //    UcAmountVM_To.IsMonthRate = true;
                //    UcAmountVM_To.wFxRate = 0;
                //} else if (UcAmountVM.wCurrCode == "HKD") {
                //    wExchangeFxRate = 1 / ChipRtnRate;
                //    UcAmountVM_To.wFxRate = ChipRtnRate ?? 0;
                //} else {
                //    //其他貨幣回月RATE 單..先日RATE 轉HKD 再 月RATE 轉其貨幣
                //    wExchangeFxRate = UcAmountVM.wFxRate * (1 / ChipRtnRate);
                //    UcAmountVM_To.wFxRate = ChipRtnRate ?? 0;
                //}

                //如果相同貨幣回月RATE
                if (UcAmountVM.wCurrCode == wCurrCode_forOS) {
                    wExchangeFxRate = 1;
                    //UcAmountVM_To.IsMonthRate = true;
                    UcAmountVM_To.wFxRate = 0;
                } else if (UcAmountVM.wCurrCode == ChipRtnCurrCode) {
                    //如果月RATE SOURCE CURRCODE = 提取貨幣
                    wExchangeFxRate = 1 / ChipRtnRate;

                    decimal _fxratetoHKD = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wCurrCode && q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0;
                    UcAmountVM_To.wFxRate = (ChipRtnRate * _fxratetoHKD) ?? 0;
                } else {
                    //其他貨幣回月RATE 單..先日RATE 轉SOURCE CURRCODE 再 月RATE 轉其貨幣
                    decimal _dayRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wCurrCode && q.wToCurrCode == ChipRtnCurrCode).Select(s => s.wFxRate).FirstOrDefault() ?? 0;
                    wExchangeFxRate = _dayRate * (1 / ChipRtnRate);

                    decimal _fxratetoHKD = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == ChipRtnCurrCode && q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0;
                    UcAmountVM_To.wFxRate = (ChipRtnRate * _fxratetoHKD) ?? 0;
                }

                if (SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wCurrCode && q.wToCurrCode == wCurrCode_forOS).Any()) {
                    wPen_ExchangeFxRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wCurrCode && q.wToCurrCode == wCurrCode_forOS).Select(s => s.wFxRate).FirstOrDefault();
                } else {
                    wPen_ExchangeFxRate = 1;
                }

            } else if (SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wCurrCode && q.wToCurrCode == wCurrCode_forOS).Any()) {
                wExchangeFxRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wCurrCode && q.wToCurrCode == wCurrCode_forOS).Select(s => s.wFxRate).FirstOrDefault();
                UcAmountVM_To.wFxRate = 0;
            } else if (!string.IsNullOrEmpty(UcAmountVM.wCurrCode)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissingFxRate_All);
                UcAmountVM_To.wFxRate = 0;
            }
        }

        private void Reset_UcAmountVm_SepcialCurr() {
            //if (FinancialActionType == "REPAYMENT" && ChipRtnRateType == "M") {
            //    //Set Default CurrCode
            //    if (UcAmountVM.wCurrCode != "HKD" && UcAmountVM.wCurrCode != UcAmountVM_To.wCurrCode) {
            //        UcAmountVM.wCurrCode = "HKD";
            //    }

            //    UcAmountVM.SpecialCurr = "HKD," + UcAmountVM_To.wCurrCode;
            //    UcAmountVM.IsShowSpecialCurr = true;
            //} else {
            UcAmountVM.SpecialCurr = "";
            UcAmountVM.IsShowSpecialCurr = false;
            UcAmountVM.IsShowAllCurrAva = true;
            //}
        }

        private void Raise_Vis_Detail() {
            RaisePropertyChanged("Vis_StoreType");
            RaisePropertyChanged("Vis_RepaymentType");

            RaisePropertyChanged("Vis_IOURefNo");
            RaisePropertyChanged("Vis_AgentChipI");
            RaisePropertyChanged("Vis_Repayment");
            RaisePropertyChanged("Vis_Allow_Freeze");

            RaisePropertyChanged("Vis_MthInterest_Detail");
            RaisePropertyChanged("Vis_Freeze_Detail");
            RaisePropertyChanged("Vis_Hold_Detail");
            RaisePropertyChanged("Vis_Store_Detail");
            RaisePropertyChanged("Vis_IOUStore_Detail");
            RaisePropertyChanged("Vis_GroupM_Detail");


            RaisePropertyChanged("Vis_txtDetailHeader");
            RaisePropertyChanged("txtDetailHeader");


            RaisePropertyChanged("Vis_RefNo");
            RaisePropertyChanged("Vis_Date_Insert");
            RaisePropertyChanged("Vis_DayIssueInterest");
            RaisePropertyChanged("Vis_InterestRate");
            RaisePropertyChanged("Vis_MIType");
            RaisePropertyChanged("Vis_OperateRefNo");
            RaisePropertyChanged("Vis_ForeignRefNo");
            RaisePropertyChanged("Vis_BPlayRefNo");
            RaisePropertyChanged("Vis_Program");

            RaisePropertyChanged("Vis_APPRefNo");
        }

        private async void SendMessage(long? rowid, TransferCentreModel pTCM) {
            if (pTCM.TransferCentreResult.FirstOrDefault().wTransferType == "CHIP") {

                string _wTranType = pTCM.TransferCentreResult.Where(q => q.wTransferType == "CHIP").GroupBy(g => g.wTranType).FirstOrDefault().Key;
                string _wCurrCode = pTCM.TransferCentreResult.Where(q => q.wTransferType == "CHIP").GroupBy(g => g.wCurrCode).FirstOrDefault().Key;
                decimal wAmount = pTCM.TransferCentreResult.Where(q => q.wTransferType == "CHIP" && q.wIsInternalTran == 'N' && q.wTranAgentCodeIn == UcAgentVM.wAgentCodeIn
                && q.wCurrCode == _wCurrCode && q.wTranType == _wTranType).Sum(s => s.wAmount).Value;

                if (__printObjData == null) {
                    GetChipTran_RowIDRp _u = await __repository.GetChipTran_RowIDAsync(rowid ?? 0);
                    if (_u.msg == "OK" && _u.wLst != null) {
                        __printObjData = _u;
                    }
                }
                if (__printObjData != null && __printObjData.wLst != null) {
                    Func.SendMoniterMessage(new DualMonDataModel() {
                        wAgentCode = UcAgentVM.wAgentCode,
                        wAgentCName = UcAgentVM.wAgentCName,
                        wType = "CHIP_B",
                        wTranType = __printObjData.wLst.wTranType,
                        wAmount = wAmount,
                        wTotalAmount = (__printObjData.wLst.wDepositor == UcAgentVM.wAgentCName || __AuthLst.Where(q => q.wCName == __printObjData.wLst.wDepositor).Any()) ? __printObjData.wLst.wTotalCashChip : null
                    });
                }

                PostIPad3Bo(IPAD3BOType.Post_CardAction, new Ipad3Bo_PostAgentCardActionModel() {
                    pdevice = LoginInfo.wDevice,
                    ptoken = "",
                    wAccountType = UcAgentVM.AgentData.wAccountType,
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wAgentCode = UcAgentVM.wAgentCode,
                    wCName = UcAgentVM.AgentData.wCName,
                    wLanguage = UcAgentVM.AgentData.wLang1,
                    pAgentType_AP = "A",
                    pAction = (_wTranType == "CR") ? "W" : "D",
                    wCurrCode = _wCurrCode,
                    wAmount = wAmount
                });

            }
        }

        private void Save_Image() {
            if (UcPhotoVM.SaveFile(__CustomerRID, base.UpdateUserRid ?? 0)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //PopupClose(true);
            }
        }

        private void Cal_TotalTransfer() {

            decimal _rtn = 0;
            if (TransferAgent_Data != null) {
                _rtn = TransferAgent_Data.Sum(q => q.wAmount);
            }

            if (AreaType != "O") {
                UcAmountVM.wAmount = _rtn;
            } else {
                UcAmountVM_To.wAmount_Win = _rtn;
            }
        }

        private async void BecomeShareHolderSMS() {
            if (SysInfo.GetLoginInfoSysParam("IS_SEND_SMS_BECOMESHAREHOLDER", "") == "Y") {//2019-10-15 R#63634,OP#34381停止发送股東新入股SMS,因為SUNERP會籍已升級SMS中尊皇已經有SMS,所以需要取代它了
                GetCreditTranCapitalAmtRt pCreditTranCapitalAmtRt = new GetCreditTranCapitalAmtRt() {
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    pCurrCode = UcAmountVM.wCurrCode,
                    pStatus = 'O'
                };
                GetCreditTranCapitalAmtRp _u = await __repository.GetCreditTranCapitalAmtAsync(pCreditTranCapitalAmtRt);
                GetCreditTranCapitalAmtResult capitalAmtResult = _u.wLst.FirstOrDefault();

                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_BECOMESHAREHOLDER_V2", "") == "Y") {//2018-03-13 R#45461，OP#16177,新開戶及新會籍SMS,新入股股東部分
                    if ((capitalAmtResult.wCapitalAmt - capitalAmtResult.wCapitalAmtDiff) == 0 && (capitalAmtResult.wForeignCapitalAmt - capitalAmtResult.wForeignCapitalAmtDiff) == 0 &&
                         (capitalAmtResult.wCapitalAmtDiff + capitalAmtResult.wForeignCapitalAmtDiff) >= 5000000) {// 當股本由0增加至500萬或以上時，系統自動發出這則訊息，股本包括海外股本
                        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        _smsModel.SMSType = SMSTemplateType.SMS_BECOMESHAREHOLDER;
                        _smsModel.wCurrCode = UcAmountVM.wCurrCode;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        smsModelList.Add(_smsModel);
                        BaseSetSMS(smsModelList);
                    }
                } else {
                    if ((capitalAmtResult.wCapitalAmt - capitalAmtResult.wCapitalAmtDiff) == 0 && capitalAmtResult.wCapitalAmtDiff > 0) {
                        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                        _smsModel.SMSType = SMSTemplateType.SMS_BECOMESHAREHOLDER;
                        _smsModel.wCurrCode = UcAmountVM.wCurrCode;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                        smsModelList.Add(_smsModel);
                        BaseSetSMS(smsModelList);
                    }
                }
            }
        }

        private void SendEasyBetSMS() {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_EASYBET_FUNDIN;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.RowID = wTelebetTranDtlRowID;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }

        private void SendTelbetAgentWalletSMS(string pAgentCodeIn, string pGuid) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_TELB_AGENT_WALLET", "") == "Y") {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = pAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_TELB_AGENT_WALLET;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pGuid = pGuid;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }
        }

        private void SendTelbetWalletSMS(string pAgentCodeIn, string pGuid) {
            //if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_TELB_AGENT_WALLET", "") == "Y") {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = pAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_SCMV3_TELB_WALLET;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pGuid = pGuid;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
            // }
        }

        private async void SetChipTranDtlTelebet(SetChipTranDtlTelebetRt pRt) {
            await __repository.SetChipTranDtlTelebetAsync(pRt);
        }

        private async void SetPropsChipTran(GetPropsChipTran_StoreResult pData) {
            await __repository.SetPropsChipTran(pData, 'U');
        }

        private async void UpdateTelebetPropsChipTran(long telebetPropsChipRowId, string inputGuid, long pUpdBy) {
            await __repository.SetTelebetPropsChipTranByRowIdAsync(telebetPropsChipRowId, inputGuid, pUpdBy);
        }

        public async void GetTelebetPropsChipTranListByRowID_SysStatus(long rowId) {
            GetTelebetPropsChipTranListByRowIDRp _u = await __repository.GetTelebetPropsChipTranListByRowID(new GetTelebetPropsChipTranListByRowIDRt() { pRowID = rowId });

            if (_u.wRecordCount > 0) {
                GetTelebetPropsChipTranListByRowIDResult _data = _u.wLst.FirstOrDefault();
                if (_data.SysStatus == 'S') {
                    Set_FlowPage(new FlowModel() {
                        bFunctionCd = FunctionCd,
                        bFlowCd = FlowCd,
                        bActionType = ActionType.EDIT,
                        pTelebetTranDtlRowID = rowId
                    }, !(PageActionType == ActionType.INSERT), 999);
                } else if (_data.SysStatus == 'I') {
                    return;
                }
            } else {
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pTelebetTranDtlRowID = rowId
                }, !(PageActionType == ActionType.INSERT), 999);
            }
        }

        private async void SetChipTranMapping(SetChipTranMappingRt pRt) {
            await __repository.SetChipTranMapping(pRt);
        }

        private async void UpdateTelebetTranDtl(string pGuid) {
            if (__isEnableEasybeyOneTimeSave != "Y") {
                GetTelebetTranDtlRp _u = await __repository.GetTelebetTranDtl(new GetTelebetTranDtlRt() { pRowID = wTelebetTranDtlRowID });

                if (_u.wRecordCount > 0) {
                    GetTelebetTranDtlResult _tranDtldata = _u.wLst.FirstOrDefault();
                    _tranDtldata.wGuid = pGuid;

                    SetTelebetTranDtlRp _setTranDtlRp = await __repository.SetTelebetTranDtl(_tranDtldata, this.FunctionCd, IsEastBetNewFlow, 'U');
                }
            }
            if (IsEastBetNewFlow == "Y")
                SendEasyBetSMS();
        }


        /// <summary>
        /// OP#17393
        /// </summary>
        /// <param name="pGuid"></param>
        private async void UpdateTelebetAgentWalletTran(string pGuid) {
            //
            // wTelebetWalletRowID
            //先用wTelebetWalletRowID Get  eTelebetAgentWalletTran, 然后 Update  wChipGuid
            //update  telb.eTelebetAgentWalletTran set wChipGuid = pChipGuid  where rowid = wTelebetWalletRowID
            GetTelebetAgentWalletTranByRowIDRp _u = await __repository.GetTelebetAgentWalletTranByRowID(new GetTelebetAgentWalletTranByRowIDRt() { pRowID = wTelebetWalletRowID });

            if (_u.wRecordCount > 0) {
                _u.wLst.ToList().ForEach(r => {
                    r.wChipGuid = pGuid;
                    r.wStatus = "C";
                    r.RecordState = "U";
                });
                SetProcessTelebetAgentWalletTranRt _rt = new SetProcessTelebetAgentWalletTranRt() {
                    pData = _u.wLst,
                    pFunctionCD = this.FunctionCd,
                    pIsEastBetNewFlow = IsEastBetNewFlow,
                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bCageCodeIn = LoginInfo.wCageCodeIn

                };
                SetProcessTelebetAgentWalletTranRp _setTranDtlRp = await __repository.SetProcessTelebetAgentWalletTran(_rt);
                if (_setTranDtlRp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _setTranDtlRp.msg);
                } else {
                    SendTelbetAgentWalletSMS(UcAgentVM.wAgentCodeIn, _u.wLst.Select(s => s.wGuid).FirstOrDefault());
                }
            }
        }
        /// <summary>
        /// 2018-11-14 R#52752  SCM V3 
        /// </summary>
        /// <param name="pTelebetWalletUUID"></param>
        private void SetProcessTelebetWalletTranComplete(string pTelebetWalletUUID) {
            ////要更新SUNERP.dbo.TelebetWalletTran
            SendTelbetWalletSMS(UcAgentVM.wAgentCodeIn, pTelebetWalletUUID);
        }

        /// <summary>
        /// E城出碼確認好E投部分最後一步一次性過
        /// </summary>
        /// <param name="pTelebetTranDtlRowID"></param>
        private void SCMv3TeleBetApprovalFundInComplete(long pTelebetTranDtlRowID) {
            SendSCMv3BuyChipSMS(pTelebetTranDtlRowID); //R#52772，OP#23490, [UI] V1買碼SMS，“買碼（電投戶口）” （聯盟E城）, A數和B數都需要發
            SendSCMv3TelebetAgentBuyPointSMS(pTelebetTranDtlRowID);
            if (!string.IsNullOrEmpty(((FinancialCentreModel)ParamIn).wOperateRefNo)) {
                SendOpTeleBetMonitoringSMS(((FinancialCentreModel)ParamIn).wAdmissionID);
            }
        }


        /// <summary>
        /// 2018-11-14 R#54917  SCM V3 
        /// </summary>
        /// <param name="pTelebetTranDtlRowID"></param>
        private void SCMv3EasyBetApprovalFundInComplete(long pTelebetTranDtlRowID, string pTelebetWalletUUID, string pAgentCodeIn) {
            SendTelbetWalletSMS(pAgentCodeIn, pTelebetWalletUUID);
            SendSCMv3TelebetFundOutToEasyBetSMS(pTelebetTranDtlRowID);
        }

        private void SendSCMv3BuyChipSMS(long pTelebetTranDtlRowID) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.RowID = pTelebetTranDtlRowID;
            _smsModel.SMSType = SMSTemplateType.SMS_SCMV3_TELB_BUYCHIP;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }

        private async void SendOpTeleBetMonitoringSMS(long pAdmissionID) {
            SendOpTeleBetMonitoringSMSRt _rt = new SendOpTeleBetMonitoringSMSRt() {
                pAdmissionID = pAdmissionID
            };

            SendOpTeleBetMonitoringSMSRp _rp = await __repository.SendOpTeleBetMonitoringSMSAsync(_rt);
            if (_rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private void SendSCMv3TelebetFundOutToEasyBetSMS(long pTelebetTranDtlRowID) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.RowID = pTelebetTranDtlRowID;
            _smsModel.SMSType = SMSTemplateType.SMS_SCMV3_TELB_FUND_OUT_TO_EASYBET;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }

        private void SendSCMv3TelebetAgentBuyPointSMS(long pTelebetTranDtlRowID) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.RowID = pTelebetTranDtlRowID;
            _smsModel.SMSType = SMSTemplateType.SMS_SCMV3_TELB_AGENT_BUYPOINT;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }

        /// <summary>
        /// OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wGuid)
        /// </summary>
        /// <param name="pGuid"></param>
        private async void UpdateIVRActionVerifyRequestDtlGuid(string pGuid) {
            GetIVRActionVerifyRequestDtlByRid_StoreRp _u = await __repository.GetIVRActionVerifyRequestDtlByRid_Store(new GetIVRActionVerifyRequestDtlByRid_StoreRt() { pIVRActionVerifyRequestRowId = __wIVRActionVerifyRequestDtlRid });
            if (_u.wRecordCount > 0) {
                _u.wLst.ToList().ForEach(r => {
                    r.wTranGuid = pGuid;
                    r.RecordState = "U";

                });
                SetIVRActionVerifyRequestDtlRt _rt = new SetIVRActionVerifyRequestDtlRt() {
                    pData = _u.wLst
                };
                SetIVRActionVerifyRequestDtlRp _setRequestDtlRp = await __repository.SetIVRActionVerifyRequestDtl(_rt);
                if (_setRequestDtlRp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _setRequestDtlRp.msg);
                }
            }

        }

        private async void CheckAgentIsCreateQualified(string pAgentCodeIn) {
            SetBaseRp _u = await __repository.CheckAgentIsCreateQualified(new CheckAgentIsCreateQualifiedRt() { pAgentCodeIn = pAgentCodeIn });
            if (_u.msg != "OK") {
                ShowMessage(DialogType.Error, _u.msg);
            }

        }

        private async void LoadAgentOverdueMarkerSummaryByAgentCodeIn(string pAgentCodeIn) {
            IsChipBNotify = false;
            if (FinancialServiceType == "TRANSFER" || FinancialServiceType == "WITHDRAWAL" || FinancialServiceType == "DEPOSIT") {
                if (string.IsNullOrWhiteSpace(pAgentCodeIn)) {
                    return;
                }
                var _rp = await __repository.GetAgentOverdueMarkerSummaryByAgentCodeInAsync(new GetAgentOverdueMarkerSummaryByAgentCodeInRt { pAgentCodeIn = pAgentCodeIn });
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        if (_rp.wLst[0].IsChipBNotify == "Y") {
                            IsChipBNotify = true;
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        //2019-08-19 客人名稱名稱中客人黑名單時需要彈出提示並顯示
        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist, bool isAddNew) {
            var _rp = await __repository.GetBlackListInfoByMatchKeyV2(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });
            if (_rp.msg == "OK") {
                //記錄有提示的黑名單
                List<BlackListItem> _BlackListItem = new List<BlackListItem>();
                bool _isMatch = (_rp.wLst != null && _rp.wLst.Count() > 0);
                if (isAddNew) {
                    AddBlackListMatch(pChecklist[0].LogType, pChecklist[0].AgentCodeIn, pChecklist[0].CustomerRID, pChecklist[0].CustName, _isMatch);
                }
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    foreach (var item in _rp.wLst) {
                        string _blackListType = "";
                        _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;

                        byte[] pbyte = null;
                        if (item.PhotoData != null) {
                            pbyte = item.PhotoData.Bytes;
                        }
                        _BlackListItem.Add(new BlackListItem() {
                            BlackListName = item.BlackListName,
                            BlackListType = _blackListType,
                            BlackListCompName = item.BlackListCompName,
                            IDNo = item.IDNo,
                            IDTypeName = item.IDTypeName,
                            BirthDate = item.BirthDate,
                            IsMatchBirthDate = item.IsMatchBirthDate,
                            IsMatchIDNo = item.IsMatchIDNo,
                            IsMatchName = item.IsMatchName,
                            Remark = item.Remark,
                            //Photo = _image,
                            PhotoByte = pbyte,
                            PhotoGuid = item.PhotoUUID
                        });
                    }

                    Messenger.Default.Send(new BlackLstMessage {
                        Title = Lang.txtBalckLst,
                        BlackList = _BlackListItem
                    });
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        /// <summary>
        /// 記錄現時的戶口或客人是否中了黑名單
        /// </summary>
        private void AddBlackListMatch(string pLogType, string pAgentCodeIn, long? pCustomerRID, string pCustName, bool pIsMatch) {
            BlackListMatchModel _item = __blackListMatchList.Where(s => s.pLogType == pLogType && s.pAgentCodeIn == pAgentCodeIn && s.pCustomerRID == pCustomerRID && s.pCustName == pCustName).FirstOrDefault();
            if (_item != null) {
                __blackListMatchList.Remove(_item);
            }
            __blackListMatchList.Add(new BlackListMatchModel() {
                pLogType = pLogType,
                pAgentCodeIn = pAgentCodeIn,
                pCustomerRID = pCustomerRID,
                pCustName = pCustName,
                IsMatch = pIsMatch
            });
        }

        /// <summary>
        /// Check是否黑名單記錄
        /// </summary>
        /// <param name="pAgentCodeIn"></param>
        /// <param name="pCustomerRID"></param>
        /// <param name="pCustName"></param>
        /// <returns></returns>
        private bool CheckIsBlackListTran(string pAgentCodeIn, long? pCustomerRID, string pCustName) {
            if (__blackListMatchList.Where(s => s.pLogType == "AGENT" && s.pAgentCodeIn == pAgentCodeIn && s.IsMatch == true).Count() > 0) {
                return true;
            }
            if (pCustomerRID != null) {
                if (__blackListMatchList.Where(s => s.pLogType == "CUST" && s.pCustomerRID == pCustomerRID && s.IsMatch == true).Count() > 0) {
                    return true;
                }
            } else {
                if (__blackListMatchList.Where(s => s.pLogType == "CUST" && !string.IsNullOrEmpty(s.pCustName) && s.pCustName == pCustName && s.IsMatch == true).Count() > 0) {
                    return true;
                }
            }


            return false;
        }

        
        public async void OnPopCapital_FreezeSource(object record) {
            CreatePopCapital_FreezeSource(((GetIOUOutstandingByAgentResult)record).wIOURid, ((GetIOUOutstandingByAgentResult)record).wRefNo);
        }

        public void SetRollingApplicationMainType() {

            string value = "";

            if (FinancialServiceType == "TRANSFER") {
                value = "ONETIME_TRANSFER";
            }

            if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "CHIPB") {
                value = "ONETIME_WITHDRAW";
            }

            if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "CHIPB" && FinancialActionType == "REPAYMENT") {
                value = "ONETIME_RTN_OTHERS_IOU";
            }

            //開工MAINTYPE = ""
            if (!string.IsNullOrEmpty(wRollingBatchGuid)) {
                value = "";
            }

            if (value != __RollingApplicationMainType) {
                __RollingApplicationMainType = value;
                if (UcAgentVM.AgentData != null && UcAgentVM.AgentData.wIsCF_NON_STANDARD == 'Y') {
                    GetRollingApplication_ByAgentCodeIn(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode, value);
                }
            }
                
        }
        #endregion

        #region Visibility

        public bool Vis_Centre { get { return FinancialServiceType != null; } }

        public bool Vis_FinancialActionType { get { return !string.IsNullOrEmpty(FinancialActionType) && !new string[] { "HOLD" }.Contains(FinancialTranType); } }

        public bool Vis_AreaType { get { return !new string[] { "HOLD" }.Contains(FinancialTranType); } }

        public bool Vis_StoreType { get { return FinancialTranType == "CHIPI" && FinancialServiceType == "DEPOSIT"; } }

        public bool Vis_RepaymentType { get { return FinancialActionType == "REPAYMENT"; } }



        public bool Vis_AgentChipsByCage {
            get {
                if (FinancialTranType == "CHIPB") {
                    return true;
                }
                return false;
            }
        }

        public bool Vis_AgentChipI {
            get {
                if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "CHIPI") {
                    return true;
                }
                return false;
            }
        }

        public bool Vis_IOURefNo {
            get {
                if (FinancialServiceType == "DEPOSIT" && FinancialTranType == "CHIPI") {
                    return true;
                }
                return false;
            }
        }

        public bool Vis_MthInterest_Detail {
            get {
                if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "MTHINTEREST") {
                    return true;
                }
                return false;
            }
        }

        public bool Vis_Freeze_Detail {
            get {
                if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "FREEZE") {
                    return true;
                }
                return false;
            }
        }

        public bool Vis_Hold_Detail {
            get {
                if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "HOLD") {
                    return true;
                }
                return false;
            }
        }

        public bool Vis_Store_Detail {
            get {
                if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "CAPITAL") {
                    return true;
                }
                return false;
            }
        }

        public bool Vis_GroupM_Detail {
            get {
                if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "GROUPM") {
                    return true;
                }
                return false;
            }
        }

        public bool Vis_IOUStore_Detail {
            get {
                if (FinancialServiceType == "WITHDRAWAL" && FinancialTranType == "IOUSTORE") {
                    return true;
                }
                return false;
            }
        }


        public bool Vis_OverSeaTransfer { get { return AreaType == "O"; } }

        public bool Vis_txtDetailHeader { get { return Vis_AgentChipsByCage || Vis_AgentChipI || Vis_IOURefNo || Vis_MthInterest_Detail || Vis_Freeze_Detail || Vis_Hold_Detail || Vis_Store_Detail || Vis_IOUStore_Detail || Vis_GroupM_Detail; } }


        public bool Vis_Transfer {
            get {
                return FinancialServiceType == "TRANSFER";
            }
        }

        public bool Vis_Transfer_Agent {
            get {
                return RollingApplication == null || RollingApplication.RowID == 0;
            }
        }

        public bool Vis_Repayment {
            get {
                RaisePropertyChanged("Enable_Repayment");
                return FinancialActionType == "REPAYMENT";
            }
        }

        public bool Vis_Allow_Freeze {
            get {
                return (FinancialServiceType == "DEPOSIT" && FinancialTranType == "FREEZE") || FinancialActionType == "FREEZE";
            }
        }

        public bool Vis_ChipRtnRate {
            get {
                return ChipRtnRateType == "M" ? true : false;
            }
        }

        public bool Vis_ChipRtnRateType {
            get {
                if (Vis_Repayment && Repayment_Full_Data != null) {

                    if (Repayment_Full_Data.Where(q => q.wRateType == 'M').Count() > 0) {
                        return AreaType == "O" || FinancialTranType == "CHIPI" ? true : false;
                    } else {
                        if (ChipRtnRateType != "D") {
                            ChipRtnRateType = "D";
                        }
                        return false;
                    }

                } else if (Vis_Allow_Freeze && IOUAllowFreeze_Full_Data != null) {
                    if (IOUAllowFreeze_Full_Data.Where(q => q.wRateType == 'M').Count() > 0) {
                        return AreaType == "O" || FinancialTranType == "CHIPI" ? true : false;
                    } else {
                        if (ChipRtnRateType != "D") {
                            ChipRtnRateType = "D";
                        }
                        return false;
                    }
                } else {
                    if (ChipRtnRateType != "D") {
                        ChipRtnRateType = "D";
                    }
                    return false;
                }

            }
        }

        public bool Vis_RtnPenalty {
            get {
                ////Reset
                //if (!(Vis_ChipRtnRate && UcAmountVM.wCurrCode != UcAmountVM_To.wCurrCode)) {
                //    UcAmountVM_To_Penalty.wAmount_Win = 0;
                //}                
                //return Vis_ChipRtnRate && UcAmountVM.wCurrCode != UcAmountVM_To.wCurrCode;
                return false;
            }
        }

        public bool Vis_AutoAdjust {
            get {
                IsAutoAdjust = true;
                return !Vis_ChipRtnRate;
            }
        }

        public bool Vis_WithStore { get { return new string[] { "TRANSFER", "WITHDRAWAL" }.Contains(FinancialServiceType) && FinancialActionType != "REPAYMENT" && AreaType == "O"; } }

        //Capital Field------------------------------------------------------------------------------------------------------------------------------------
        public bool Vis_RefNo {
            get {
                bool _rtn = (FinancialServiceType == "DEPOSIT" && new string[] { "MTHINTEREST", "HOLD", "CHIPI" }.Contains(FinancialTranType))
                    || (FinancialServiceType == "WITHDRAWAL" && new string[] { "MTHINTEREST", "HOLD" }.Contains(FinancialActionType));
                if (((SysInfo.GetLoginInfoSysParam("IS_AUTOGEN_CHIPI_D_REFNO") == "Y") && FinancialTranType == "CHIPI") ||
                    ((SysInfo.GetLoginInfoSysParam("IS_AUTOGEN_CAPITALH_REFNO") == "Y") && FinancialTranType == "HOLD") ||
                    ((SysInfo.GetLoginInfoSysParam("IS_AUTOGEN_CAPITALM_REFNO") == "Y") && FinancialTranType == "MTHINTEREST")
                    )
                    _rtn = false;

                return _rtn;
            }
        }

        public bool Vis_Date_Insert {
            get {
                return (FinancialServiceType == "DEPOSIT" && new string[] { "MTHINTEREST", "HOLD", "CAPITAL" }.Contains(FinancialTranType))
                  || (FinancialServiceType == "WITHDRAWAL" && new string[] { "MTHINTEREST", "HOLD" }.Contains(FinancialActionType));
            }
        }

        public bool Vis_DayIssueInterest {
            get {
                return FinancialTranType == "MTHINTEREST" && new string[] { "DEPOSIT" }.Contains(FinancialServiceType);
            }
        }

        public bool Vis_InterestRate { get { return (FinancialTranType == "MTHINTEREST") && new string[] { "DEPOSIT" }.Contains(FinancialServiceType); } }
        //2019-09-16  月息單管理 ->新增（綜合理財）UI ADD 新月息
        public bool Vis_MIType { get { return (FinancialTranType == "MTHINTEREST") && new string[] { "DEPOSIT" }.Contains(FinancialServiceType); } }

        public bool Vis_OperateRefNo { get { return (FinancialTranType == "HOLD") && new string[] { "DEPOSIT" }.Contains(FinancialServiceType); } }

        public bool Vis_ForeignRefNo { get { return (FinancialTranType == "HOLD") && new string[] { "DEPOSIT" }.Contains(FinancialServiceType); } }

        public bool Vis_BPlayRefNo { get { return (FinancialTranType == "HOLD") && new string[] { "DEPOSIT" }.Contains(FinancialServiceType); } }
        public bool Vis_Program { get { return (FinancialTranType == "HOLD") && new string[] { "DEPOSIT" }.Contains(FinancialServiceType); } }

        public bool Vis_UcAgentVM_Repayment {
            get {
                return ChipRtnPType == "O";
            }
        }

        public bool Vis_Repayment_Ageent {
            get {
                return RollingApplication == null || RollingApplication.RowID == 0;
            }
        }

        public bool Vis_APPRefNo { get { return 
                    UcAgentVM.AgentData != null && UcAgentVM.AgentData.wIsCF_NON_STANDARD == 'Y' 
                    && FinancialTranType == "CHIPB"
                    && FinancialServiceType != "DEPOSIT"
                    && new string[] { "CHIPB" }.Contains(FinancialTranType)
                    && new string[] { "REPAYMENT", "CASH", "" }.Contains(FinancialActionType);
                //&& !string.IsNullOrEmpty(wRollingBatchGuid)
            } }

        #endregion

        #region Busy

        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }

        private bool __isBusy2;
        public bool IsBusy2 { get { return __isBusy2; } set { Set(() => IsBusy2, ref __isBusy2, value); } }

        private bool __isBusy3;
        public bool IsBusy3 { get { return __isBusy3; } set { Set(() => IsBusy3, ref __isBusy3, value); } }

        private bool __isBusy4;
        public bool IsBusy4 { get { return __isBusy4; } set { Set(() => IsBusy4, ref __isBusy4, value); } }

        private bool __isBusy_Mth;
        public bool IsBusy_Mth { get { return __isBusy_Mth; } set { Set(() => IsBusy_Mth, ref __isBusy_Mth, value); } }

        private bool __isBusy_Hold;
        public bool IsBusy_Hold { get { return __isBusy_Hold; } set { Set(() => IsBusy_Hold, ref __isBusy_Hold, value); } }

        private bool __isBusy_Store;
        public bool IsBusy_Store { get { return __isBusy_Store; } set { Set(() => IsBusy_Store, ref __isBusy_Store, value); } }

        private bool __isBusy_Freeze;
        public bool IsBusy_Freeze { get { return __isBusy_Freeze; } set { Set(() => IsBusy_Freeze, ref __isBusy_Freeze, value); } }

        private bool __isBusy_Allow_Freeze;
        public bool IsBusy_Allow_Freeze { get { return __isBusy_Allow_Freeze; } set { Set(() => IsBusy_Allow_Freeze, ref __isBusy_Allow_Freeze, value); } }

        private bool __isBusy_IOUStore;
        public bool IsBusy_IOUStore { get { return __isBusy_IOUStore; } set { Set(() => IsBusy_IOUStore, ref __isBusy_IOUStore, value); } }

        private bool __isBusy_GroupM;
        public bool IsBusy_GroupM { get { return __isBusy_GroupM; } set { Set(() => IsBusy_GroupM, ref __isBusy_GroupM, value); } }

        #endregion


        public class WithdrawLimitSMSRequest {
            public string pSMSType { get; set; }
            public string pAgentCodeIn { get; set; }
            public long? pRowID { get; set; }
            public string pUUID { get; set; }
            public string pCageCName { get; set; }
            public string pCageEName { get; set; }
            public int pCompNo { get; set; }
            public string pCageCodeIn { get; set; }
            public long? pUpdBy { get; set; }
            public long? pAuthBy { get; set; }
            public decimal? pCashOutAmt { get; set; }
            public string pRemark { get; set; }
            public bool pIsWithdraw { get; set; }
            public decimal pDailyCashOutAmt { get; set; }
            public decimal pDailyCashInAmt { get; set; }
            public string pFinancialServiceType { get; set; }
            public DateTime pUpdDT { get; set; }
            public string pDepositor { get; set; }
        }
    }

    public class TransferAgentModel : INotifyPropertyChanged {

        private string __wAgentCodeIn;
        private string __wAgentCodeDisplay;
        private string __wAgentCode;
        private string __wCName;
        private string __wCurrCode;
        private decimal __wAmount;
        private string __wRemark;

        public string wAgentCodeIn { get { return __wAgentCodeIn; } set { __wAgentCodeIn = value; RaisePropertyChanged("wAgentCodeIn"); } }
        public string wAgentCodeDisplay { get { return __wAgentCodeDisplay; } set { __wAgentCodeDisplay = value; RaisePropertyChanged("wAgentCodeDisplay"); } }
        public string wAgentCode { get { return __wAgentCode; } set { __wAgentCode = value; RaisePropertyChanged("wAgentCode"); } }
        public string wCName { get { return __wCName; } set { __wCName = value; RaisePropertyChanged("wCName"); } }
        public string wCurrCode { get { return __wCurrCode; } set { __wCurrCode = value; RaisePropertyChanged("wCurrCode"); } }
        public decimal wAmount { get { return __wAmount; } set { __wAmount = value; RaisePropertyChanged("wAmount"); } }
        public string wRemark { get { return __wRemark; } set { __wRemark = value; RaisePropertyChanged("wRemark"); } }

        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;

        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }


    }
}
