using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.EMI.EMIService;
using RollsMary.EMI.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.EMI.ViewModel {
    public class UsrChipTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUserVM != null) {
                __ucUserVM.PropertyChanged -= __ucUserVM_PropertyChanged;
                __ucUserVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrChipTranDtlViewModel>(TypeKey);
        }

        private EMIRepository __repository = new EMIRepository();
        private GetUsrChipTran_RefNoRp _printObjData;

        private struct ChipAction {
            public const string WITHDRAWAL = "WITHDRAWAL";
            public const string DEPOSIT = "DEPOSIT";
            public const string EDIT = "EDIT";
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.USRCHIPTRANDTL;
            ModuleTitle = ViewModelCode.USRCHIPTRANLST;

            base.Set_ViewModel();
        }
        public override void Preload() {
            GenTransferGuid();

            if (ParamIn != null) {
                UsrChipTranResult = new GetUsrChipTran_RefNoResult();

                IsInsertMode = false;

                if (ParamIn is FinancialCentreModel) {
                    TitleName = Lang.txtUsrChipTran;
                    base.FunctionCd = ViewModelCode.USRCHIPTRANDTL;
                    ModuleTitle = Lang.txtUsrChipTran;
                    this.Type = "B";
                    VisIOURefNo = Visibility.Collapsed;
                }
            }
            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }
            if (ParamIn != null && ParamIn.bActionType == ActionType.INSERT) {
                Set_CommandEnable(CommandLst.PrintCommand, false);
            }
            if (LoginInfo.wLineGrp == "")
                wRateEnable = false;
            LoadData();
            base.Preload();
        }

        private GetUsrChipTran_RefNoResult __UsrChipTranResult;
        public GetUsrChipTran_RefNoResult UsrChipTranResult { get { return __UsrChipTranResult; } set { Set(() => UsrChipTranResult, ref __UsrChipTranResult, value); } }

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = false;
                    //_UcCompanyVM.IsShowAllCompany = true;
                    __UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    __UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
                }
                return __UcCompanyVM;
            }
        }

        //private UcAgentViewModel __ucAgentVM;

        //public UcAgentViewModel UcAgentVM {
        //    get {
        //        if (__ucAgentVM == null) {
        //            __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
        //            __ucAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
        //        }
        //        return __ucAgentVM;
        //    }
        //}

        //void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

        //    if (e.PropertyName == "wAgentCodeIn") {
        //        UcCustomerVM.wAgentCodeIn = __ucAgentVM.wAgentCodeIn;
        //        Load_ChipIIOURefNo(__ucAgentVM.wAgentCodeIn, __ucAmountVM.wCurrCode);

        //        LoadAuth();

        //        //send message to Monitor
        //        if (LoginInfo.wIsCounter) {
        //            if (UsrChipTranResult.wType == 'B' && PageActionType == ActionType.INSERT) {
        //                Func.SendMoniterMessage(new DualMonDataModel() {
        //                    wAgentCode = UcAgentVM.wAgentCode,
        //                    wAgentCName = UcAgentVM.wAgentCName,
        //                    wType = "CHIP_B",
        //                    wTranType = UsrChipTranResult.wTranType
        //                });
        //            }
        //        }
        //    }
        //}

        //private UcCustomerViewModel __ucCustomerVM;
        //public UcCustomerViewModel UcCustomerVM {
        //    get {
        //        if (__ucCustomerVM == null) {
        //            __ucCustomerVM = new UcCustomerViewModel();
        //        }
        //        return __ucCustomerVM;
        //    }
        //}

        private UcAmountViewModel __ucAmountVM;

        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                }
                return __ucAmountVM;
            }
        }

        private UcUserViewModel __ucUserVM;

        public UcUserViewModel UcUserVM {
            get {
                if (__ucUserVM == null) {
                    __ucUserVM = new UcUserViewModel();
                    __ucUserVM.PropertyChanged += __ucUserVM_PropertyChanged;
                }
                return __ucUserVM;
            }
        }

        void __ucUserVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

        }

        private string __Type;
        public string Type {
            get { return __Type; }
            set {
                Set(() => Type, ref __Type, value);
                RaisePropertyChanged("ChipEMITypeLst");
            }
        }

        private bool __IsInsertMode;
        public bool IsInsertMode {
            get { return __IsInsertMode; }
            set {
                Set(() => IsInsertMode, ref __IsInsertMode, value);
                //if (UcAgentVM != null) {
                //    UcAgentVM.wIsEnabled = value;
                //}
                //if (UcCustomerVM != null) {
                //    UcCustomerVM.wIsEnabled = value;
                //}
            }
        }

        private bool __wRateEnable;
        public bool wRateEnable {
            get { return __wRateEnable; }
            set { Set(() => wRateEnable, ref __wRateEnable, value); }
        }

        private string __txtCustCName;
        public string txtCustCName {
            get { return __txtCustCName; }
            set { Set(() => txtCustCName, ref __txtCustCName, value); }
        }

        private string __ChipEMIType = "EMI_C";
        public string ChipEMIType {
            get { return __ChipEMIType; }
            set {
                Set(() => ChipEMIType, ref __ChipEMIType, value);
            }
        }


        public bool IsEnableBtnWithdraw {
            get {
                return UsrChipTranResult != null && UsrChipTranResult.wStatus == 'O' ? true : false;
            }
        }

        public Visibility IsVisBtnWithdraw {
            get {
                return Type == "B" || (UsrChipTranResult != null && UsrChipTranResult.wTranType == "CR") ? Visibility.Collapsed : Visibility.Visible;
            }
        }

        private ICommand __withdrawCommand;
        public ICommand WithdrawCommand {
            get {
                if (__withdrawCommand == null) {
                    __withdrawCommand = new RelayCommand(OnWithdrawCommand);
                }
                return __withdrawCommand;
            }
        }

        public List<Option> ChipStoreTypeLst {
            get { return Type == "B" ? Share.Global.OptionLst.ChipStoreTypeLst.Options_B : Type == "I" ? Share.Global.OptionLst.ChipStoreTypeLst.Options_I : Share.Global.OptionLst.ChipStoreTypeLst.Options_REPAYMENT; }
        }

        private Visibility __VisIOURefNo = Visibility.Collapsed;
        public Visibility VisIOURefNo { get { return __VisIOURefNo; } set { Set(() => VisIOURefNo, ref __VisIOURefNo, value); } }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }
        public override void Run_AddCommand() {
            //CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", null, true);
            base.Run_AddCommand();
        }

        public override bool Before_SavePrintCommand() {
            if (!Validation()) return false;
            return base.Before_SavePrintCommand();
        }

        public override bool Before_SaveCommand() {
            if (!Validation()) return false;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save();
            base.Run_SaveCommand();
        }

        public override void Run_SavePrintCommand() {
            Save(true);
            base.Run_SavePrintCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "USRCAPITALDEPOWITH" && pRtnType == PopupResultType.Success) {
                base.Run_CloseCommand();
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCapitalTran_EMIResult>(pListView);
        //}

        //public override void Run_SMSCommand() {
        //    base.Run_SMSCommand();
        //    if (UsrChipTranResult.RowID > 0) {
        //        List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

        //        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
        //        _smsModel.wAgentCodeIn = UsrChipTranResult.wAgentCodeIn;
        //        if (UsrChipTranResult.wType == 'I')
        //            _smsModel.SMSType = SMSTemplateType.SMS_CHIPI;
        //        else
        //            _smsModel.SMSType = SMSTemplateType.SMS_STORE;
        //        _smsModel.wCurrCode = UsrChipTranResult.wCurrCode;
        //        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
        //        _smsModel.ActionType = 'I';
        //        _smsModel.RowID = UsrChipTranResult.RowID;
        //        _smsModel.pRowIDList = new List<long>();
        //        _smsModel.pRowIDList.Add(UsrChipTranResult.RowID);
        //        _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
        //        smsModelList.Add(_smsModel);
        //        BaseSetSMS(smsModelList);
        //    }
        //}

        private void Save(bool isPrint = false) {
            var _agentCodeIn = SysInfo.mSysTable.Where(m => m.wItemCode == "AGENTFORUSR").FirstOrDefault().wValue;

            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            //pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new List<TransferModelDtl>();
            pTM.wCustomerRid = 0; // UcCustomerVM.wCustomerRID;
            pTM.wDepositor = ""; // UcCustomerVM.wCustCName;

            int _tmpDtlCount = 1;
            #region Gen FROM Record
            switch (PageActionType) {
                case ActionType.EDIT:
                    //string l_wRefNo = wIOURefNo == null ? string.Empty : wIOURefNo.wRefNo;
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = 1,
                        RowID = UsrChipTranResult.RowID,
                        DtlID = _tmpDtlCount,
                        wAgentCodeIn = UsrChipTranResult.wAgentCodeIn,
                        wTransferType = TransferType.CHIP,
                        wRemark = UsrChipTranResult.wRemark,
                        wSysRemark = UsrChipTranResult.wSysRemark,
                        wTransferTranType = TransferTranType.UPDATE,
                        wCompNo = UsrChipTranResult.wCompNo,
                        wAmount = UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wCageCodeIn = UsrChipTranResult.wCageCodeIn,
                        wCounter = UsrChipTranResult.wCounter,

                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wIOURefNo = "", wStoreType = "WIN" },
                        wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                    });
                    _tmpDtlCount++;
                    break;
            }
            #endregion

            #region Gen To Record
            //switch (CapitalActionType) {
            //}
            #endregion
            pTCM.pTM = pTM;

            pTCM.pTM.wMainCompNo = LoginInfo.wCompMainNo;
            pTCM.pTM.wCompNo = pTCM.pTM.wCompNo == 0 ? LoginInfo.wCompNo : pTCM.pTM.wCompNo;
            pTCM.pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
            pTCM.pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
            pTCM.pTM.wMainCounter = LoginInfo.wCounterMain;
            pTCM.pTM.wCounter = LoginInfo.wCounter;
            pTCM.pTM.wUpdBy = UpdateUserRid;
            pTCM.pTM.wAuthBy = UpdateAuthRid;
            pTCM.pTM.wAgentCodeIn = _agentCodeIn;
            pTCM.pTM.wCheckGuid = 'Y';

            //SetTransferCentreRt _rt = new SetTransferCentreRt();
            //_rt.pTransferModel = pTCM.pTM;
            //_rt.pTryRun = TryRun ? 'Y' : 'N'; // Try Run Need to PopUp and Confirm Again
            //_rt.pGUID = pTCM.pGUID;

            SetUsrChipTranEditRt _rt = new SetUsrChipTranEditRt() {
                pTransferModel = pTCM.pTM,
                bMainCompNo = LoginInfo.wCompMainNo,
                pUpdBy = UpdateUserRid ?? 0,
                pAuthBy = UpdateAuthRid ?? 0,
                pUsrChipTranRid = UsrChipTranResult.RowID
            };

            CreatePopup(typeof(View.Popup.UsrPreviewDepositWithdrawView), ViewModelCode.USRCHIPTRANDTL,
                new ModelBase {
                    bData = _rt,
                    bActionType = ActionType.UPDATE,
                    bFunctionCd = ViewModelCode.USRCHIPTRANDTL
                }, false, ActionType.UPDATE, true, false);

            //#region send message

            //if (LoginInfo.wIsCounter) {
            //    Func.SendMoniterMessage(new DualMonDataModel() {
            //        wAgentCode = UcAgentVM.wAgentCode,
            //        wAgentCName = UcAgentVM.wAgentCName,
            //        wType = "CHIP_B",
            //        wTranType = UsrChipTranResult.wTranType,
            //        wAmount = (UsrChipTranResult.wCashChip),
            //        wTotalAmount = (UsrChipTranResult.wDepositor == UcAgentVM.wAgentCName || __AuthLst.Where(q => q.wCName == UsrChipTranResult.wDepositor).Any()) ? UsrChipTranResult.wTotalCashChip : null
            //    });
            //}

            //#endregion

            if (isPrint) {
                if (pTCM.TransferCentreResult != null && pTCM.TransferCentreResult.Count > 0) {
                    //方法裏有close
                    BasePrint(pTCM.TransferCentreResult);
                    //LoadPrintData(pTCM.TransferCentreResult.First().RowID ?? -1);
                }
            } else {
                //Run_CloseCommand(_RtnResult);
            }


        }

        private async void LoadAuth() {
            //GetAgentAuthByCodeInRt _rt = new GetAgentAuthByCodeInRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pType = "IOU" };
            //GetAgentAuthByCodeInRp _rp = await __repository.GetAgentAuthByCodeIn(_rt);
            //if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
            //    __AuthLst = new ObservableCollection<GetAgentAuthByCodeInResult>(_rp.wLst);
            //}
        }

        #region Function

        private void OnWithdrawCommand() {
            //CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
            //    pDisplayType = Type == "B" ? FinancialDisplayType.CHIP_B : FinancialDisplayType.CHIP_I_WITHDRAWAL,
            //    bRowID = UsrChipTranResult.RowID,
            //    bAgentCodeIn = UsrChipTranResult.wAgentCodeIn
            //}, true, ActionType.UPDATE, false);
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                //GetUsrChipTran_RowIDRp _u = await __repository.GetUsrChipTran_RowIDAsync(ParamIn.bRowID);
                GetUsrChipTran_RefNoRp _u = new GetUsrChipTran_RefNoRp();
                if (ParamIn.bRowID != 0)
                    _u = await __repository.GetUsrChipTran_RefNoAsync(new GetUsrChipTran_RefNoRt() { pRowID = ParamIn.bRowID, pRefNo = "", pTranType = "" });
                else if (!string.IsNullOrEmpty(ParamIn.bRefNo))
                    _u = await __repository.GetUsrChipTran_RefNoAsync(new GetUsrChipTran_RefNoRt() { pRefNo = ParamIn.bRefNo, pTranType = "CS" });
                _printObjData = _u; ;
                if (_u.msg == "OK" && _u.wLst != null) {
                    UsrChipTranResult = _u.wLst;
                    RaisePropertyChanged("IsVisBtnWithdraw");
                    RaisePropertyChanged("IsEnableBtnWithdraw");
                    //__ucAgentVM.wAgentCodeIn = _u.wLst.wAgentCodeIn;
                    //__ucCustomerVM.wCustomerRID = _u.wLst.wCustomerRid;
                    __ucAmountVM.wAmount = _u.wLst.wCashChip;
                    __ucAmountVM.wCurrCode = _u.wLst.wCurrCode;
                    __ucAmountVM.wFxRate = (decimal)_u.wLst.wFxRate;

                    UcUserVM.SetUsrDataAsync(_u.wLst.wUsrRid);
                    //__ucUserVM.wDisplayTitle = __ucUserVM.UsrData.wDisplayTitle;
                    //__ucUserVM.wDisplayName = _u.wLst.wDepositor;
                    //UcCustomerVM.wCustomerRID = _u.wLst.wCustomerRid;
                    //ChipEMIType = _u.wLst.wStoreType;
                    UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(e => e.wCompNo == UsrChipTranResult.wCompNo).FirstOrDefault();
                    //if (Type == 'M' || Type == 'H')
                    //    LoadCapitalTranLstData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_ChipIIOURefNo(string pAgentCodeIn, string pCurrCode) {
            //GetChipIIOURefNo_ByAgentAllRp _u = await __repository.GetChipIIOURefNo_ByAgentAllAsync(new GetChipIIOURefNo_ByAgentRt() { pAgentCodeIn = pAgentCodeIn, pCurrCode = pCurrCode });

            //if (_u.wRecordCount > 0) {
            //    ChipIIOU_Data = new ObservableCollection<GetChipIIOURefNo_ByAgentAllResult>(_u.wLst);
            //    if (ChipIIOU_Data != null)
            //        wIOURefNo = ChipIIOU_Data.Where(q => q.wRefNo == UsrChipTranResult.wIOURefNo).FirstOrDefault();
            //} else {
            //    ChipIIOU_Data = null;
            //}

        }

        private bool Validation() {

            return DoValidation(new Dictionary<string, bool>() {
                { Lang.global_msgInfoCannotEditOtherCompanyData, UcCompanyVM.wCompNo != LoginInfo.wCompNo },
                { Lang.global_msgInfoAgentRequired, UcUserVM.UsrData == null },
                { Lang.global_msgErrCannotBeZero, UcAmountVM.wAmount == 0 },
                { Lang.global_msgErrAmountSmallerThanZero, UsrChipTranResult.wType == 'I' && UsrChipTranResult.wCashChip < 0 },
                //{ Lang.statusPlsSelect + Lang.wEMIType, LoginInfo.wCompLocationGrp != "mac01" && ChipEMIType == null }
            });
            //if (UsrChipTranResult.wCompNo != LoginInfo.wCompNo) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgInfoCannotEditOtherCompanyData);
            //    return false;
            //}
            //if (UcAmountVM.wAmount == 0) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
            //    return false;
            //}

            //return true;
        }

        #endregion


        private async void LoadPrintData(long lRowID) {
            IsBusy = true;
            //GetUsrChipTran_RefNoRp _u = await __repository.GetUsrChipTran_RefNoAsync(new GetUsrChipTran_RefNoRt() { pRowID = lRowID, pRefNo = "", pTranType = "" });
            //_printObjData = _u; ;
            //if (_u.msg == "OK" && _u.wLst != null) {
            //    UsrChipTranResult = _u.wLst;
            //    __ucAgentVM.wAgentCodeIn = _u.wLst.wAgentCodeIn;
            //    __ucCustomerVM.wCustomerRID = (long)_u.wLst.wCustomerRid;
            //    __ucAmountVM.wAmount = _u.wLst.wCashChip;
            //    __ucAmountVM.wCurrCode = _u.wLst.wCurrCode;
            //    __ucAmountVM.wFxRate = (decimal)_u.wLst.wFxRate;
            //    UcCustomerVM.wCustomerRID = _u.wLst.wCustomerRid;
            //    ChipEMIType = _u.wLst.wEMIType;
            //    //if (Type == 'M' || Type == 'H')
            //    //    LoadCapitalTranLstData();
            //}
            IsBusy = false;
            Run_PrintCommand();
        }

        public override void Run_PrintCommand() {
            if (UsrChipTranResult == null) {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                return;
            }
            BaseSinglePrint(UsrChipTranResult.RowID, TransferType.CHIP.ToString());
            //base.Run_PrintCommand();
            ////if (LoginInfo.wCompGroupID != "SUNCITY" ) {
            ////    return;
            ////}
            //if (_printObjData.wLst.wType == (char?)'I') {//存單
            //    if (_printObjData.wLst.wRefNo.Contains("D") && _printObjData.wLst.wRefNo.Contains("DA") != true) {
            //        //_printObjData.wLst.wRefNo
            //    }
            //    else {
            //        _printObjData.wLst.wRefNo = "";
            //    }

            //    var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //        RowID = -1,
            //        wCompGroupID = LoginInfo.wCompGroupID,
            //        wCompNo = LoginInfo.wCompNo,
            //        wLineGrp = LoginInfo.wLineGrp,
            //        wTableName = "UsrChipTran",
            //        wSource = _printObjData.wLst,
            //        wPrinterName = LoginInfo.wPrinterIOU
            //    };
            //    CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //                new ModelBase() { bData = printObj });
            //}
            //else {//存卡
            //    var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //        RowID = -1,
            //        wCompGroupID = LoginInfo.wCompGroupID,
            //        wCompNo = LoginInfo.wCompNo,
            //        wLineGrp = LoginInfo.wLineGrp,
            //        wTableName = "UsrChipTranReceipt",
            //        wSource = _printObjData.wLst,
            //        wPrinterName = LoginInfo.wPrinterIOU
            //    };
            //    CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //                new ModelBase() { bData = printObj });
            //}
        }
    }
}