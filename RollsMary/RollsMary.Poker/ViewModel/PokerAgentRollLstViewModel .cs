using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View.Popup;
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

namespace RollsMary.Poker.ViewModel {
    public class PokerAgentRollLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerAgentRollLstViewModel>(TypeKey);
            //GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerCentreDtlViewModel>(TypeKey);
        }

        #region private properties
        private IPokerRepository _repository;
        #endregion private properties

        #region Constructor
        public PokerAgentRollLstViewModel(IPokerRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private decimal _ChipAmt = 0;
        public decimal ChipAmt {
            get { return __ExcludePokerComm ? FundAmt : _ChipAmt; }
            set {
                Set(() => ChipAmt, ref _ChipAmt, value);
            }
        }

        private decimal _ChipOutAmt = 0;
        public decimal ChipOutAmt {
            get { return _ChipOutAmt; }
            set {
                Set(() => ChipOutAmt, ref _ChipOutAmt, value);
            }
        }

        private decimal _FundOutAmt = 0;
        public decimal FundOutAmt {
            get { return _FundOutAmt; }
            set {
                Set(() => FundOutAmt, ref _FundOutAmt, value);
            }
        }

        private decimal _CommAmt = 0; //佣金
        public decimal CommAmt {
            get { return __ExcludePokerComm ? 0 : _CommAmt; }
            set {
                Set(() => CommAmt, ref _CommAmt, value);
            }
        }

        private decimal _FundAmt = 0; //已出本金
        public decimal FundAmt {
            get { return _FundAmt; }
            set {
                Set(() => FundAmt, ref _FundAmt, value);
            }
        }

        private decimal _StorageAmt = 0;
        public decimal StorageAmt {
            get { return _StorageAmt; }
            set {
                Set(() => StorageAmt, ref _StorageAmt, value);
            }
        }

        //true  買碼 ，false 退碼
        private bool _IsFoundIn = true;
        public bool IsFoundIn {
            get { return _IsFoundIn; }
            set {
                Set(() => IsFoundIn, ref _IsFoundIn, value);
            }
        }

        private bool _IsShowReturnBtn = true;
        public bool IsShowReturnBtn {
            get { return _IsShowReturnBtn; }
            set {
                Set(() => IsShowReturnBtn, ref _IsShowReturnBtn, value);
            }
        }

        private string _AmountTitle = Lang.txtRequestPokerAmt;
        public string AmountTitle {
            get { return _AmountTitle; }
            set {
                Set(() => AmountTitle, ref _AmountTitle, value);
            }
        }

        private decimal _FactChipAmt;
        public decimal FactChipAmt {
            get { return _FactChipAmt; }
            set {
                Set(() => FactChipAmt, ref _FactChipAmt, value);
                //if (!IsFoundIn) {
                //    PokerTranCentreRequestResult.ChipAmt = value;
                //    PokerTranCentreRequestResult.Amount = value;
                //}
            }
        }

        private decimal _FundOutAmtTal;
        public decimal FundOutAmtTal {
            get { return _FundOutAmtTal; }
            set {
                Set(() => FundOutAmtTal, ref _FundOutAmtTal, value);
            }
        }

        private string _PokerCommAmtType;
        public string PokerCommAmtType {
            get { return _PokerCommAmtType; }
            set {
                Set(() => PokerCommAmtType, ref _PokerCommAmtType, value);
                if (PokerCommAmtType == "PokerCommAmt") {
                    VisWithdrawChipBookCHIPB = true;
                    TextBox_TextChanged();
                } else {
                    VisWithdrawChipBookCHIPB = false;
                    TextBox_TextChanged();
                }
            }
        }

        private bool _VisWithdrawChipBookCHIPB;
        public bool VisWithdrawChipBookCHIPB {
            get { return _VisWithdrawChipBookCHIPB; }
            set {
                Set(() => VisWithdrawChipBookCHIPB, ref _VisWithdrawChipBookCHIPB, value);
            }
        }


        private string _FactChipAmtTitle = Lang.txtTotalPokerFundInAmt10k;
        public string FactChipAmtTitle {
            get { return _FactChipAmtTitle; }
            set {
                Set(() => FactChipAmtTitle, ref _FactChipAmtTitle, value);
            }
        }

        private double _IOUReturnWidth = 50;
        public double IOUReturnWidth {
            get { return _IOUReturnWidth; }
            set {
                Set(() => IOUReturnWidth, ref _IOUReturnWidth, value);
            }
        }

        private decimal _CapitalCashAmt;
        public decimal CapitalCashAmt {
            get { return _CapitalCashAmt; }
            set {

                Set(() => CapitalCashAmt, ref _CapitalCashAmt, value);
                //GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, FundActionType);
                //ChipAmt += CapitalCashAmt;
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private string __PokerAgentRollLstHideColumns = "";
        public string PokerAgentRollLstHideColumns { get { return __PokerAgentRollLstHideColumns; } set { Set(() => PokerAgentRollLstHideColumns, ref __PokerAgentRollLstHideColumns, value); } }

        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseECHIPResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseECHIPResult {
            get { return _PokerTranCentreResponseECHIPResult; }
            set {
                Set(() => PokerTranCentreResponseECHIPResult, ref _PokerTranCentreResponseECHIPResult, value);
            }
        }


        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseEIOUResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseEIOUResult {
            get { return _PokerTranCentreResponseEIOUResult; }
            set {
                Set(() => PokerTranCentreResponseEIOUResult, ref _PokerTranCentreResponseEIOUResult, value);
            }
        }

        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseHOLDResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseHOLDResult {
            get { return _PokerTranCentreResponseHOLDResult; }
            set {
                Set(() => PokerTranCentreResponseHOLDResult, ref _PokerTranCentreResponseHOLDResult, value);
            }
        }

        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseAllResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseAllResult {
            get { return _PokerTranCentreResponseAllResult; }
            set {
                Set(() => PokerTranCentreResponseAllResult, ref _PokerTranCentreResponseAllResult, value);
            }
        }

        private GetPokerTranCentreRequestByRowIDResult _pokerTranCentreRequestResult;
        public GetPokerTranCentreRequestByRowIDResult PokerTranCentreRequestResult {
            get { return _pokerTranCentreRequestResult; }
            set {
                Set(() => PokerTranCentreRequestResult, ref _pokerTranCentreRequestResult, value);
            }
        }


        private ObservableCollection<GetPokerAgentRollLstResult> _PokerAgentRollLstPResult;
        public ObservableCollection<GetPokerAgentRollLstResult> PokerAgentRollLstPResult {
            get { return _PokerAgentRollLstPResult; }
            set { Set(() => PokerAgentRollLstPResult, ref _PokerAgentRollLstPResult, value); }
        }

        private ObservableCollection<GetPokerAgentRollDtl_ByRowIDResult> _PokerAgentRollDtlPResult;
        public ObservableCollection<GetPokerAgentRollDtl_ByRowIDResult> PokerAgentRollDtlPResult {
            get { return _PokerAgentRollDtlPResult; }
            set { Set(() => PokerAgentRollDtlPResult, ref _PokerAgentRollDtlPResult, value); }
        }

        private GetPokerAgentRollLstResult _selectedAgentRollTran;
        public GetPokerAgentRollLstResult selectedAgentRollTran {
            get { return _selectedAgentRollTran; }
            set {
                if (value != null && value != _selectedAgentRollTran) {
                    if (!__IsSelectFromUC) {
                        __IsSelectFromList = true;

                        UcAgentVM.wAgentCodeIn = value.AgentCodeIn;
                        wCardCode = value.CardCode;
                        FactChipAmt = 0;
                        FundOutAmtTal = 0;
                        wRollingCentreBatchGuid = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(value.AgentCodeIn) && w.CardCode == value.CardCode).Select(s => s.RollingCentreBatchGuid).FirstOrDefault();
                        wIsPokerPropsUnlimit = (PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(value.AgentCodeIn) && w.CardCode == value.CardCode).Select(s => s.PokerPropsUnlimit).FirstOrDefault()) == 'Y' ? true : false;
                        GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, FundActionType);

                        __IsSelectFromList = false;

                        var currCode = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(value.AgentCodeIn) && w.CardCode == value.CardCode).Select(s => s.CurrCode).FirstOrDefault();
                        if (currCode != null) {
                            wCurrCode = currCode;
                        } else {
                            wCurrCode = "HKD";
                        }


                        int recordCount = PokerAgentRollLstPResult.Where(w => w.PokerAgentRollRID == value.PokerAgentRollRID).Count();
                        CurrIsEnabled = recordCount > 0 ? false : true;
                    }
                }

                Set(() => selectedAgentRollTran, ref _selectedAgentRollTran, value);



                if (selectedAgentRollTran != null) {

                    int recordCount = PokerAgentRollLstPResult.Where(w => w.PokerAgentRollRID == value.PokerAgentRollRID).Count();
                    CurrIsEnabled = recordCount > 0 ? false : true;

                    GetPokerAgentRollDtlListData(value.PokerAgentRollRID);
                } else {
                    PokerAgentRollDtlPResult?.Clear();

                }


                if (selectedAgentRollTran != null && !string.IsNullOrEmpty(selectedAgentRollTran.RollingCentreBatchGuid)) {

                    __batchGuid = selectedAgentRollTran.RollingCentreBatchGuid;
                } else {
                    __batchGuid = GenGuid("PTA");
                }
            }
        }

        private bool _FundIsEnabled = true;
        public bool FundIsEnabled {
            get { return _FundIsEnabled; }
            set {
                Set(() => FundIsEnabled, ref _FundIsEnabled, value);
            }
        }

        private bool _CardCodeIsEnabled = true;
        public bool CardCodeIsEnabled {
            get { return _CardCodeIsEnabled; }
            set {
                Set(() => CardCodeIsEnabled, ref _CardCodeIsEnabled, value);
            }
        }


        private string __wCardCode;
        public string wCardCode {
            get { return __wCardCode; }
            set {
                Set(() => wCardCode, ref __wCardCode, value);
            }
        }




        private bool _CurrIsEnabled = true;
        public bool CurrIsEnabled {
            get { return _CurrIsEnabled; }
            set {
                Set(() => CurrIsEnabled, ref _CurrIsEnabled, value);
            }
        }



        private string __wCurrCode;
        public string wCurrCode {
            get { return __wCurrCode; }
            set {
                Set(() => wCurrCode, ref __wCurrCode, value);
            }
        }

        private string __wHasFundOut = "N";
        public string wHasFundOut {
            get { return __wHasFundOut; }
            set {
                Set(() => wHasFundOut, ref __wHasFundOut, value);
            }
        }

        private string __wAgentCodeIn;
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
            }
        }

        private string __wAgentCName;
        public string wAgentCName {
            get { return __wAgentCName; }
            set {
                Set(() => wAgentCName, ref __wAgentCName, value);
            }
        }

        private string __wAgentCodeIn_Display;
        public string wAgentCodeIn_Display {
            get { return __wAgentCodeIn_Display; }
            set {
                Set(() => wAgentCodeIn_Display, ref __wAgentCodeIn_Display, value);
            }
        }

        private long __wPokerAgentRollRID;
        public long wPokerAgentRollRID {
            get { return __wPokerAgentRollRID; }
            set {
                Set(() => wPokerAgentRollRID, ref __wPokerAgentRollRID, value);
            }
        }

        private string __wRollingCentreBatchGuid;
        public string wRollingCentreBatchGuid {
            get { return __wRollingCentreBatchGuid; }
            set {
                Set(() => wRollingCentreBatchGuid, ref __wRollingCentreBatchGuid, value);
            }
        }

        private bool __wIsPokerPropsUnlimit;
        public bool wIsPokerPropsUnlimit {
            get { return __wIsPokerPropsUnlimit; }
            set {
                Set(() => wIsPokerPropsUnlimit, ref __wIsPokerPropsUnlimit, value);
            }
        }

        private bool __wFundChange = false;
        public bool wFundChange {
            get { return __wFundChange; }
            set {
                Set(() => wFundChange, ref __wFundChange, value);
            }
        }

        private string __FundActionType = "FUND_IN";
        public string FundActionType {
            get { return __FundActionType; }
            set {
                Set(() => FundActionType, ref __FundActionType, value);
                IsFoundIn = (__FundActionType == "FUND_IN") ? true : false;
                IsShowReturnBtn = (__FundActionType == "FUND_IN") ? false : true;

                if (__FundActionType == "FUND_IN") {
                    HideColumns = "0,5";
                } else {
                    HideColumns = "";
                }

                foreach (Option o in FundActionTypeLst) {
                    if (o.Key == __FundActionType) {
                        FactChipAmtTitle = o.wDescr;
                    }
                }
                if (wAgentCodeIn != null) {
                    GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, __FundActionType);
                }
            }
        }

        private string __batchGuid = "";

        private decimal __IOUCommRate = 0;

        private decimal __CashCommRate = 0;

        private bool __ExcludePokerComm = false;

        public List<Option> FundActionTypeLst {
            get {

                List<Option> _Rtn = Share.Global.OptionLst.Poker.PokerAgentRollOptLst.Options;
                return _Rtn;
            }
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed };
                    __UcAgentVM.isUseCardCode = false;
                    //  __UcAgentVM.isUseCardCode = true;
                    //  __UcAgentVM.isVisCardCod=false;
                    __UcAgentVM.IsShowAgentRemark = false;
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }

                return __UcAgentVM;
            }
        }
        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                UcAgentViewModel avm = sender as UcAgentViewModel;
                wAgentCodeIn = avm.wAgentCodeIn;


                if (!__IsSelectFromList) {
                    GetPokerCardCodeRp _rp = _repository.GetPokerCardCode(
                new GetPokerCardCodeRt {
                    pCompNo = LoginInfo.wCompNo,
                    pAgentCodeIn = wAgentCodeIn
                });

                    wCardCode = _rp.Result.CardCode;
                    GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, FundActionType);

                    wPokerAgentRollRID = 0;

                    // UcAgentViewModel avm = sender as UcAgentViewModel;

                    //  wAgentCodeIn = avm.wAgentCodeIn;

                    if (!string.IsNullOrEmpty(wAgentCodeIn)) {
                        ShowPokerTranCentre = IsPokerComp();
                        if (!ShowPokerTranCentre) {
                            __UcAgentVM.OnGetAgentCommand("");
                            ShowMessage(DialogType.Warning, Lang.txtNoPokerTableExists);
                        }
                    }

                    //if (!string.IsNullOrEmpty(wAgentCodeIn) && ShowPokerTranCentre) {
                    //    LoadAllPokerAgentRollLst();
                    //    if (AllPokerAgentRollLstPResult != null) {
                    //        if (AllPokerAgentRollLstPResult.Count() > 0) {
                    //            if ((AllPokerAgentRollLstPResult.Where(q => q.AgentCodeIn == UcAgentVM.wAgentCodeIn && q.CageCodeIn != LoginInfo.wCageCodeIn).Any())) {
                    //                __UcAgentVM.OnGetAgentCommand("");
                    //                ShowMessage(DialogType.Warning, Lang.txtPokerPlayerExists);
                    //            }
                    //        }
                    //    }
                    //}
                    /*
                    if (!string.IsNullOrEmpty(wAgentCodeIn) && ShowPokerTranCentre) {
                        LoadAllPokerAgentRollLst();
                        if (AllPokerAgentRollLstPResult != null) {
                            if (AllPokerAgentRollLstPResult.Count() > 0) {
                                if ((AllPokerAgentRollLstPResult.Where(q => q.AgentCodeIn == UcAgentVM.wAgentCodeIn && q.CageCodeIn == LoginInfo.wCageCodeIn && q.RecStatus == 'T').Any())
                                    && !(AllPokerAgentRollLstPResult.Where(q => q.AgentCodeIn == UcAgentVM.wAgentCodeIn && q.CageCodeIn == LoginInfo.wCageCodeIn && q.RecStatus == 'A').Any())) {
                                    __UcAgentVM.OnGetAgentCommand("");
                                    ShowMessage(DialogType.Warning, Lang.txtPokerPlayEndGame);
                                }
                            }
                        }
                    }*/

                    var hasFundOut = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(avm.wAgentCodeIn) && w.CardCode == wCardCode).Select(s => s.HasFundOut).FirstOrDefault();
                    if (hasFundOut != null) {
                        if (hasFundOut == "N") {
                            wFundChange = true;
                            //wHasFundOut = "N";
                            FundActionType = "FUND_IN";
                        } else {
                            wFundChange = true;
                            FundActionType = "FUND_OUT";
                            //wHasFundOut = "Y";
                        }
                    }

                    int recordCount = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(avm.wAgentCodeIn) && avm.wCardCode == wCardCode).Count();
                    CurrIsEnabled = recordCount > 0 ? false : true;

                    FactChipAmt = 0;
                    FundOutAmtTal = 0;
                    CapitalCashAmt = 0;
                    ChipAmt = 0;

                    __IsSelectFromUC = true;
                    selectedAgentRollTran = PokerAgentRollLstPResult.Where(m => m.PokerAgentRollRID == wPokerAgentRollRID).FirstOrDefault();
                    //    selectedAgentRollTran = new GetPokerAgentRollLstResult();
                    __IsSelectFromUC = false;
                }


                /*
         if (!__IsSelectFromList) {
             __IsSelectFromUC = true;
             selectedAgentRollTran = PokerAgentRollLstPResult.Where(m => m.AgentCodeIn == avm.wAgentCodeIn).FirstOrDefault();
             __IsSelectFromUC = false;
         }
         */

            }

            if (e.PropertyName == "wAgentCName") {
                UcAgentViewModel avm = sender as UcAgentViewModel;
                wAgentCName = avm.wAgentCName;
                wAgentCodeIn_Display = avm.wAgentCode_DisPlay;
            }

            if (e.PropertyName == "AgentData" || e.PropertyName == "wCardCode") {
                if (UcAgentVM.IsLoadingAgentInfo && e.PropertyName == "wCardCode") {
                    return;
                } else {
                    UcAgentVM.IsLoadingAgentInfo = false;
                }
            }

            if (e.PropertyName == "AgentLabelList" && UcAgentVM.AgentLabelList != null) {
                __ExcludePokerComm = UcAgentVM.AgentLabelList.Any(m => m.wLabel == "EXCLUDEPOKERCOMM");
                RaisePropertyChanged("CommAmt");
                RaisePropertyChanged("ChipAmt");
            }
        }

        private bool __IsSelectFromList = false;

        private bool __IsSelectFromUC = false;

        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        private bool __showPokerTranCentre = false;
        public bool ShowPokerTranCentre {
            get {
                return __showPokerTranCentre;
            }
            set {
                Set(() => ShowPokerTranCentre, ref __showPokerTranCentre, value);
            }
        }

        private ObservableCollection<GetPokerAgentRollLstResult> _AllPokerAgentRollLstPResult;
        public ObservableCollection<GetPokerAgentRollLstResult> AllPokerAgentRollLstPResult {
            get { return _AllPokerAgentRollLstPResult; }
            set { Set(() => AllPokerAgentRollLstPResult, ref _AllPokerAgentRollLstPResult, value); }
        }

        #endregion

        #region Command
        private ICommand _CoreSaveCommand;
        public ICommand CoreSaveCommand {
            get {
                //if (CurrentView != null && CurrentView.DataContext != null && IsEnableSaveCommand) {
                //    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SaveCommand);
                //}
                //return null;
                //return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SaveCommand);
                if (_CoreSaveCommand == null) {
                    _CoreSaveCommand = new RelayCommand<object>((param) => SaveData());
                }
                return _CoreSaveCommand;
            }
        }

        private ICommand _addMarkerCommand;
        public ICommand AddMarkerCommand {
            get {
                if (_addMarkerCommand == null) {
                    _addMarkerCommand = new RelayCommand<object>((param) => OnAddMarker(param));
                }
                return _addMarkerCommand;
            }
        }

        private ICommand _ReturnGrid;
        public ICommand ReturnGrid {
            get {
                if (_ReturnGrid == null) {
                    _ReturnGrid = new RelayCommand<object>((param) => ReturnData(param));
                }
                return _ReturnGrid;
            }
        }

        private ICommand _addFinacialCentreCommand;
        public ICommand AddFinacialCentreCommand {
            get {
                if (_addFinacialCentreCommand == null) {
                    _addFinacialCentreCommand = new RelayCommand<object>((param) => OnAddFinacialCentre(param));
                }
                return _addFinacialCentreCommand;
            }
        }

        private ICommand _PopDetail;
        public ICommand PopDetail {
            get {
                if (_PopDetail == null) {
                    _PopDetail = new RelayCommand<object>((param) => OnPopDetail(param));
                }
                return _PopDetail;
            }
        }

        private ICommand lostFocusCommand;

        public ICommand LostFocusCommand {
            get {
                if (lostFocusCommand == null) {
                    lostFocusCommand = new RelayCommand<object>(param => OnLostTextBoxFocus(param));
                }
                return lostFocusCommand;
            }
        }

        private ICommand __EditRollingCentreCommand;
        public ICommand EditRollingCentreCommand {
            get {
                if (__EditRollingCentreCommand == null) {
                    __EditRollingCentreCommand = new RelayCommand<object>((param) => OnEditRollingCentre(param));
                }
                return __EditRollingCentreCommand;
            }
        }

        private ICommand __CheckOutPokerCommand;
        public ICommand CheckOutPokerCommand {
            get {
                if (__CheckOutPokerCommand == null) {
                    __CheckOutPokerCommand = new RelayCommand<object>((param) => OnCheckOut(param));
                }
                return __CheckOutPokerCommand;
            }
        }

        public override bool Before_SaveCommand() {

            if (FundActionType == "FUND_IN" && FactChipAmt < 1 && FundOutAmtTal == 0) {
                ShowMessage(DialogType.Error, Lang.msgFundInErrCannotBeNegativeOrZero);
                return false;
            } else if (FundActionType == "FUND_OUT" && FactChipAmt < 0) {
                ShowMessage(DialogType.Error, Lang.msgFundOutErrCannotBeNegative);
                return false;
            } else if (FactChipAmt > 1 && FundOutAmtTal > 0) {
                ShowMessage(DialogType.Error, Lang.msgPokerFoundInOutCannotProcessedTogether);
                return false;
            } else if (FundOutAmtTal < 0) {
                ShowMessage(DialogType.Warning, Lang.msgFundOutErrCannotBeNegativeOrZero);
                return false;
            }

            if (FundActionType == "FUND_IN" && FactChipAmt < 1 && FundOutAmtTal == 0) {
                ShowMessage(DialogType.Error, Lang.msgFundInErrCannotBeNegativeOrZero);
                return false;
            }

            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoAgentRequired);
                return false;
            }

            if (IsFoundIn) {
                if (FactChipAmt != FundAmt && FundOutAmtTal == 0 && FundOutAmtTal == 0) {
                    ShowMessage(DialogType.Warning, Lang.msgPokerFoundInAmtErr);
                    return false;
                } else if (FactChipAmt == 0 && FundOutAmtTal < 0) {
                    ShowMessage(DialogType.Warning, Lang.msgFundOutErrCannotBeNegativeOrZero);
                    return false;
                } else {

                }
            } else {
                if (FactChipAmt != ChipOutAmt + FundOutAmt) {
                    ShowMessage(DialogType.Warning, Lang.msgPokerFoundInAmtErr);
                    return false;
                }
            }


            //decimal? checkAmt = 0;
            //if (IsFoundIn) {
            //    //2019-05-16 Fix 現金買碼不能SAVE, PokerTranCentreResponseECHIPResult爲Null問題
            //    decimal _crAmount = (PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CR" && w.IsVoid != 'Y').Sum(s => s.Amount.Value)) ?? 0;
            //    decimal _csAmount = (PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CS" && w.IsVoid != 'Y').Sum(s => s.Amount.Value)) ?? 0;
            //    decimal _EIOUAmount = (PokerTranCentreResponseAllResult?.Where(w => w.RecType == "EIOU" && w.TranType.EndsWith("O") && w.IsVoid != 'Y').Sum(s => s.Amount.Value)) ?? 0;
            //    checkAmt = CapitalCashAmt + _crAmount - _csAmount + _EIOUAmount;
            //    //if (((PokerTranCentreRequestResult.ReqChipBAmt ?? 0) + (PokerTranCentreRequestResult.ReqIOUAmt ?? 0) + (PokerTranCentreRequestResult.ReqCashAmt ?? 0)) != (checkAmt ?? 0)) {
            //    if ((FactChipAmt + ChipAmt + CommAmt) != (checkAmt ?? 0)) {
            //        ShowMessage(DialogType.Warning, Lang.msgPokerFoundInAmtErr);
            //        return false;
            //    }
            //} else {
            //    checkAmt = PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CS" && w.IsVoid != 'Y').Sum(s => s.Amount.Value) - PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CR" && w.IsVoid != 'Y').Sum(s => s.Amount.Value) + PokerTranCentreResponseAllResult?.Where(w => w.RecType == "EIOU" && w.TranType.EndsWith("R") && w.IsVoid != 'Y').Sum(s => s.Amount.Value);
            //    //if ((PokerTranCentreRequestResult.Amount ?? 0) != (checkAmt ?? 0)) {
            //    if (FactChipAmt != ChipOutAmt) {
            //        ShowMessage(DialogType.Warning, Lang.msgPokerFoundOutAmtErr);
            //        return false;
            //    }
            //    //if (((GetPokerTranCentreRequestResult)ParamIn.bData).RecType == "FUND_OUT") {
            //    if (FundActionType == "FUND_OUT") {
            //        if ((PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CS" && w.IsVoid != 'Y').Sum(s => s.Amount.Value) - PokerTranCentreResponseECHIPResult?.Where(w => w.TranType == "CR" && w.IsVoid != 'Y').Sum(s => s.Amount.Value))
            //            != (PokerTranCentreResponseHOLDResult?.Where(w => w.TranType == "CS" && w.IsVoid != 'Y').Sum(s => s.Amount.Value) - PokerTranCentreResponseHOLDResult?.Where(w => w.TranType == "CR" && w.IsVoid != 'Y').Sum(s => s.Amount.Value))) {
            //            ShowMessage(DialogType.Warning, Lang.msgCHIPBDefHOLD);
            //            return false;
            //        }
            //    }
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_ResetCommand() {
            Reset();
            base.Run_ResetCommand();
        }
        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERAGENTROLLLST;
            ModuleTitle = Lang.typePOKERAGENTROLLLST_Core;
            TitleName = Lang.typePOKERAGENTROLLLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Reset();
            Run_SearchCommand();
            //2019-04-24 確認出碼頁不需要返回按鈕
            SetCloseCommandEnable(false);
            IsShowReturnBtn = false;
            HideColumns = "0,5";

            __IOUCommRate = decimal.Parse(SysInfo.mSysTable.Where(m => m.wItemCode == "POKER_IOU_COMMRATE").Select(s => s.wValue).FirstOrDefault()) / 100;
            __CashCommRate = decimal.Parse(SysInfo.mSysTable.Where(m => m.wItemCode == "POKER_CASH_COMMRATE").Select(s => s.wValue).FirstOrDefault()) / 100;

            //LoadData();
            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }
        #endregion

        #region private function

        private void OnLostTextBoxFocus(object tb) {
            if (FactChipAmt <= 0 && !__IsSelectFromList && !__IsSelectFromUC && CapitalCashAmt != 0) {
                CapitalCashAmt = 0;
                ShowMessage(DialogType.Error, Lang.msgFundInErrCannotBeNegativeOrZero);
                return;
            }

            GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, FundActionType);
        }

        private void TextBox_TextChanged() {
            GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, FundActionType);
            ChipAmt = ((decimal)FundAmt - CommAmt) + CapitalCashAmt;
        }
        private async void GetPokerTranCentreByAgentCodeIn(string pAgentCodeIn, string pCardCode, string pFundAction) {
            if (pAgentCodeIn == null) {
                PokerTranCentreResponseAllResult?.Clear();
                PokerTranCentreResponseECHIPResult?.Clear();
                PokerTranCentreResponseEIOUResult?.Clear();
                PokerTranCentreResponseHOLDResult?.Clear();
                wCurrCode = "";
                wCardCode = "";
                FactChipAmt = 0;
                FundOutAmtTal = 0;
                CommAmt = 0;
                ChipAmt = 0;
                FundAmt = 0;
                FundIsEnabled = true;
                CurrIsEnabled = true;
                FundActionType = "FUND_IN";

                return;
            }

            //FactChipAmt = 0;

            wPokerAgentRollRID = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(pAgentCodeIn) && w.CardCode.Equals(pCardCode)).Select(s => s.PokerAgentRollRID).FirstOrDefault();
            GetPokerAgentRollDtlListData(wPokerAgentRollRID);

            //var hasFundOut = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(pAgentCodeIn)).Select(s => s.HasFundOut).FirstOrDefault();
            //var exx = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(pAgentCodeIn)).ToList();
            //if (wFundChange == false) {
            //    if (hasFundOut != null) {
            //        if (hasFundOut == "N") {
            //            wFundChange = true;
            //            //wHasFundOut = "N";
            //            FundActionType = "FUND_IN";
            //        } else {
            //            wFundChange = true;
            //            FundActionType = "FUND_OUT";
            //            //wHasFundOut = "Y";
            //        }
            //    }
            //}
            //wFundChange = false;

            //if (wCurrCode == null) {
            //    wCurrCode = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(pAgentCodeIn)).Select(s => s.CurrCode).FirstOrDefault();
            //}

            //wCurrCode = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(pAgentCodeIn)).Select(s => s.CurrCode).FirstOrDefault();
            var currCode = PokerAgentRollLstPResult.Where(w => w.AgentCodeIn.Equals(pAgentCodeIn) && w.CardCode == pCardCode).Select(s => s.CurrCode).FirstOrDefault();
            if (currCode != null) {
                wCurrCode = currCode;
            } else {
                wCurrCode = "HKD";
            }

            decimal? ECHIPBAmount = 0;
            decimal? EIOUAmount = 0;
            decimal? ChipOutAmount = 0;
            decimal? FundOutAmount = 0;
            int ptcResponseCount = 0;

            GetPokerTranCentreResponse_ByRowIDRt _rt = new GetPokerTranCentreResponse_ByRowIDRt() {
                pPokerTranCentreRID = 0,
                pAgentCodeIn = pAgentCodeIn,
                pCardCode = pCardCode,
                pRecType = pFundAction,
                pCompNo = LoginInfo.wCompNo,
                pCageCodeIn = LoginInfo.wCageCodeIn
            };
            GetPokerTranCentreResponse_ByRowIDRp _rp = await _repository.GetPokerTranCentreResponse_ByRowIDAsync(_rt);
            if (PokerCommAmtType == "PokerCommAmt") {
                CommAmt = (decimal)(CapitalCashAmt * (__ExcludePokerComm ? 0 : __CashCommRate));
            } else {
                CommAmt = 0;
            }
            if (_rp.msg == "OK" || _rp.msg == null) {
                if (_rp.wRecordCount > 0) {
                    PokerTranCentreResponseAllResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst);
                    PokerTranCentreResponseECHIPResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst.Where(w => w.RecType == "ECHIP_B"));
                    PokerTranCentreResponseEIOUResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst.Where(w => w.RecType == "EIOU" && w.TranType.EndsWith("O")));
                    PokerTranCentreResponseHOLDResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst.Where(w => w.RecType == "HOLD_STORE"));

                    //if (PokerTranCentreResponseAllResult != null) {
                    //    wCurrCode = PokerTranCentreResponseAllResult[0].CurrCode;
                    //}

                    //if (PokerAgentRollLstPResult[0].HasFundOut == "N") {
                    //    wHasFundOut = "N";
                    //} else {
                    //    wHasFundOut = "Y";
                    //}

                    var notVoidPokerTranCentreResponseECHIPResult = PokerTranCentreResponseECHIPResult.Where(w => w.IsVoid.Equals('N')).ToList();
                    var notVoidPokerTranCentreResponseEIOUResult = PokerTranCentreResponseEIOUResult.Where(w => w.IsVoid.Equals('N')).ToList();



                    //foreach (GetPokerTranCentreResponse_ByRowIDResult ex in _PokerTranCentreResponseEIOUResult) {
                    foreach (GetPokerTranCentreResponse_ByRowIDResult ex in notVoidPokerTranCentreResponseEIOUResult) {
                        ptcResponseCount++;
                        EIOUAmount += ex.Amount;
                        ChipOutAmount += ex.TotSetAmt;
                    };
                    //foreach (GetPokerTranCentreResponse_ByRowIDResult ex in _PokerTranCentreResponseECHIPResult) {
                    foreach (GetPokerTranCentreResponse_ByRowIDResult ex in notVoidPokerTranCentreResponseECHIPResult) {
                        ptcResponseCount++;
                        ECHIPBAmount += ex.Amount - ex.TotSetAmt;
                        FundOutAmount += ex.Amount;
                    };

                    CommAmt += (FundActionType == "FUND_IN") ? (decimal)(EIOUAmount * (__ExcludePokerComm ? 0 : __IOUCommRate)) + (decimal)((ECHIPBAmount) * (__ExcludePokerComm ? 0 : __CashCommRate)) : 0;
                    FundAmt = (decimal)((double)ECHIPBAmount) + (decimal)((double)EIOUAmount);
                    //ChipAmt = (decimal)FundAmt - CommAmt;
                    ChipAmt = (FundActionType == "FUND_IN") ? ((decimal)FundAmt - (decimal)CommAmt + (decimal)CapitalCashAmt) : (decimal)ChipOutAmount + (decimal)FundOutAmount;
                    ChipOutAmt = (decimal)ChipOutAmount;
                    FundOutAmt = (decimal)FundOutAmount;
                    FundIsEnabled = (ptcResponseCount > 0) ? false : true;
                    //CurrIsEnabled = false;

                } else {
                    PokerTranCentreResponseAllResult?.Clear();
                    PokerTranCentreResponseECHIPResult?.Clear();
                    PokerTranCentreResponseEIOUResult?.Clear();
                    PokerTranCentreResponseHOLDResult?.Clear();
                    //wCurrCode = "";
                    //FundActionType = "FUND_IN";
                    FundIsEnabled = true;
                    //CurrIsEnabled = true;
                    ChipOutAmt = 0;
                    FundOutAmt = 0;
                    //CommAmt = 0;
                    //ChipAmt = 0;
                    //FundAmt = 0;

                }

                FundAmt = (decimal)((double)ECHIPBAmount) + (decimal)((double)EIOUAmount) + CapitalCashAmt;
                ChipAmt = ((decimal)FundAmt - CommAmt);
                RaisePropertyChanged("ChipAmt");

            } else {
                PokerTranCentreResponseAllResult?.Clear();
                PokerTranCentreResponseECHIPResult?.Clear();
                PokerTranCentreResponseEIOUResult?.Clear();
                PokerTranCentreResponseHOLDResult?.Clear();
                //wCurrCode = "";
                FundActionType = "FUND_IN";
                FundIsEnabled = true;
                CurrIsEnabled = true;
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }
        private async void LoadData() {
            IsBusy = true;
            try {
                GetPokerAgentRollLstRt _rt = new GetPokerAgentRollLstRt();
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.pCageCodeIn = LoginInfo.wCageCodeIn;
                GetPokerAgentRollLstRp _rp = await _repository.GetPokerAgentRollLstAsync(_rt);
                if (_rp.msg == "OK") {
                    PokerAgentRollLstPResult = new ObservableCollection<GetPokerAgentRollLstResult>(_rp.wResult);

                    if (!__IsSelectFromList) {
                        __IsSelectFromUC = true;
                        selectedAgentRollTran = PokerAgentRollLstPResult.Where(m => m.AgentCodeIn == wAgentCodeIn && m.CardCode == wCardCode).FirstOrDefault();
                        wPokerAgentRollRID = selectedAgentRollTran != null ? selectedAgentRollTran.PokerAgentRollRID : 0;
                        wRollingCentreBatchGuid = selectedAgentRollTran != null ? selectedAgentRollTran.RollingCentreBatchGuid : "";
                        wIsPokerPropsUnlimit = selectedAgentRollTran != null ? (selectedAgentRollTran.PokerPropsUnlimit == 'Y' ? true : false) : false;
                        __IsSelectFromUC = false;
                    }
                } else {
                    PokerAgentRollLstPResult?.Clear();
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                if (wAgentCodeIn == null) {
                    PokerTranCentreResponseAllResult?.Clear();
                    PokerTranCentreResponseECHIPResult?.Clear();
                    PokerTranCentreResponseEIOUResult?.Clear();
                    PokerTranCentreResponseHOLDResult?.Clear();
                    //wCurrCode = "";
                    FundIsEnabled = true;
                    CurrIsEnabled = true;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void OnRejectData(GetPokerTranCentreRequestResult _Result) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFunctionCd = "Reject" }, ViewModelCode.POKERAPPROVELST);
        }

        private void OnApproveData(GetPokerTranCentreRequestResult _Result) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFunctionCd = "Approve" }, ViewModelCode.POKERAPPROVELST);
        }

        private void OnEditData(GetPokerTranCentreRequestResult _Result) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFunctionCd = "Edit" }, ViewModelCode.POKERAPPROVELST);
        }

        public override async void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == ViewModelCode.POKERAGENTROLLLST && pActionType == "UPDATE") {
                GetPokerAgentRollLstResult _obj = (pParam.bData as GetPokerAgentRollLstResult);

                CheckOutWithNoFundIn(_obj);
            } else if (pParam.bFunctionCd == "Approve") {
                CreatePopup(typeof(PokerCentreDtlView), "", pParam, true, ActionType.EDIT);
            } else if (pParam.bFunctionCd == "Reject") {
                var rp = await _repository.SetPokerTranCentreApprovalAsync(new SetPokerTranCentreApprovalRt { pRowid = ((GetPokerTranCentreRequestResult)pParam.bData).RowID.Value, pStatus = "DENY" });
                if (rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                }
            } else if (pParam.bFunctionCd == "Edit") {
                CreatePopup(typeof(PokerCentreDtlView), "", pParam, true, ActionType.EDIT);
            }
            //LoadData();
        }

        private async void GetPokerAgentRollDtlListData(long pPokerAgentRollRID) {
            var _pPokerAgentRollRID = pPokerAgentRollRID;
            var IsDtlBusy = true;

            try {
                GetPokerAgentRollDtl_ByRowIDRt _rt = new GetPokerAgentRollDtl_ByRowIDRt();
                _rt.pPokerAgentRollRID = _pPokerAgentRollRID;
                GetPokerAgentRollDtl_ByRowIDRp _rp = await _repository.GetPokerAgentRollDtl_ByRowIDAsync(_rt);
                if (_rp.msg == "OK") {
                    PokerAgentRollDtlPResult = new ObservableCollection<GetPokerAgentRollDtl_ByRowIDResult>(_rp.wResult);
                } else {
                    PokerAgentRollDtlPResult?.Clear();
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
                /*
                GetPokerAgentRollLstRt _rt = new GetPokerAgentRollLstRt();
                _rt.pCompNo = LoginInfo.wCompNo;
                GetPokerAgentRollLstRp _rp = await _repository.GetGetPokerAgentRollLst(_rt);
                if (_rp.msg == "OK") {
                    PokerAgentRollLstPResult = new ObservableCollection<GetPokerAgentRollLstResult>(_rp.wResult);
                } else {
                    PokerAgentRollLstPResult?.Clear();
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
                */
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsDtlBusy = false;
            }
        }

        private void OnPopDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetPokerTranCentreResponse_ByRowIDResult)pRecord).UUID);
        }

        public override async void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success && pFunctionCd == ViewModelCode.POKERCENTRCONFIRM) {
                try {
                    IsBusy = true;
                    if (FundOutAmtTal == 0) {
                        SetProcessPokerAgentRollRp pokerAgentRollRp = new SetProcessPokerAgentRollRp();
                        SetProcessPokerAgentRollRt pRt = new SetProcessPokerAgentRollRt();

                        List<PokerAgentRollItem> item = new List<PokerAgentRollItem>();
                        item.Add(new PokerAgentRollItem {
                            //AgentCodeIn = selectedAgentRollTran.AgentCodeIn,
                            AgentCodeIn = wAgentCodeIn,
                            CardCode = wCardCode,
                            PokerAgentRollRID = wPokerAgentRollRID,
                            CompNo = LoginInfo.wCompNo,
                            CageCodeIn = LoginInfo.wCageCodeIn,
                            RecType = FundActionType,
                            CurrCode = wCurrCode,
                            CashAmt = CapitalCashAmt,
                            CapitalAmt = FundAmt,
                            ChipAmt = ChipAmt,
                            UpdBy = base.UpdateUserRid ?? 0
                        });

                        pRt.MainCompNo = LoginInfo.wCompMainNo;
                        pRt.PokerAgentRollList = item.ToArray();

                        pokerAgentRollRp = await _repository.SetProcessPokerAgentRollAsync(pRt);

                        if (pokerAgentRollRp.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            wAgentCodeIn = null;
                            wCurrCode = "";
                            CapitalCashAmt = 0;
                            UcAgentVM.wAgentCodeIn = null;
                            PokerAgentRollDtlPResult?.Clear();
                            LoadData();
                            GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, __FundActionType);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + pokerAgentRollRp.msg);
                        }
                    } else {
                        SetPokerRollingCentreResponseRp pokerRollingCentreResponseRp = new SetPokerRollingCentreResponseRp();
                        SetPokerRollingCentreResponseRt pRt = new SetPokerRollingCentreResponseRt();
                        pRt.BatchGuid = wRollingCentreBatchGuid;
                        pRt.UUID = "";
                        pRt.RecType = "FUND_OUT";
                        pRt.Amount = FundOutAmtTal;
                        pRt.IsCheckOut = "N";
                        pRt.UpdBy = base.UpdateUserRid ?? 0;
                        pRt.bMainCompNo = LoginInfo.wCompMainNo;

                        pokerRollingCentreResponseRp = await _repository.SetPokerRollingCentreResponseAsync(pRt);

                        if (pokerRollingCentreResponseRp.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            wAgentCodeIn = null;
                            wCurrCode = "";
                            CapitalCashAmt = 0;
                            UcAgentVM.wAgentCodeIn = null;
                            PokerAgentRollDtlPResult?.Clear();
                            LoadData();
                            GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, __FundActionType);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + pokerRollingCentreResponseRp.msg);
                        }
                    }

                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                } finally {
                    IsBusy = false;
                }
            }

            //if (pFunctionCd == ViewModelCode.TRANSFERALLTRAN || pFunctionCd == ViewModelCode.MARKERDTLV2 || pFunctionCd == ViewModelCode.POPUPREMARK) {
            if (pFunctionCd == ViewModelCode.TRANSFERALLTRAN || pFunctionCd == ViewModelCode.MARKERDTLV2) {
                LoadData();
                GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, __FundActionType);
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void OnAddMarker(object param) {
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoAgentRequired);
                return;
            }

            if (string.IsNullOrEmpty(wCurrCode)) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoCurrCodeRequired);
                return;
            }

            if (FactChipAmt <= 0) {
                ShowMessage(DialogType.Error, Lang.msgFundInErrCannotBeNegativeOrZero);
                return;
            }

            FinancialCentreModel _param = new FinancialCentreModel() {
                bFunctionCd = ViewModelCode.POKERAGENTROLLLST,
                bType = PokerCommAmtType == "PokerCommAmt" ? "POKER" : "POKERPROS",
                bActionType = ActionType.INSERT,
                //bAgentCodeIn = selectedAgentRollTran.AgentCodeIn,
                bAgentCodeIn = wAgentCodeIn,
                //bMsg = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode + ";" + ((GetPokerTranCentreRequestResult)ParamIn.bData).ReqIOUAmt.ToString() + ";" + ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCName,
                //bMsg = wCurrCode + ";" + 0 + ";" + selectedAgentRollTran.AgentCName,

                bMsg = wCurrCode + ";" + 0 + ";" + wAgentCName + ";" + wCardCode + ";",
                //bRefNo = ((GetPokerTranCentreRequestResult)ParamIn.bData).RefNo,
                //bData = new ModelBase { bRowID = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value, bType = "EIOU" }
                bData = new ModelBase { bRowID = 0, bType = "EIOU" },
                wRollingBatchGuid = __batchGuid,
                wRollingCentreRefNo = "",
                wRollingCentrePlayType = "P",
                wRateType = 'D',
                wRollingAgentCodeIn = wAgentCodeIn,
                RollingDtl = new TransferRollingModel {
                    wCurrCode = wCurrCode,
                    wChipCode = "HKD",
                    wRateType = 'D',
                    wIsSkipNation = 'N',
                    wSettleCurrCode = wCurrCode
                }
            };
            CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", "", _param, true, ActionType.INSERT);
            LoadData();
            GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, __FundActionType);
        }

        private void OnAddFinacialCentre(object param) {
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoAgentRequired);
                return;
            }

            if (string.IsNullOrEmpty(wCurrCode)) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoCurrCodeRequired);
                return;
            }

            if (FactChipAmt <= 0) {
                ShowMessage(DialogType.Error, Lang.msgFundInErrCannotBeNegativeOrZero);
                return;
            }

            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "",
                new FinancialCentreModel() {
                    bFunctionCd = ViewModelCode.POKERAGENTROLLLST,
                    bActionType = ActionType.INSERT,
                    //pDisplayType = (string)param == "HOLD" ? FinancialDisplayType.HOLD_DEPOSIT : FinancialDisplayType.CHIP_B,
                    pDisplayType = IsFoundIn ? FinancialDisplayType.CHIP_B_WITHDRAWAL : FinancialDisplayType.CHIP_B_DEPOSIT,
                    //bAgentCodeIn = selectedAgentRollTran.AgentCodeIn,
                    bAgentCodeIn = wAgentCodeIn,
                    wCurrCode = wCurrCode,
                    //wAmount = IsFoundIn ? ((GetPokerTranCentreRequestResult)ParamIn.bData).ReqChipBAmt.Value : 0,
                    wAmount = 0,
                    wFinancialServiceType = IsFoundIn ? "WITHDRAWAL" : "DEPOSIT",
                    //bMsg = selectedAgentRollTran.AgentCName,
                    bMsg = wAgentCName + ";" + wCardCode,
                    bData = new ModelBase { bRowID = 0, bType = "ECHIP_B" },
                    //bMsg = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCName,
                    //bRefNo = ((GetPokerTranCentreRequestResult)ParamIn.bData).RefNo,
                    //bData = new ModelBase { bRowID = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value, bType = ((string)param == "HOLD" ? "HOLD_STORE" : "ECHIP_B") }
                    wRollingBatchGuid = __batchGuid,
                    wRollingCentreRefNo = "",
                    wRollingCentrePlayType = "P",
                    wRollingAgentCodeIn = wAgentCodeIn,
                    RollingDtl = new TransferRollingModel {
                        wCurrCode = wCurrCode,
                        wChipCode = "HKD",
                        wRateType = 'D',
                        wIsSkipNation = 'N',
                        wSettleCurrCode = wCurrCode
                    }
                }, true, ActionType.INSERT);
            LoadData();
            GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, __FundActionType);
        }

        private void ReturnData(object pRecord) {
            CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerReturnDtlView", "", new ModelBase() {
                //bRowID = selectedAgentRollTran.PokerAgentRollRID,
                bRowID = 0,
                bData = new { RowID = ((GetPokerTranCentreResponse_ByRowIDResult)pRecord).TranRefRID },
                //bData = new { RowID = 0 },
                bFunctionCd = ViewModelCode.POKERAGENTROLLLST,
                bActionType = ActionType.EDIT,
                bType = ViewModelCode.POKERCENTREDTL,
                bMsg = "EIOU",
            }, true, ActionType.EDIT);
            LoadData();
            GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, __FundActionType);
        }

        private bool IsPokerComp() {
            if (SysInfo.PokerCompanyLst == null) {
                GetPokerCompanyLstRp _u = _repository.GetPokerCompanyLst();
                List<mPokerCompanyModel> _converList = new List<mPokerCompanyModel>();
                if (_u.wLst != null)
                    _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<mPokerCompanyModel>()));

                SysInfo.PokerCompanyLst = _converList;
            }
            if (SysInfo.PokerCompanyLst.Where(w => w.wCompNo == LoginInfo.wCompNo).Any())
                return true;

            return false;
        }

        private void LoadAllPokerAgentRollLst() {
            GetPokerAgentRollLstRp _rp = _repository.GetPokerAgentRollLst(new GetPokerAgentRollLstRt { });
            if (_rp.msg == "OK") {
                AllPokerAgentRollLstPResult = new ObservableCollection<GetPokerAgentRollLstResult>(_rp.wResult);
            }
        }

        private async void SaveData() {

            //Popup確認 在ParamIn傳入實際出碼的數字
            SysInfo.PopupDtlTitle = FundOutAmtTal == 0 ? Lang.typePOKERCENTRECONFIRM_Core : Lang.txtPokerApproveFoundOut;
            if (FundOutAmtTal > 0) {
                CreatePopup(typeof(View.Popup.PopupPokerCentreConfirmView), ViewModelCode.POKERCENTRCONFIRM,
                    new Model.PokerCentreConfirmModel() {
                        wCName = wAgentCName,
                        wCurrCode = wCurrCode,
                        wChipAmt = FundOutAmtTal * (-1),
                        wAgentCodeIn_Display = wAgentCodeIn_Display,
                        wFundActionType = "FUNDOUT"
                    });
            } else {
                CreatePopup(typeof(View.Popup.PopupPokerCentreConfirmView), ViewModelCode.POKERCENTRCONFIRM,
                    new Model.PokerCentreConfirmModel() {
                        wCName = wAgentCName,
                        wCurrCode = wCurrCode,
                        wChipAmt = ChipAmt,
                        wAgentCodeIn_Display = wAgentCodeIn_Display,
                        wFundActionType = "FUNDIN"
                    });
            }
            //var _rtn = await _repository.setProcessPokerA
            //try {
            //    IsBusy = true;

            //    SetProcessPokerAgentRollRp pokerAgentRollRp = new SetProcessPokerAgentRollRp();
            //    SetProcessPokerAgentRollRt pRt = new SetProcessPokerAgentRollRt();

            //    List<PokerAgentRollItem> item = new List<PokerAgentRollItem>();
            //    item.Add(new PokerAgentRollItem {
            //        //AgentCodeIn = selectedAgentRollTran.AgentCodeIn,
            //        AgentCodeIn = wAgentCodeIn,
            //        PokerAgentRollRID = wPokerAgentRollRID,
            //        CompNo = LoginInfo.wCompNo,
            //        CageCodeIn = LoginInfo.wCageCodeIn,
            //        RecType = FundActionType,
            //        CurrCode = wCurrCode,
            //        CashAmt = CapitalCashAmt,
            //        CapitalAmt = FactChipAmt,
            //        ChipAmt = FactChipAmt - CommAmt,
            //        UpdBy = base.UpdateUserRid ?? 0
            //    });

            //    pRt.MainCompNo = LoginInfo.wCompMainNo;
            //    pRt.PokerAgentRollList = item.ToArray();

            //    pokerAgentRollRp = await _repository.SetProcessPokerAgentRoll(pRt);

            //    if (pokerAgentRollRp.msg == "OK") {
            //        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //        wAgentCodeIn = null;
            //        LoadData();
            //        GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, __FundActionType);
            //    } else {
            //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + pokerAgentRollRp.msg);
            //    }

            //} catch (Exception _ex) {
            //    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            //} finally {
            //    IsBusy = false;
            //}
        }

        private void OnEditRollingCentre(Object pRecord) {
            GetPokerAgentRollLstResult _obj = (pRecord as GetPokerAgentRollLstResult);

            if (pRecord is GetPokerAgentRollLstResult && !string.IsNullOrEmpty(_obj.RollingCentreRefNo)) {
                CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView", ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.EDIT, bAgentCodeIn = _obj.AgentCodeIn, bGuid = _obj.RollingCentreBatchGuid, bRefNo = _obj.RollingCentreRefNo }, ActionType.EDIT);
            }
        }

        private void OnCheckOut(Object pRecord) {
            GetPokerAgentRollLstResult _obj = (pRecord as GetPokerAgentRollLstResult);

            switch (_obj.PlayType) {
                case "A":
                    CheckOutWithATran(_obj);
                    break;
                case "P":
                    CheckOutWithPoker(_obj);
                    break;
                default:
                    Check_ActionCodeProcess("UPDATE", new ModelBase() { bData = pRecord, bFunctionCd = ViewModelCode.POKERAGENTROLLLST }, ViewModelCode.POKERAGENTROLLLST);
                    break;
            }

            LoadData();
        }

        private void CheckOutWithPoker(Object pRecord) {
            GetPokerAgentRollLstResult _obj = (pRecord as GetPokerAgentRollLstResult);

            string[] RefNoLst = _obj.IOURefNoLst.Split(',').ToArray();

            CreatePopup("RollsMary.Rolling.dll", "RollsMary.Rolling.View.Popup.PopupRollingCentreExchangeView", "", new RollingTranModel() {
                wAgentCodeIn = _obj.AgentCodeIn,
                wTranNo = "",
                wAgentCardCodeDisplay = _obj.CardCode,
                wAgentCode_Display = _obj.AgentCode_Display,
                wAgentCode = _obj.AgentCode,
                wRollingKey = 0,
                wRolling = 0,
                wCurrCode = _obj.CurrCode,
                wCName = _obj.AgentCName,
                wRateType = 'D',
                wUsedIOU = RefNoLst,
                wBatchGuid = _obj.RollingCentreBatchGuid,
                wExchangeType = "CHECKOUT",
                wChipCode = _obj.ChipCode,
                wAPlayRefNo = _obj.RollingCentreRefNo

            }, true);

        }

        private void CheckOutWithATran(Object pRecord) {
            OnEditRollingCentre(pRecord);
        }

        private async void CheckOutWithNoFundIn(Object pRecord) {
            GetPokerAgentRollLstResult _obj = (pRecord as GetPokerAgentRollLstResult);

            var _confrim = ShowDialogMessage(Lang.txtConfirmOutSide, DialogType.Confirm);

            if (_confrim) {
                try {
                    IsBusy = true;

                    SetProcessPokerAgentRollRp pokerAgentRollRp = new SetProcessPokerAgentRollRp();
                    SetProcessPokerAgentRollRt pRt = new SetProcessPokerAgentRollRt();

                    List<PokerAgentRollItem> item = new List<PokerAgentRollItem>();
                    item.Add(new PokerAgentRollItem {
                        //AgentCodeIn = selectedAgentRollTran.AgentCodeIn,
                        AgentCodeIn = _obj.AgentCodeIn,
                        PokerAgentRollRID = _obj.PokerAgentRollRID,
                        CompNo = LoginInfo.wCompNo,
                        CageCodeIn = LoginInfo.wCageCodeIn,
                        RecType = "FUND_OUT",
                        CurrCode = _obj.CurrCode,
                        CashAmt = 0,
                        CapitalAmt = 0,
                        ChipAmt = 0,
                        CardCode = _obj.CardCode,
                        UpdBy = base.UpdateUserRid ?? 0
                    });

                    pRt.MainCompNo = LoginInfo.wCompMainNo;
                    pRt.PokerAgentRollList = item.ToArray();

                    pokerAgentRollRp = await _repository.SetProcessPokerAgentRollAsync(pRt);

                    if (pokerAgentRollRp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        wAgentCodeIn = null;
                        wCurrCode = "";
                        CapitalCashAmt = 0;
                        UcAgentVM.wAgentCodeIn = null;
                        PokerAgentRollDtlPResult?.Clear();
                        LoadData();
                        GetPokerTranCentreByAgentCodeIn(wAgentCodeIn, wCardCode, __FundActionType);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + pokerAgentRollRp.msg);
                    }

                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        public void Reset() {
            selectedAgentRollTran = null;
            PokerAgentRollDtlPResult?.Clear();
            if (UcAgentVM != null) {
                UcAgentVM.wAgentCodeIn = null;
            }
            PokerCommAmtType = "PokerCommAmt";
        }
        #endregion
    }
}
