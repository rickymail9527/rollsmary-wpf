using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using RollsMary.Store.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Store.ViewModel {
    public class ChipTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucAgentVM != null) {
                __ucAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                __ucAgentVM.Cleanup();
            }

            //if (__SelectedIOULst != null) {
            //    __SelectedIOULst.CollectionChanged -= __ChipIIOU_Data_CollectionChanged;
            //}
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChipTranDtlViewModel>(TypeKey);
        }

        private StoreRepository __repository = new StoreRepository();
        private ObservableCollection<GetCapitalTran_StoreResult> __CapitalTranLstResult = new ObservableCollection<GetCapitalTran_StoreResult>();
        private ObservableCollection<GetAgentAuthByCodeInResult> __AuthLst = new ObservableCollection<GetAgentAuthByCodeInResult>();
        private GetChipTran_RefNoRp _printObjData;
        public ObservableCollection<GetCapitalTran_StoreResult> CapitalTranLstResult {
            get { return __CapitalTranLstResult; }
            set { Set(() => CapitalTranLstResult, ref __CapitalTranLstResult, value); }
        }
        private struct ChipAction {
            public const string WITHDRAWAL = "WITHDRAWAL";
            public const string DEPOSIT = "DEPOSIT";
            public const string EDIT = "EDIT";
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CHIPTRAN_B_DTL;
            ModuleTitle = ViewModelCode.CHIPTRAN_B_LST;

            base.Set_ViewModel();
        }
        public override void Preload() {
            GenTransferGuid();

            if (ParamIn != null) {
                ChipTranResult = new GetChipTran_RefNoResult();

                IsInsertMode = false;

                if (ParamIn is FinancialCentreModel) {
                    if (((FinancialCentreModel)ParamIn).pDisplayType == FinancialDisplayType.CHIP_B) {
                        TitleName = Lang.eChipTranBDtl;
                        base.FunctionCd = ViewModelCode.CHIPTRAN_B_DTL;
                        ModuleTitle = Lang.eChipTranBDtl;
                        this.Type = "B";
                        VisIOURefNo = Visibility.Collapsed;
                    } else if (((FinancialCentreModel)ParamIn).pDisplayType == FinancialDisplayType.CHIP_I_DEPOSIT) {
                        TitleName = Lang.wChipTranDtl;
                        base.FunctionCd = ViewModelCode.CHIPTRAN_I_DTL;
                        ModuleTitle = Lang.wChipTranDtl;
                        this.Type = "I";
                        VisIOURefNo = Visibility.Visible;
                    }
                }

                if (ParamIn.bFunctionCd == ViewModelCode.FINANCIAL_CENTRE) {
                    TitleName = Lang.wChipTranDtl;
                    base.FunctionCd = ViewModelCode.FINANCIAL_CENTRE;
                    ModuleTitle = Lang.wChipTranDtl;
                    this.Type = "I";
                    VisIOURefNo = Visibility.Visible;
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

        private GetChipTran_RefNoResult __ChipTranResult;
        public GetChipTran_RefNoResult ChipTranResult { get { return __ChipTranResult; } set { Set(() => ChipTranResult, ref __ChipTranResult, value); } }

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = false;
                    __UcCompanyVM.VisCompText = Visibility.Collapsed;
                    //_UcCompanyVM.IsShowAllCompany = true;
                    __UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                }
                return __UcCompanyVM;
            }
        }

        private UcAgentViewModel __ucAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.VisAgentCodeText = Visibility.Collapsed;
                    __ucAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return __ucAgentVM;
            }
        }

        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                UcCustomerVM.wAgentCodeIn = __ucAgentVM.wAgentCodeIn;
                Load_ChipIIOURefNo(__ucAgentVM.wAgentCodeIn, __ucAmountVM.wCurrCode, LoginInfo.wCompLocationGrp);

                LoadAuth();

                //send message to Monitor
                if (LoginInfo.wIsCounter) {
                    if (ChipTranResult.wType == 'B' && PageActionType == ActionType.INSERT) {
                        Func.SendMoniterMessage(new DualMonDataModel() {
                            wAgentCode = UcAgentVM.wAgentCode,
                            wAgentCName = UcAgentVM.wAgentCName,
                            wType = "CHIP_B",
                            wTranType = ChipTranResult.wTranType
                        });
                    }
                }
            }
        }

        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel();
                }
                return __ucCustomerVM;
            }
        }

        private UcAmountViewModel __ucAmountVM;

        public UcAmountViewModel UcAmountVM {
            get {
                if (__ucAmountVM == null) {
                    __ucAmountVM = new UcAmountViewModel();
                }
                return __ucAmountVM;
            }
        }

        private string __Type;
        public string Type {
            get { return __Type; }
            set {
                Set(() => Type, ref __Type, value);
                RaisePropertyChanged("ChipStoreTypeLst");
            }
        }

        private bool __IsInsertMode;
        public bool IsInsertMode {
            get { return __IsInsertMode; }
            set {
                Set(() => IsInsertMode, ref __IsInsertMode, value);
                if (UcAgentVM != null) {
                    UcAgentVM.wIsEnabled = value;
                }
                if (UcCustomerVM != null) {
                    UcCustomerVM.wIsEnabled = value;
                }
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

        private string __ChipStoreType = "STORE_C";
        public string ChipStoreType {
            get { return __ChipStoreType; }
            set {
                Set(() => ChipStoreType, ref __ChipStoreType, value);
            }
        }


        public bool IsEnableBtnWithdraw {
            get {
                return ChipTranResult != null && ChipTranResult.wStatus == 'O' ? true : false;
            }
        }

        private string __wChipIIOURefNo = "";
        public string wChipIIOURefNo { get { return __wChipIIOURefNo; } set { Set(() => wChipIIOURefNo, ref __wChipIIOURefNo, value); } }

        public Visibility IsVisBtnWithdraw {
            get {

                //存卡 / 提單 / 一條龍 / B數存單 不能直接提取
                return Type == "B" || (ChipTranResult != null && (ChipTranResult.wTranType == "CR" || ChipTranResult.wCanWithdraw == "N")) ? Visibility.Collapsed : Visibility.Visible;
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

        private ICommand __OnChipIIOUSelectedCommand;
        public ICommand OnChipIIOUSelectedCommand {
            get {
                if (__OnChipIIOUSelectedCommand == null) {
                    __OnChipIIOUSelectedCommand = new RelayCommand<object>((param) => OnChipIIOUSelected(param));
                }
                return __OnChipIIOUSelectedCommand;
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

        public List<Option> ChipStoreTypeLst {
            get { return Type == "B" ? Share.Global.OptionLst.ChipStoreTypeLst.Options_B : Type == "I" ? Share.Global.OptionLst.ChipStoreTypeLst.Options_I : Share.Global.OptionLst.ChipStoreTypeLst.Options_REPAYMENT; }
        }

        private List<ChipTranMappingDtl> __ChipTranMappingDtlLst = new List<ChipTranMappingDtl>();

        private ObservableCollection<GetChipTranMapping_ByChipTranRIDResult> __ChipTranMapping = new ObservableCollection<GetChipTranMapping_ByChipTranRIDResult>();

        private ObservableCollection<GetChipIIOURefNo_ByAgentAllResult> __ChipIIOU_Data;
        public ObservableCollection<GetChipIIOURefNo_ByAgentAllResult> ChipIIOU_Data {
            get {
                //if (__ChipIIOU_Data == null) {
                //    __ChipIIOU_Data = new ObservableCollection<GetChipIIOURefNo_ByAgentAllResult>();
                //    __ChipIIOU_Data.CollectionChanged += __ChipIIOU_Data_CollectionChanged;
                //}
                return __ChipIIOU_Data;
            }
            set { Set(() => ChipIIOU_Data, ref __ChipIIOU_Data, value); }
        }

        private GetChipIIOURefNo_ByAgentAllResult _wIOURefNo;
        public GetChipIIOURefNo_ByAgentAllResult wIOURefNo {
            get { return _wIOURefNo; }
            set {
                Set(() => wIOURefNo, ref _wIOURefNo, value);
                //if (_wIOURefNo != null) {
                //    string _iouTypeRemark = string.Empty;
                //    if (_wIOURefNo.wTranType == "SO")
                //        _iouTypeRemark = "M";
                //    else if (_wIOURefNo.wTranType == "IO")
                //        _iouTypeRemark = "U";
                //    else if (_wIOURefNo.wTranType == "CIO")
                //        _iouTypeRemark = Lang.txtRollTypeCodeCIOU;
                //    _iouTypeRemark = _iouTypeRemark + "#" + _wIOURefNo.wRefNo;

                //    ChipTranResult.wRemark = _iouTypeRemark;
                //}
            }
        }

        private Visibility __VisIOURefNo = Visibility.Collapsed;
        public Visibility VisIOURefNo { get { return __VisIOURefNo; } set { Set(() => VisIOURefNo, ref __VisIOURefNo, value); } }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }
        public override void Run_AddCommand() {
            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", null, true);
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

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCapitalTran_StoreResult>(pListView);
        //}

        public override void Run_SMSCommand() {
            base.Run_SMSCommand();
            if (ChipTranResult.RowID > 0) {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = ChipTranResult.wAgentCodeIn;
                if (ChipTranResult.wType == 'I')
                    _smsModel.SMSType = SMSTemplateType.SMS_CHIPI;
                else
                    _smsModel.SMSType = SMSTemplateType.SMS_STORE;
                _smsModel.wCurrCode = ChipTranResult.wCurrCode;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.RowID = ChipTranResult.RowID;
                _smsModel.pRowIDList = new List<long>();
                _smsModel.pRowIDList.Add(ChipTranResult.RowID);
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }
        }

        private void Save(bool isPrint = false) {
            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            //pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new List<TransferModelDtl>();
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wMainCageCodeIn = LoginInfo.wCageMainCodeIn;
            pTM.wMainCounter = LoginInfo.wCounterMain;
            pTM.wCageCodeIn = LoginInfo.wCageCodeIn;
            pTM.wCounter = LoginInfo.wCounter;

            int _tmpDtlCount = 1;
            #region Gen FROM Record
            switch (PageActionType) {
                case ActionType.EDIT:
                    string l_wRefNo = "";
                    if (IsEnableBtnWithdraw) {
                        l_wRefNo = (__ChipTranMappingDtlLst.Where(m => m.RecordState != "D").Select(s => s.wRefNo).FirstOrDefault()) ?? "";
                    } else {
                        l_wRefNo = ChipTranResult.wIOURefNo ?? "";
                    }

                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        RowID = ChipTranResult.RowID,
                        DtlID = _tmpDtlCount,
                        wAgentCodeIn = ChipTranResult.wAgentCodeIn,
                        wTransferType = TransferType.CHIP,
                        wRemark = ChipTranResult.wRemark,
                        wTransferTranType = TransferTranType.UPDATE,
                        wCompNo = ChipTranResult.wCompNo,
                        wCageCodeIn = ChipTranResult.wCageCodeIn,
                        wCounter = ChipTranResult.wCounter,
                        wAmount = UcAmountVM.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wIOURefNo = Type == "I" ? l_wRefNo : "" },

                        ChipMapping = __ChipTranMappingDtlLst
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
            bool _RtnResult = Set_Transfer(ref pTCM, true);
            if (_RtnResult) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                #region send message

                if (LoginInfo.wIsCounter) {
                    Func.SendMoniterMessage(new DualMonDataModel() {
                        wAgentCode = UcAgentVM.wAgentCode,
                        wAgentCName = UcAgentVM.wAgentCName,
                        wType = "CHIP_B",
                        wTranType = ChipTranResult.wTranType,
                        wAmount = (ChipTranResult.wCashChip),
                        wTotalAmount = (ChipTranResult.wDepositor == UcAgentVM.wAgentCName || __AuthLst.Where(q => q.wCName == ChipTranResult.wDepositor).Any()) ? ChipTranResult.wTotalCashChip : null
                    });
                }

                #endregion

                if (isPrint) {
                    if (pTCM.TransferCentreResult != null && pTCM.TransferCentreResult.Count > 0) {
                        //方法裏有close
                        BasePrint(pTCM.TransferCentreResult);
                        //LoadPrintData(pTCM.TransferCentreResult.First().RowID ?? -1);
                    }
                } else {
                    Run_CloseCommand(_RtnResult);
                }
            }

        }

        private async void LoadAuth() {
            GetAgentAuthByCodeInRt _rt = new GetAgentAuthByCodeInRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pType = "IOU" };
            GetAgentAuthByCodeInRp _rp = await __repository.GetAgentAuthByCodeIn(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                __AuthLst = new ObservableCollection<GetAgentAuthByCodeInResult>(_rp.wLst);
            }
        }

        #region Function

        private void OnWithdrawCommand() {
            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                pDisplayType = Type == "B" ? FinancialDisplayType.CHIP_B : FinancialDisplayType.CHIP_I_WITHDRAWAL,
                bRowID = ChipTranResult.RowID,
                bAgentCodeIn = ChipTranResult.wAgentCodeIn,
                wCurrCode = UcAmountVM.wCurrCode
            }, true, ActionType.UPDATE, false);
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                //GetChipTran_RowIDRp _u = await __repository.GetChipTran_RowIDAsync(ParamIn.bRowID);
                GetChipTran_RefNoRp _u = new GetChipTran_RefNoRp();
                if (ParamIn.bRowID != null && ParamIn.bRowID != 0)
                    _u = await __repository.GetChipTran_RefNoAsync(new GetChipTran_RefNoRt() { pRowID = ParamIn.bRowID, pRefNo = "", pTranType = "" });
                else if (!string.IsNullOrEmpty(ParamIn.bRefNo))
                    _u = await __repository.GetChipTran_RefNoAsync(new GetChipTran_RefNoRt() { pRefNo = ParamIn.bRefNo, pTranType = "CS" });
                _printObjData = _u; ;
                if (_u.msg == "OK" && _u.wLst != null) {
                    ChipTranResult = _u.wLst;
                    RaisePropertyChanged("IsVisBtnWithdraw");
                    RaisePropertyChanged("IsEnableBtnWithdraw");

                    __ucAmountVM.wAmount = _u.wLst.wCashChip;
                    __ucAmountVM.wCurrCode = _u.wLst.wCurrCode;
                    __ucAmountVM.wFxRate = (decimal)_u.wLst.wFxRate;

                    __ucAgentVM.wAgentCodeIn = _u.wLst.wAgentCodeIn;
                    __ucCustomerVM.wCustomerRID = _u.wLst.wCustomerRid;

                    UcCustomerVM.wCustomerRID = _u.wLst.wCustomerRid;
                    ChipStoreType = _u.wLst.wStoreType;
                    UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(e => e.wCompNo == ChipTranResult.wCompNo).FirstOrDefault();
                    UcCompanyVM.wCageCodeIn = ChipTranResult.wCageCodeIn;

                    //if (Type == 'M' || Type == 'H')
                    //    LoadCapitalTranLstData();

                    //2020-04-15，OP#37040,查看紀錄時HIT中黑名單時需要彈出提示 
                    if (this.Type == "B") {
                        var checklist = new List<BlackListCheckModel> { new BlackListCheckModel { LogType = "AGENT", AgentCodeIn = ChipTranResult.wAgentCodeIn } };
                        if (ChipTranResult.wCustomerRid != null && ChipTranResult.wCustomerRid > 0) {
                            checklist.Add(new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = ChipTranResult.wCustomerRid });
                        }
                        LoadBlackListInfoByMatchKey(ChipTranResult.wCompNo, checklist.ToArray());
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist) {
            var _rp = await __repository.GetBlackListInfoByMatchKeyV2(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });
            if (_rp.msg == "OK") {
                List<BlackListItem> _BlackListItem = new List<BlackListItem>();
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


        private async void Load_ChipIIOURefNo(string pAgentCodeIn, string pCurrCode, string pLocationGrp) {
            GetChipIIOURefNo_ByAgentAllRp _u = await __repository.GetChipIIOURefNo_ByAgentAllAsync(new GetChipIIOURefNo_ByAgentRt() { pAgentCodeIn = pAgentCodeIn, pCurrCode = pCurrCode, pLocationGrp = pLocationGrp });

            if (_u.wRecordCount > 0) {
                ChipIIOU_Data = new ObservableCollection<GetChipIIOURefNo_ByAgentAllResult>(_u.wLst);
                if (ChipIIOU_Data != null)
                    //wIOURefNo = ChipIIOU_Data.Where(q => q.wRefNo == ChipTranResult.wIOURefNo).FirstOrDefault();
                    Load_ChipMapping(ParamIn.bRowID, pCurrCode);
            } else {
                ChipIIOU_Data = null;
            }

        }

        private async void Load_ChipMapping(long pChipTranRID, string pCurrCode) {
            IsBusy = true;
            try {
                GetChipTranMapping_ByChipTranRIDRp _u = await __repository.GetChipTranMapping_ByChipTranRIDAsync(new GetChipTranMapping_ByChipTranRIDRt() { pChipTranRID = pChipTranRID, pType = "IOU" });

                if (_u.wRecordCount > 0) {
                    __ChipTranMapping = new ObservableCollection<GetChipTranMapping_ByChipTranRIDResult>(_u.wLst);

                    var _chipIOULst = __ChipTranMapping.ToList();

                    ChipIIOU_Data.Where(m => _chipIOULst
                    .Select(s => s.wRefRid).Contains(m.RowID)).ToList()
                    .ForEach(f => {
                        f.wSelected = true;
                        f.wChipTranMappingRID = _chipIOULst.Where(k => k.wRefRid == f.RowID).Select(i => i.RowID).Single();
                    });

                    wChipIIOURefNo = string.Join(",", ChipIIOU_Data.Where(m => m.wSelected == true).Select(s => Get_IOURemark(s.wRefNo, s.wTranType)));

                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnChipIIOUSelected(object record) {
            GetChipIIOURefNo_ByAgentAllResult _r = record as GetChipIIOURefNo_ByAgentAllResult;

            if (_r.wSelected) {
                if (_r.wChipTranMappingRID != 0) {
                    __ChipTranMappingDtlLst.Remove(__ChipTranMappingDtlLst.Where(m => m.RowID == _r.wChipTranMappingRID && m.RecordState == "D").Single());
                } else {
                    __ChipTranMappingDtlLst.Add(new ChipTranMappingDtl() {
                        RowID = 0,
                        DtlID = 1,
                        wType = "IOU",
                        wRefNo = _r.wRefNo,
                        wRefRid = _r.RowID,
                        RecordState = "I"
                    });
                }
            } else {
                if (_r.wChipTranMappingRID != 0) {
                    __ChipTranMappingDtlLst.Add(new ChipTranMappingDtl() {
                        RowID = _r.wChipTranMappingRID,
                        DtlID = 1,
                        wType = "IOU",
                        wRefNo = _r.wRefNo,
                        wRefRid = _r.RowID,
                        RecordState = "D"
                    });
                } else {
                    __ChipTranMappingDtlLst.Remove(__ChipTranMappingDtlLst.Where(m => m.wRefRid == _r.RowID && m.RecordState == "I").Single());
                }
            }

            ChipTranResult.wRemark = string.Join(",", ChipIIOU_Data.Where(m => m.wSelected == true).Select(s => Get_IOURemark(s.wRefNo, s.wTranType)));
            wChipIIOURefNo = string.Join(",", ChipIIOU_Data.Where(m => m.wSelected == true).Select(s => Get_IOURemark(s.wRefNo, s.wTranType)));
        }

        private void Reset_ChipIIOU() {
            ChipIIOU_Data.Where(m => m.wSelected == true).ToList()
                .ForEach(f => {
                    f.wSelected = false;
                    OnChipIIOUSelected(f);
                });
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

        //private void __ChipIIOU_Data_CollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
        //    //Gen_Remark();
        //    //GenChipMapping();

        //    ChipTranResult.wRemark = string.Join(",", ChipIIOU_Data.Where(m => m.wSelected == true).Select(s => Get_IOURemark(s.wRefNo, s.wTranType)));
        //}

        private bool Validation() {

            return DoValidation(new Dictionary<string, bool>() {
                { Lang.global_msgInfoCannotEditOtherCompanyData, UcCompanyVM.wCompNo != LoginInfo.wCompNo },
                { Lang.global_msgInfoAgentRequired, UcAgentVM.AgentData == null },
                { Lang.global_msgErrCannotBeZero, UcAmountVM.wAmount == 0 },
                { Lang.global_msgErrAmountSmallerThanZero, ChipTranResult.wType == 'I' && ChipTranResult.wCashChip < 0 },
                { Lang.statusPlsSelect + Lang.wStoreType, LoginInfo.wCompLocationGrp != "mac01" && ChipStoreType == null }
            });
            //if (ChipTranResult.wCompNo != LoginInfo.wCompNo) {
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
            GetChipTran_RefNoRp _u = await __repository.GetChipTran_RefNoAsync(new GetChipTran_RefNoRt() { pRowID = lRowID, pRefNo = "", pTranType = "" });
            _printObjData = _u; ;
            if (_u.msg == "OK" && _u.wLst != null) {
                ChipTranResult = _u.wLst;
                __ucAgentVM.wAgentCodeIn = _u.wLst.wAgentCodeIn;
                __ucCustomerVM.wCustomerRID = (long)_u.wLst.wCustomerRid;
                __ucAmountVM.wAmount = _u.wLst.wCashChip;
                __ucAmountVM.wCurrCode = _u.wLst.wCurrCode;
                __ucAmountVM.wFxRate = (decimal)_u.wLst.wFxRate;
                UcCustomerVM.wCustomerRID = _u.wLst.wCustomerRid;
                ChipStoreType = _u.wLst.wStoreType;
                //if (Type == 'M' || Type == 'H')
                //    LoadCapitalTranLstData();
            }
            IsBusy = false;
            Run_PrintCommand();
        }

        public override void Run_PrintCommand() {
            if (ChipTranResult == null) {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                return;
            }
            BaseSinglePrint(ChipTranResult.RowID, TransferType.CHIP.ToString());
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
            //        wTableName = "ChipTran",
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
            //        wTableName = "ChipTranReceipt",
            //        wSource = _printObjData.wLst,
            //        wPrinterName = LoginInfo.wPrinterIOU
            //    };
            //    CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //                new ModelBase() { bData = printObj });
            //}
        }

    }
}