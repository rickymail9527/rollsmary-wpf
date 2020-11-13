using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class IOUPenaltyAdjDtlViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOUPenaltyAdjDtlViewModel>(TypeKey);
        }

        #region private members
        private ISettlementRepository __repository;
        public string __curAgentCodeIn;
        public bool __isCheck_Disable_Permanent, __isCheck_Disable_Current, __isCheck_Disable_Penalty;
        private bool __IsSysGen = false;
        private string __PenaltyType;
        private object __penaltyRec;
        #endregion

        public IOUPenaltyAdjDtlViewModel(ISettlementRepository pRepository) {
            __repository = pRepository;
        }

        #region data binding
        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowLocation = _UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowAllCompany = false;
                    _UcCompanyVM.IsShowDropDownComp = _UcCompanyVM.IsShowCage = true;

                }
                return _UcCompanyVM;
            }
        }

        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd) { IncludeTerminate = "I" };
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }


        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    //_UcDateVM.IsShowDate = Get_Record(SearchControl.Date).pDateIsShowDate;
                    _UcDateVM.IsShowYearMth = true;
                    //_UcDateVM.IsShowYear = Get_Record(SearchControl.Date).pDateIsShowYear;
                }
                return _UcDateVM;
            }
        }

        private UcAmountViewModel _UcInAmountVM;
        public UcAmountViewModel UcInAmountVM {
            get {
                //Load when using control
                if (_UcInAmountVM == null) {
                    _UcInAmountVM = new UcAmountViewModel();
                    _UcInAmountVM.IsTenk = false;
                    _UcInAmountVM.wTxtAmount = Lang.txtPenaltyAmt;
                    _UcInAmountVM.wTxtAmountHKD = Lang.txtPenaltyAmtHKD;
                    _UcInAmountVM.wCurrCode = LoginInfo.wCurrCode;
                    _UcInAmountVM.IsShowAllCurr = true;
                    //_UcInAmountVM.IsEnabledwCurrCode = false;
                    _UcInAmountVM.IsReadOnlywFxRate = true;
                    _UcInAmountVM.PropertyChanged += _UcInAmountVM_PropertyChanged;


                }
                return _UcInAmountVM;
            }
        }

        private void _UcInAmountVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            OnCurPenalty_LostFocus();
        }

        private UcAmountViewModel _UcOutAmountVM;
        public UcAmountViewModel UcOutAmountVM {
            get {
                //Load when using control
                if (_UcOutAmountVM == null) {
                    _UcOutAmountVM = new UcAmountViewModel();
                    _UcOutAmountVM.IsTenk = false;
                    _UcOutAmountVM.wTxtAmount = Lang.txtPenaltyRtnAmt;
                    _UcOutAmountVM.wTxtAmountHKD = Lang.txtPenaltyRtnAmtHKD;
                    _UcOutAmountVM.wCurrCode = LoginInfo.wCurrCode;
                    _UcOutAmountVM.IsShowAllCurr = true;
                    //_UcOutAmountVM.IsEnabledwCurrCode = false;
                    _UcOutAmountVM.IsReadOnlywFxRate = true;
                }
                return _UcOutAmountVM;
            }
        }



        private GetIOUPenalty_ByRowIDResult __IOUPenaltyResult;
        public GetIOUPenalty_ByRowIDResult IOUPenaltyResult {
            get {
                return __IOUPenaltyResult;
            }
            set { Set(() => IOUPenaltyResult, ref __IOUPenaltyResult, value); }
        }

        private ObservableCollection<GetIOUTran_RemainResult> __IOUTran_RemainResult;
        public ObservableCollection<GetIOUTran_RemainResult> IOUTran_RemainResult { get { return __IOUTran_RemainResult; } set { Set(() => IOUTran_RemainResult, ref __IOUTran_RemainResult, value); } }

        private ObservableCollection<GetIOUPenaltyDailyDtlResult> __ChangedIOUPenaltyDtlLst = new ObservableCollection<GetIOUPenaltyDailyDtlResult>();

        private ObservableCollection<GetIOUPenaltyDailyDtlResult> __IOUPenaltyDtlLst = null;
        public ObservableCollection<GetIOUPenaltyDailyDtlResult> IOUPenaltyDtlLst { get { return __IOUPenaltyDtlLst; } set { Set(() => IOUPenaltyDtlLst, ref __IOUPenaltyDtlLst, value); } }

        private bool _IsNew;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); RaisePropertyChanged("EditVisable"); } }

        private bool _IsRtn;
        public bool IsRtn { get { return _IsRtn; } set { Set(() => IsRtn, ref _IsRtn, value); RaisePropertyChanged("IsRtnFormVisable"); RaisePropertyChanged("IsNotRtnFormVisable"); } }

        //spInAmt
        private Visibility __PanelInAmtVisibility = Visibility.Visible;
        public Visibility PanelInAmtVisibility { get { return __PanelInAmtVisibility; } set { Set(() => PanelInAmtVisibility, ref __PanelInAmtVisibility, value); } }
        //spOutAmt
        private Visibility __PanelOutAmtVisibility = Visibility.Visible;
        public Visibility PanelOutAmtVisibility { get { return __PanelOutAmtVisibility; } set { Set(() => PanelOutAmtVisibility, ref __PanelOutAmtVisibility, value); } }
        //spPenaltyDiable
        private Visibility __PanelPenaltyDiableVisibility = Visibility.Visible;
        public Visibility PanelPenaltyDiableVisibility { get { return __PanelPenaltyDiableVisibility; } set { Set(() => PanelPenaltyDiableVisibility, ref __PanelPenaltyDiableVisibility, value); } }
        //spIOUInfo
        private Visibility __PanelIOUInfoVisibility = Visibility.Visible;
        public Visibility PanelIOUInfoVisibility { get { return __PanelIOUInfoVisibility; } set { Set(() => PanelIOUInfoVisibility, ref __PanelIOUInfoVisibility, value); } }
        //spPenaltyRtnInfo
        private Visibility __PanelPenaltyRtnInfoVisibility = Visibility.Visible;
        public Visibility PanelPenaltyRtnInfoVisibility { get { return __PanelPenaltyRtnInfoVisibility; } set { Set(() => PanelPenaltyRtnInfoVisibility, ref __PanelPenaltyRtnInfoVisibility, value); } }
        //spIOUPenaltyDtl
        private Visibility __PanelIOUPenaltyDtlVisibility = Visibility.Visible;
        public Visibility PanelIOUPenaltyDtlVisibility { get { return __PanelIOUPenaltyDtlVisibility; } set { Set(() => PanelIOUPenaltyDtlVisibility, ref __PanelIOUPenaltyDtlVisibility, value); } }
        //spCurDateTime
        private Visibility __PanelCurDateTimeVisibility = Visibility.Visible;
        public Visibility PanelCurDateTimeVisibility { get { return __PanelCurDateTimeVisibility; } set { Set(() => PanelCurDateTimeVisibility, ref __PanelCurDateTimeVisibility, value); } }

        //txtIOUInfo
        private string __IOUInfoText;
        public string IOUInfoText { get { return __IOUInfoText; } set { Set(() => IOUInfoText, ref __IOUInfoText, value); } }
        //tbRefNo
        private bool _IsRefNoReadOnly = true;
        public bool IsRefNoReadOnly { get { return _IsRefNoReadOnly; } set { Set(() => IsNew, ref _IsRefNoReadOnly, value); } }
        //btnAddIOUPenaltyDtl
        private Visibility __AddIOUPenaltyDtlVisibility = Visibility.Visible;
        public Visibility AddIOUPenaltyDtlVisibility { get { return __AddIOUPenaltyDtlVisibility; } set { Set(() => AddIOUPenaltyDtlVisibility, ref __AddIOUPenaltyDtlVisibility, value); } }

        private decimal? __OutstandingAmount;
        public decimal? OutstandingAmount { get { return __OutstandingAmount; } set { Set(() => OutstandingAmount, ref __OutstandingAmount, value); } }

        private Visibility __OutstandingVisibility = Visibility.Collapsed;
        public Visibility OutstandingVisibility { get { return __OutstandingVisibility; } set { Set(() => OutstandingVisibility, ref __OutstandingVisibility, value); } }
        //tbTitleSettleDate
        private Visibility __TitleSettleDateVisibility = Visibility.Collapsed;
        public Visibility TitleSettleDateVisibility { get { return __TitleSettleDateVisibility; } set { Set(() => TitleSettleDateVisibility, ref __TitleSettleDateVisibility, value); } }
        //tbTitleCreateDate
        private Visibility __TitleCreateDateVisibility = Visibility.Visible;
        public Visibility TitleCreateDateVisibility { get { return __TitleCreateDateVisibility; } set { Set(() => TitleCreateDateVisibility, ref __TitleCreateDateVisibility, value); } }

        private Visibility __IOUPenaltyDailyNeedChangeVisibility = Visibility.Hidden;
        public Visibility IOUPenaltyDailyNeedChangeVisibility { get { return __IOUPenaltyDailyNeedChangeVisibility; } set { Set(() => IOUPenaltyDailyNeedChangeVisibility, ref __IOUPenaltyDailyNeedChangeVisibility, value); } }

        private string __System;
        public string System { get { return __System; } set { Set(() => System, ref __System, value); } }
        
        //private string __wItemType;
        //public string wItemType { get { return __wItemType; } set { Set(() => wItemType, ref __wItemType, value); } }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private string __txtIOUPenaltyDailyNeedChange;
        public string txtIOUPenaltyDailyNeedChange { get { return __txtIOUPenaltyDailyNeedChange; } set { Set(() => txtIOUPenaltyDailyNeedChange, ref __txtIOUPenaltyDailyNeedChange, value); } }

        private decimal? __IOUPenaltyDetailTotalText;
        public decimal? IOUPenaltyDetailTotalText { get { return __IOUPenaltyDetailTotalText; } set { Set(() => IOUPenaltyDetailTotalText, ref __IOUPenaltyDetailTotalText, value); } }

        private decimal? __IOUPenaltyDailyNeedChangeText;
        public decimal? IOUPenaltyDailyNeedChangeText { get { return __IOUPenaltyDailyNeedChangeText; } set { Set(() => IOUPenaltyDailyNeedChangeText, ref __IOUPenaltyDailyNeedChangeText, value); } }

        #endregion

        #region ICommand

        private ICommand __RefNo_LostFocusCommand;
        public ICommand RefNo_LostFocusCommand {
            get {
                if (__RefNo_LostFocusCommand == null) {
                    __RefNo_LostFocusCommand = new RelayCommand<string>((refno) => RefNo_LostFocus(refno));
                }
                return __RefNo_LostFocusCommand;
            }
        }

        private ICommand __AddIOUPenaltyDtlCommand;
        public ICommand AddIOUPenaltyDtlCommand {
            get {
                if (__AddIOUPenaltyDtlCommand == null) {
                    __AddIOUPenaltyDtlCommand = new RelayCommand(() => AddIOUPenaltyDtl());
                }
                return __AddIOUPenaltyDtlCommand;
            }
        }

        private ICommand __DeleteIOUPenaltyDtlCommand;
        public ICommand DeleteIOUPenaltyDtlCommand {
            get {
                if (__DeleteIOUPenaltyDtlCommand == null) {
                    __DeleteIOUPenaltyDtlCommand = new RelayCommand<GetIOUPenaltyDailyDtlResult>((obj) => DeleteIOUPenaltyDtl(obj));
                }
                return __DeleteIOUPenaltyDtlCommand;
            }
        }

        private ICommand _DisablePenaltyCheckedCommand;
        public ICommand DisablePenaltyCheckedCommand {
            get {
                if (_DisablePenaltyCheckedCommand == null) {
                    _DisablePenaltyCheckedCommand = new RelayCommand(() => OnDisablePenaltyCheckedCommand());
                }
                return _DisablePenaltyCheckedCommand;
            }
        }

        private ICommand _DisablePenaltyUnCheckedCommand;
        public ICommand DisablePenaltyUnCheckedCommand {
            get {
                if (_DisablePenaltyUnCheckedCommand == null) {
                    _DisablePenaltyUnCheckedCommand = new RelayCommand(() => OnDisablePenaltyUnCheckedCommand());
                }
                return _DisablePenaltyUnCheckedCommand;
            }
        }

        private ICommand __CurPenalty_LostFocusCommand;
        public ICommand CurPenalty_LostFocusCommand {
            get {
                if (__CurPenalty_LostFocusCommand == null) {
                    __CurPenalty_LostFocusCommand = new RelayCommand(() => OnCurPenalty_LostFocus());
                }
                return __CurPenalty_LostFocusCommand;
            }
        }
        #endregion

        #region public functions

        public override void Preload() {

            FunctionCd = base.MenuFunctionCd;
            if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJDTL_Y) {
                TitleName = Lang.typeIOUPENALTYADJLST_Y_Core;
                __PenaltyType = "Y";
            } else if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJDTL_F) {
                TitleName = Lang.typeIOUPENALTYADJLST_F_Core;
                __PenaltyType = "F";
            } else if (base.MenuFunctionCd == ViewModelCode.IOUPENALTYADJDTL_IOU) {
                TitleName = Lang.typeIOUPENALTYADJLST_IOU_Core;
                __PenaltyType = "IOU";
            }

            IsNew = PageActionType.HasFlag(ActionType.INSERT);
            IsRtn = ParamIn.bRowID == -1;

            ////base.Set_ViewModel();
            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }
            Set_CommandEnable(CommandLst.DelCommand, false, true);
            SetControl();
            long obj = ParamIn.bData == null ? 0 : (long)ParamIn.bData;
            LoadData(obj);
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            IOUPenaltyResult.wUpdBy = base.UpdateUserRid ?? 0;
            IOUPenaltyResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            if (IsNew) {
                IOUPenaltyResult.wCompNo = UcCompanyVM.wCompNo;
                IOUPenaltyResult.wCageCodeIn = UcCompanyVM.wCageCodeIn;
                IOUPenaltyResult.wAgentCode = UcAgentCodeVM.wAgentCode;
                IOUPenaltyResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                IOUPenaltyResult.wAgentCName = UcAgentCodeVM.wAgentCName;
                IOUPenaltyResult.wYearMth = UcDateVM.wYearMth;
                IOUPenaltyResult.wPeriodCodeIn = UcCompanyVM.wCompNo + "_" + UcDateVM.wYearMth + "_00";

                IOUPenaltyResult.wMType = __PenaltyType;
                IOUPenaltyResult.wSettleTranNo = "";
                IOUPenaltyResult.wTranNo = "";
                //IOUPenaltyResult.wDisable_Current = 0;
                //IOUPenaltyResult.wDisable_Permanent = 0;
                IOUPenaltyResult.wPenaltyRID = (IOUPenaltyResult.wPenaltyRID == -1) ? null : IOUPenaltyResult.wPenaltyRID;
            }
            if (_IsRtn == false) {
                IOUPenaltyResult.wCurPenalty = UcInAmountVM.wAmount;
                IOUPenaltyResult.wCurPenaltyHKD = UcInAmountVM.wAmountHKD;
                IOUPenaltyResult.wInAmt = IOUPenaltyResult.wCurPenalty;
                IOUPenaltyResult.wInAmtHKD = IOUPenaltyResult.wCurPenaltyHKD;
                IOUPenaltyResult.wCurrCode = UcInAmountVM.wCurrCode;
                IOUPenaltyResult.wFxRate = UcInAmountVM.wFxRate;
                //_data.wDisable_Current = Convert.ToInt16((chkDisableCurrent.IsChecked == true) ? 1 : 0);
                //_data.wDisable_Permanent = Convert.ToInt16((chkDisablePermanent.IsChecked == true) ? 1 : 0);
            } else {
                IOUPenaltyResult.wOutAmt = UcOutAmountVM.wAmount;
                IOUPenaltyResult.wOutAmtHKD = UcOutAmountVM.wAmountHKD;
                IOUPenaltyResult.wCurrCode = UcOutAmountVM.wCurrCode;
                IOUPenaltyResult.wFxRate = UcOutAmountVM.wFxRate;
            }

            if (UcAgentCodeVM.AgentData == null || UcDateVM.wYearMth == "" ||
                        (IsNew && IsRtn == false && String.IsNullOrEmpty(IOUPenaltyResult.wRefNo))) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing + ": " + Lang.wAgentCode + ", " + Lang.wYearMth + "," + ((IsRtn == false) ? Lang.global_txtRefNo : ""));
                return false;
            } else if (IOUPenaltyResult.wInAmt == 0 && IOUPenaltyResult.wOutAmt == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing + ": " + Lang.txtPenaltyAmt);
                return false;
            } else if (!IsRtn && IOUPenaltyResult.wInAmt != IOUPenaltyDtlLst.Sum(q => q.wCurPenalty)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMAmountNotMatchDetail);
                return false;
            } else if (IsRtn && string.IsNullOrEmpty(IOUPenaltyResult.wItemType)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing + ": " + Lang.txtIOUPenaltyReturnType);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
        }

        public override bool Before_DelCommand() {
            if (IOUPenaltyResult.wTotSettleAmt != 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoSettleExisted + ", " + Lang.global_msgInfoNotAllowToDel);
                return false;
            }

            return base.Before_DelCommand();
        }
        public override void Run_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            DeleteData();
            //}
        }

        #endregion

        #region private functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.IOUPENALTYADJDTL_IOU;
            //ModuleTitle = Lang.typeIOUPENALTYADJLST_IOU_Core;
            //TitleName = Lang.typeIOUPENALTYADJLST_IOU_Core;
            base.Set_ViewModel();
        }
        private void AddIOUPenaltyDtl() {
            if (IOUPenaltyResult != null && IOUPenaltyResult.wRefNo != "" && IOUPenaltyResult.wCreateDate != null) {

                decimal _remain = GetRemain(DateTime.UtcNow.AddHours(8).Date, IOUPenaltyResult.wBFRemain ?? 0);

                var _rec = new GetIOUPenaltyDailyDtlResult() {
                    RowID = 0,
                    wDate = DateTime.UtcNow.AddHours(8).Date,
                    wCurrCode = IOUPenaltyResult.wCurrCode,
                    wFxRate = IOUPenaltyResult.wFxRate,
                    wRtnAmt = 0,
                    wRtnAmtHKD = 0,
                    wCurPenalty = 0,
                    wCurPenaltyHKD = 0,
                    wPenaltyRate = IOUPenaltyResult.wPenaltyRate,
                    wPenaltyDays = 1,
                    //wBFRemain = IOUPenaltyResult.wBFRemain,
                    //wBFRemainHKD = IOUPenaltyResult.wBFRemainHKD,
                    //wRemainAmt = IOUPenaltyResult.wBFRemain,
                    //wRemainAmtHKD = IOUPenaltyResult.wBFRemainHKD
                    wBFRemain = _remain,
                    wBFRemainHKD = _remain * IOUPenaltyResult.wFxRate,
                    wRemainAmt = _remain,
                    wRemainAmtHKD = _remain * IOUPenaltyResult.wFxRate
                };
                IOUPenaltyDtlLst.Add(_rec);
            }
        }
        private void DeleteIOUPenaltyDtl(GetIOUPenaltyDailyDtlResult obj) {
            if (IOUPenaltyResult == null) return;
            if (obj.RowID != 0) {
                IOUPenaltyDtlLst.Remove(obj);

                __ChangedIOUPenaltyDtlLst.Add(new GetIOUPenaltyDailyDtlResult {
                    RowID = obj.RowID,
                    wPenaltyRID = obj.wPenaltyRID,
                    wStatus = obj.wStatus,
                    wRecordState = 2
                });
            } else {
                IOUPenaltyDtlLst.Remove(obj);
                __ChangedIOUPenaltyDtlLst.Remove(obj);
            }

            OnCurPenalty_LostFocus();
        }

        private void OnDisablePenaltyCheckedCommand() {

            //UcInAmountVM.IsReadOnlywAmount = false;

        }

        private void OnDisablePenaltyUnCheckedCommand() {

            UcInAmountVM.IsReadOnlywAmount = true;

        }

        private void OnCurPenalty_LostFocus() {
            if (IOUPenaltyDtlLst != null) {
                decimal? _penaltyDetailTotal = IOUPenaltyDtlLst.Sum(q => q.wCurPenalty);
                IOUPenaltyDetailTotalText = _penaltyDetailTotal;
                if (UcInAmountVM.wAmount >= _penaltyDetailTotal) {
                    txtIOUPenaltyDailyNeedChange = Lang.txtIOUPenaltyDailyNeedAdd;
                    IOUPenaltyDailyNeedChangeText = (UcInAmountVM.wAmount - _penaltyDetailTotal);
                } else if (UcInAmountVM.wAmount <= _penaltyDetailTotal) {
                    txtIOUPenaltyDailyNeedChange = Lang.txtIOUPenaltyDailyNeedReduce;
                    IOUPenaltyDailyNeedChangeText = (_penaltyDetailTotal - UcInAmountVM.wAmount);
                }

                if (IOUPenaltyDailyNeedChangeText > 0) {
                    IOUPenaltyDailyNeedChangeVisibility = Visibility.Visible;
                } else {
                    IOUPenaltyDailyNeedChangeVisibility = Visibility.Hidden;

                }
            }
        }


        private async void DeleteData() {
            if (IOUPenaltyDtlLst != null && IOUPenaltyDtlLst.Count > 0) {
                __ChangedIOUPenaltyDtlLst.Clear();
                foreach (GetIOUPenaltyDailyDtlResult obj in IOUPenaltyDtlLst) {
                    __ChangedIOUPenaltyDtlLst.Add(new GetIOUPenaltyDailyDtlResult {
                        RowID = obj.RowID,
                        wPenaltyRID = IOUPenaltyResult.RowID,
                        wYearMth = IOUPenaltyResult.wYearMth,
                        wDate = obj.wDate,
                        wIOURid = IOUPenaltyResult.wIOURid,
                        wCurrCode = IOUPenaltyResult.wCurrCode,
                        wFxRate = IOUPenaltyResult.wFxRate,
                        wBFRemain = obj.wBFRemain,
                        wBFRemainHKD = obj.wBFRemainHKD,
                        wRtnAmt = obj.wRtnAmt,
                        wRtnAmtHKD = obj.wRtnAmtHKD,
                        wRtnDate = obj.wRtnDate,
                        wPenaltyDays = obj.wPenaltyDays,
                        wPenaltyRate = obj.wPenaltyRate,
                        wCurPenalty = obj.wCurPenalty,
                        wCurPenaltyHKD = obj.wCurPenaltyHKD,
                        wRemainAmt = obj.wRemainAmt,
                        wRemainAmtHKD = obj.wRemainAmtHKD,
                        wStatus = "A",
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wType = "D",
                        wMType = obj.wMType,
                        wRecordState = 2
                    });
                }
            } else {
                __ChangedIOUPenaltyDtlLst.Add(new GetIOUPenaltyDailyDtlResult {
                    wPenaltyRID = IOUPenaltyResult.RowID,
                });
            }

            //var _rtn = await __repository.SetProcessIOUPenalty(IOUPenaltyResult, __ChangedIOUPenaltyDtlLst.ToList(), ActionType.DELETE);
            var _rtn = await __repository.SetPenaltyCentre(IOUPenaltyResult, __ChangedIOUPenaltyDtlLst.ToList(), ActionType.DELETE, UpdateUserRid ?? 0, UpdateAuthRid ?? 0);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        private async void SaveData() {
            if (IOUPenaltyDtlLst != null && IOUPenaltyDtlLst.Count > 0) {
                foreach (GetIOUPenaltyDailyDtlResult obj in IOUPenaltyDtlLst) {
                    if (obj.RowID == 0) {
                        __ChangedIOUPenaltyDtlLst.Add(new GetIOUPenaltyDailyDtlResult {
                            wPenaltyRID = IOUPenaltyResult.RowID,
                            wYearMth = IOUPenaltyResult.wYearMth,
                            wDate = obj.wDate,
                            wIOURid = IOUPenaltyResult.wIOURid,
                            wCurrCode = IOUPenaltyResult.wCurrCode,
                            wFxRate = IOUPenaltyResult.wFxRate,
                            wBFRemain = obj.wBFRemain,
                            wBFRemainHKD = obj.wBFRemainHKD,
                            wRtnAmt = obj.wRtnAmt,
                            wRtnAmtHKD = obj.wRtnAmtHKD,
                            wRtnDate = obj.wRtnDate,
                            wPenaltyDays = obj.wPenaltyDays,
                            wPenaltyRate = obj.wPenaltyRate,
                            wCurPenalty = obj.wCurPenalty,
                            wCurPenaltyHKD = obj.wCurPenaltyHKD,
                            wRemainAmt = obj.wRemainAmt,
                            wRemainAmtHKD = obj.wRemainAmtHKD,
                            wStatus = "A",
                            wMType = IOUPenaltyResult.wMType,
                            wUpdBy = base.UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wType = "D",
                            
                            wRecordState = 0
                        });
                    } else if (obj.wRecordState == 1) {
                        __ChangedIOUPenaltyDtlLst.Add(new GetIOUPenaltyDailyDtlResult {
                            RowID = obj.RowID,
                            wPenaltyRID = IOUPenaltyResult.RowID,
                            wYearMth = IOUPenaltyResult.wYearMth,
                            wDate = obj.wDate,
                            wIOURid = IOUPenaltyResult.wIOURid,
                            wCurrCode = IOUPenaltyResult.wCurrCode,
                            wFxRate = IOUPenaltyResult.wFxRate,
                            wBFRemain = obj.wBFRemain,
                            wBFRemainHKD = obj.wBFRemainHKD,
                            wRtnAmt = obj.wRtnAmt,
                            wRtnAmtHKD = obj.wRtnAmtHKD,
                            wRtnDate = obj.wRtnDate,
                            wPenaltyDays = obj.wPenaltyDays,
                            wPenaltyRate = obj.wPenaltyRate,
                            wCurPenalty = obj.wCurPenalty,
                            wCurPenaltyHKD = obj.wCurPenaltyHKD,
                            wRemainAmt = obj.wRemainAmt,
                            wRemainAmtHKD = obj.wRemainAmtHKD,
                            wMType = obj.wMType,
                            wStatus = "A",
                            wUpdBy = base.UpdateUserRid ?? 0,
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wType = "D",
                            wRecordState = 1
                        });
                    }
                }
            } else {
                __ChangedIOUPenaltyDtlLst.Add(new GetIOUPenaltyDailyDtlResult {
                    wPenaltyRID = IOUPenaltyResult.RowID,
                });
            }
            //return;
            IOUPenaltyResult.wUpdBy = base.UpdateUserRid ?? 0;
            if (IOUPenaltyResult.wOutAmt != 0 && IOUPenaltyResult.wPenaltyRID == 0) {
                IOUPenaltyResult.wPenaltyRID = null;
            }

            if (IOUPenaltyResult.wOutAmt != 0) {
                IOUPenaltyResult.wFxRate = 1;
            }


            //var _rtn = await __repository.SetProcessIOUPenalty(IOUPenaltyResult, __ChangedIOUPenaltyDtlLst.ToList(), PageActionType);
            var _rtn = await __repository.SetPenaltyCentre(IOUPenaltyResult, __ChangedIOUPenaltyDtlLst.ToList(), PageActionType, UpdateUserRid ?? 0, UpdateAuthRid ?? 0);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        private async void RefNo_LostFocus(string refno) {
            if (!string.IsNullOrEmpty(refno)) {
                if (IOUPenaltyResult != null) {
                    if (UcAgentCodeVM.AgentData != null) {
                        if (__PenaltyType == "IOU" || __PenaltyType == "") {
                            var _u = await __repository.GetIOUTran_ByRefNo(refno);
                            if (_u.wLst != null && _u.wLst.Where(q => (string.IsNullOrEmpty(q.wAgentCodeInRoll) ? q.wAgentCodeIn : q.wAgentCodeInRoll) == UcAgentCodeVM.wAgentCodeIn).Count() == 0) {
                                ShowMessage(DialogType.Caution, Lang.wRefNo + " " + Lang.global_msgInfoNotFound);
                                IOUPenaltyResult.wRefNo = "";
                                IOUTran_RemainResult = null;
                                return;
                            } else {

                                var _uu = await __repository.GetIOUTran_Remain(new GetIOUTran_RemainRt() { pRefNo = refno, pType = "IOU", pLineGrp = LoginInfo.wLineGrp });
                                IOUTran_RemainResult = new ObservableCollection<GetIOUTran_RemainResult>(_uu.wLst);

                                var _rec = _u.wLst.FirstOrDefault();

                                if (__PenaltyType == "Y") {
                                    TitleSettleDateVisibility = Visibility.Visible;
                                    TitleCreateDateVisibility = Visibility.Collapsed;
                                }

                                IOUPenaltyResult.wIOURid = _rec.RowID;
                                IOUPenaltyResult.wCreateDate = _rec.wDate;
                                IOUPenaltyResult.wPenaltyStartDate = _rec.wDate.AddDays(_rec.wCreditDay + 1);
                                IOUPenaltyResult.wCurrCode = _rec.wCurrCode;
                                IOUPenaltyResult.wFxRate = _rec.wFxRate;
                                IOUPenaltyResult.wAmount = _rec.wAmount;
                                IOUPenaltyResult.wAmountHKD = _rec.wAmountHKD;
                                IOUPenaltyResult.wBFRemain = _rec.wAmount - _rec.wTotSetAmt;
                                IOUPenaltyResult.wBFRemainHKD = _rec.wAmountHKD - _rec.wTotSetAmtHKD;
                                IOUPenaltyResult.wRtnAmt = 0;
                                IOUPenaltyResult.wRtnAmtHKD = 0;
                                IOUPenaltyResult.wRtnDate = null;
                                IOUPenaltyResult.wPenaltyDays = _rec.wCreditDay;
                                IOUPenaltyResult.wPenaltyRate = _rec.wPenaltyRate;

                                UcInAmountVM.wCurrCode = _rec.wCurrCode;
                                UcOutAmountVM.wCurrCode = _rec.wCurrCode;

                                if (_rec.wRateType == 'M') {
                                    UcInAmountVM.IsMonthRate = true;
                                    UcInAmountVM.wSourceCurrCode = _rec.wSourceCurrCode;
                                    UcInAmountVM.wSourceFxRate = _rec.wSourceFxRate ?? 0;
                                    UcInAmountVM.wFxRate = _rec.wFxRate ?? 1;
                                }

                            }
                        } else if (__PenaltyType == "Y" || __PenaltyType == "F") {

                            var _u = await __repository.GetSpecialIOUTran_ByRefNoType(refno, __PenaltyType);
                            if (_u.wLst != null && _u.wLst.Where(q => (string.IsNullOrEmpty(q.wAgentCodeInRoll) ? q.wAgentCodeIn : q.wAgentCodeInRoll) == UcAgentCodeVM.wAgentCodeIn).Count() == 0) {
                                ShowMessage(DialogType.Caution, Lang.wRefNo + " " + Lang.global_msgInfoNotFound);
                                IOUPenaltyResult.wRefNo = "";
                                IOUTran_RemainResult = null;
                                return;
                            } else {
                                var _uu = await __repository.GetIOUTran_Remain(new GetIOUTran_RemainRt() { pRefNo = refno, pType = "SPIOU", pLineGrp = LoginInfo.wLineGrp });
                                IOUTran_RemainResult = new ObservableCollection<GetIOUTran_RemainResult>(_uu.wLst);

                                var _rec = _u.wLst.FirstOrDefault();

                                if (__PenaltyType == "Y") {
                                    TitleSettleDateVisibility = Visibility.Visible;
                                    TitleCreateDateVisibility = Visibility.Collapsed;
                                }

                                if (_rec.wCheckOutDateTime != null) {
                                    if (_rec.wType == "Y") {
                                        IOUPenaltyResult.wPenaltyStartDate = _rec.wCheckOutDateTime.Value.AddDays(_rec.wCreditDay + 1);
                                    } else if (_rec.wType == "F") {
                                        IOUPenaltyResult.wPenaltyStartDate = _rec.wDate.AddDays(_rec.wCreditDay + 1);
                                    }
                                } else {
                                    IOUPenaltyResult.wPenaltyStartDate = null;
                                }

                                IOUPenaltyResult.wIOURid = _rec.RowID;
                                //_data.wCreateDate = _rec.wDate;
                                IOUPenaltyResult.wCreateDate = _rec.wCheckOutDateTime;
                                IOUPenaltyResult.wCurrCode = "HKD";    // use HKD for all Special Penalty
                                IOUPenaltyResult.wFxRate = 1;
                                IOUPenaltyResult.wAmount = (_rec.wAmount);
                                IOUPenaltyResult.wAmountHKD = (_rec.wAmountHKD);
                                IOUPenaltyResult.wBFRemain = (_rec.wAmount - _rec.wTotSetAmt);
                                IOUPenaltyResult.wBFRemainHKD = (_rec.wAmountHKD - _rec.wTotSetAmtHKD);
                                IOUPenaltyResult.wRtnAmt = 0;
                                IOUPenaltyResult.wRtnAmtHKD = 0;
                                IOUPenaltyResult.wRtnDate = null;
                                IOUPenaltyResult.wPenaltyDays = _rec.wCreditDay;
                                IOUPenaltyResult.wPenaltyRate = (_rec.wPenaltyRate);
                            }
                        }
                        IOUPenaltyResult.wRefNo = refno.ToUpper();
                        //tbRefNo.Text = tbRefNo.Text.ToUpper();
                        //ddsIOUPenaltyDtl.Clear();
                        if (IOUPenaltyDtlLst != null) {
                            IOUPenaltyDtlLst.Clear();
                        }
                    } else {
                        ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + Lang.wAgent);
                        IOUPenaltyResult.wRefNo = "";
                    }
                }
            }
        }
        private void SetControl() {
            OutstandingVisibility = Visibility.Collapsed;
            PanelInAmtVisibility = Visibility.Collapsed;
            PanelOutAmtVisibility = Visibility.Collapsed;
            PanelPenaltyDiableVisibility = Visibility.Visible;
            PanelIOUInfoVisibility = Visibility.Visible;
            PanelPenaltyRtnInfoVisibility = Visibility.Collapsed;
            if (!IsNew) {
                UcDateVM.wIsEnabled = false;
                //this.lbShift.IsEnabled = false;
                UcCompanyVM.wIsEnabled = false;
                UcAgentCodeVM.wIsEnabled = false;
                PanelCurDateTimeVisibility = Visibility.Visible;
            } else {
                UcDateVM.wIsEnabled = true;
                //this.lbShift.IsEnabled = true;
                UcCompanyVM.wIsEnabled = true;
                UcAgentCodeVM.wIsEnabled = true;
                PanelCurDateTimeVisibility = Visibility.Collapsed;
            }

            if (IsRtn) {
                PanelOutAmtVisibility = Visibility.Visible;
                PanelPenaltyDiableVisibility = Visibility.Collapsed;
                PanelIOUInfoVisibility = Visibility.Collapsed;
                PanelPenaltyRtnInfoVisibility = Visibility.Visible;
                PanelIOUPenaltyDtlVisibility = Visibility.Collapsed;

            } else {
                PanelInAmtVisibility = Visibility.Visible;
            }

            if (__PenaltyType == "F") {
                IOUInfoText = Lang.PenaltyTypeF + Lang.txtIOUInfo;
            } else if (__PenaltyType == "Y") {
                IOUInfoText = Lang.PenaltyTypeY + Lang.txtIOUInfo;
            } else {
                IOUInfoText = Lang.txtIOUInfo;
            }

            UcInAmountVM.wTxtAmount = ((__PenaltyType == "F" || __PenaltyType == "Y") ? Lang.txtPenaltyAmtHKD : Lang.txtPenaltyAmt);
            UcOutAmountVM.wTxtAmount = ((__PenaltyType == "F" || __PenaltyType == "Y") ? Lang.txtPenaltyRtnAmtHKD : Lang.txtPenaltyRtnAmt);
        }

        void _UcAgentCodeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (IsNew && ParamIn.bData == null && UcAgentCodeVM.wAgentCodeIn != null && UcOutAmountVM.wCurrCode != null) {
                        GetIOUPenaltyOutstanding(UcAgentCodeVM.wAgentCodeIn, UcOutAmountVM.wCurrCode);
                    }
                    break;
                default:
                    break;
            }
        }

        private async void GetIOUPenaltyOutstanding(string pAgentCodeIn, string pCurrCode) {
            OutstandingAmount = await __repository.GetIOUPenaltyOutstanding(LoginInfo.wCompNo, pAgentCodeIn, pCurrCode);
            if (OutstandingAmount != null) {
                OutstandingVisibility = Visibility.Visible;
            }
        }

        private async void LoadData(long obj) {
            if (obj <= 0 || IsNew) {
                var _dbU = await __repository.GetIOUPenalty_ByRowID(obj);
                if (_dbU.msg == "OK") {
                    GetIOUPenalty_ByRowIDResult _dbObj = _dbU.wResult;
                    if (_dbObj == null) {
                        _dbObj = new GetIOUPenalty_ByRowIDResult();
                    }
                    IOUPenaltyResult = new GetIOUPenalty_ByRowIDResult() {
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wShift = LoginInfo.wInputShift[0],
                        wDate = (DateTime)LoginInfo.wInputDate,
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                        wActionType = (IsRtn == true) ? "ADJ" : "",
                        wRemark = "",
                        wInAmt = 0,
                        wItemType = "",
                        wStatus = 'O',
                        wRefNo = "",
                        wCreateDate = null,
                        //wAmount = 0,
                        wPenaltyStartDate = null,
                        //wRemainAmt=0,
                        //wRtnAmt=0,
                        wRtnDate = null,
                        wPenaltyDays = null,
                        //wPenaltyRate=0,
                        wBFRemain = 0,
                        wDisable_Current = 0,
                        wDisable_Permanent = 0,
                        wTotSettleAmt = 0,
                        wSystem = "",
                        wMType = __PenaltyType,
                        wSettleType = "",
                        // Penalty Record
                        wAgentCodeIn = (_dbObj != null) ? _dbObj.wAgentCodeIn : "",
                        wOutAmt = (_dbObj != null && IsRtn == true) ? _dbObj.wOutstandAmt : 0,
                        wOutAmtHKD = (_dbObj != null && IsRtn == true) ? _dbObj.wOutstandAmtHKD : 0,
                        wPenaltyRID = (_dbObj != null) ? _dbObj.RowID : -1,
                        wPen_YearMth = (_dbObj != null) ? _dbObj.wYearMth : "",
                        wPen_RefNo = (_dbObj != null) ? _dbObj.wRefNo : "",
                        wPen_PenaltyDay = (_dbObj != null) ? _dbObj.wPenaltyDays : null,
                        wPen_PenaltyRate = (_dbObj != null) ? _dbObj.wPenaltyRate : null,
                        wPen_CurPenalty = (_dbObj != null) ? _dbObj.wCurPenalty : null,
                        wPen_OutstandAmt = (_dbObj != null) ? _dbObj.wOutstandAmt : null,
                        wCurrCode = (_dbObj != null) ? _dbObj.wCurrCode : LoginInfo.wCurrCode,
                        wFxRate = (IsRtn) ? UcOutAmountVM.wFxRate : UcInAmountVM.wFxRate
                    };

                    if (IOUPenaltyResult.wPen_RefNo != null) {
                        var _iouu = await __repository.GetIOUTran_ByRefNo(IOUPenaltyResult.wPen_RefNo);
                        if (_iouu != null) {
                            var _rec = _iouu.wLst.FirstOrDefault();

                            if (_rec != null && _rec.wRateType == 'M') {
                                UcOutAmountVM.IsMonthRate = true;
                                UcOutAmountVM.wSourceCurrCode = _rec.wSourceCurrCode;
                                UcOutAmountVM.wSourceFxRate = _rec.wSourceFxRate ?? 0;
                                UcOutAmountVM.wFxRate = _rec.wFxRate ?? 1;
                            }
                        }
                    }

                } else {
                    ShowMessage(DialogType.Error, _dbU.msg);
                }


                // if (__PenaltyType != "Y" && __PenaltyType != "F") {
                //_UcOutAmountVM.IsEnabledwCurrCode = true;
                //ucOutAmt.brdAmount.BorderThickness = new Thickness(0);
                //ucOutAmt.lblRemark.Visibility = Visibility.Collapsed;

                //}

                //if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                //    var array = LoginInfo.wPeriodCodeIn.Split('_');
                //    UcDateVM.wYearMth = array[1];
                //}

                //if (AcsShared.PageParam.PageName == "AgentSummary" && AcsShared.PageParam.ReturnKey != null) {
                //    ucAgent.BindingAgentCodeIn = ((spqGetAgentByAgentCodeResult)AcsShared.PageParam.ReturnKey).wAgentCodeIn;
                //}
            } else {
                UcAgentCodeVM.wIsEnabled = false;
                var _u = await __repository.GetIOUPenalty_ByRowID(obj);
                IOUPenaltyResult = _u.wResult;
                if (IOUPenaltyResult == null) {
                    throw new Exception("Can't find record");
                } else {
                    var _iouu = await __repository.GetIOUTran_ByRefNo(IOUPenaltyResult.wRefNo);
                    if (_iouu != null) {
                        var _rec = _iouu.wLst.FirstOrDefault();

                        if (_rec != null && _rec.wRateType == 'M') {
                            UcInAmountVM.IsMonthRate = true;
                            UcInAmountVM.wSourceCurrCode = _rec.wSourceCurrCode;
                            UcInAmountVM.wSourceFxRate = _rec.wSourceFxRate ?? 0;
                            UcInAmountVM.wFxRate = _rec.wFxRate ?? 1;
                        }
                    }
                }

                //if (String.IsNullOrEmpty(IOUPenaltyResult.wSystem)) {
                //    IOUPenaltyResult.wSystem = "N";
                //}
            }

            UcDateVM.wIsEnabled = false;
            IsRefNoReadOnly = true;

            if (IsNew) {
                UcDateVM.wIsEnabled = true;
                IsRefNoReadOnly = (String.IsNullOrEmpty(IOUPenaltyResult.wSystem) && IsRtn == true) ? true : false;

            } else {
                UcInAmountVM.IsEnabledwCurrCode = false;
                UcInAmountVM.IsReadOnlywFxRate = true;
                UcOutAmountVM.IsEnabledwCurrCode = false;
                UcOutAmountVM.IsReadOnlywFxRate = true;
            }

            if (IsRtn) {
                UcOutAmountVM.wAmount = IOUPenaltyResult.wOutAmt ?? 0;
                UcOutAmountVM.wCurrCode = IOUPenaltyResult.wCurrCode;
            } else {
                UcInAmountVM.wAmount = IOUPenaltyResult.wCurPenalty ?? 0;
                UcInAmountVM.wCurrCode = IOUPenaltyResult.wCurrCode;
            }
            IOUPenaltyDetailTotalText = UcInAmountVM.wAmount;
            __curAgentCodeIn = IOUPenaltyResult.wAgentCodeIn;
            __isCheck_Disable_Permanent = (IOUPenaltyResult.wDisable_Current == 1) ? true : false;
            __isCheck_Disable_Current = (IOUPenaltyResult.wDisable_Permanent == 1) ? true : false;
            __isCheck_Disable_Penalty = (IOUPenaltyResult.wDisable_Penalty == 1) ? true : false;
            if (!String.IsNullOrWhiteSpace(IOUPenaltyResult.wPeriodCodeIn)) {
                var array = IOUPenaltyResult.wPeriodCodeIn.Split('_');
                UcDateVM.wYearMth = array[1];
            }
            if (!String.IsNullOrWhiteSpace(__curAgentCodeIn)) {
                UcAgentCodeVM.wAgentCodeIn = __curAgentCodeIn;
                UcAgentCodeVM.GetAgentCommand.Execute(null);
            }
            UcCompanyVM.wCompNo = IOUPenaltyResult.wCompNo;
            UcCompanyVM.wCageCodeIn = IOUPenaltyResult.wCageCodeIn;
            __IsSysGen = (IOUPenaltyResult.wSystem == "Y") ? true : false;
            System = (__IsSysGen) ? "Y" : "N";
            UcInAmountVM.IsReadOnlywAmount = (!__IsSysGen) ? false : true;
            UcOutAmountVM.IsReadOnlywAmount = (!__IsSysGen) ? false : true;
            //if (IOUPenaltyResult.wDisable_Penalty == 1) {
            //    UcInAmountVM.IsReadOnlywAmount = false;
            //}
            if (!IsNew) {
                Set_CommandEnable(CommandLst.DelCommand, !__IsSysGen, true);
            }
            //btnDelete.Visibility = (__IsSysGen) ? Visibility.Collapsed : Visibility.Visible;  // is system generate  

            HideColumns = IOUPenaltyResult.wSystem == "Y" ? "0" : "";

            LoadIOUPenaltyDtl(IOUPenaltyResult.RowID);
        }

        private async void LoadIOUPenaltyDtl(long? pRowID) {

            if (IOUPenaltyDtlLst != null) {
                IOUPenaltyDtlLst.CollectionChanged -= IOUPenaltyDtlLst_CollectionChanged;
            }

            IOUPenaltyDtlLst = new ObservableCollection<GetIOUPenaltyDailyDtlResult>();
            IOUPenaltyDtlLst.CollectionChanged += IOUPenaltyDtlLst_CollectionChanged;

            if (pRowID != 0) {
                var _rp = await __repository.GetIOUPenaltyDailyDtl("", "", "", pRowID, null);
                if (_rp.wLst != null) {

                    foreach (var item in _rp.wLst) {
                        IOUPenaltyDtlLst.Add(item);
                    }
                }

            }
        }



        private void IOUPenaltyDtlLst_CollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {
            if (e.Action == NotifyCollectionChangedAction.Remove) {
                foreach (GetIOUPenaltyDailyDtlResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= IOUPenaltyDtlLst_PropertyChanged;
                }
            } else if (e.Action == NotifyCollectionChangedAction.Add) {
                foreach (GetIOUPenaltyDailyDtlResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += IOUPenaltyDtlLst_PropertyChanged;
                }
            }
        }

        private void IOUPenaltyDtlLst_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            GetIOUPenaltyDailyDtlResult _data = (GetIOUPenaltyDailyDtlResult)sender;

            switch (e.PropertyName) {
                case "wDate":
                    _data.wRecordState = 1;

                    decimal _remain = GetRemain(_data.wDate, _data.wRemainAmt ?? 0);

                    _data.wBFRemain = _remain;
                    _data.wRemainAmt = _remain;
                    _data.wBFRemainHKD = _remain * _data.wFxRate;
                    _data.wRemainAmtHKD = _remain * _data.wFxRate;
                    break;
                case "wCurPenalty":
                    _data.wRecordState = 1;
                    break;
                default:
                    break;
            }
        }

        private decimal GetRemain(DateTime? pDate, decimal pRemain) {
            if (pDate == null || IOUTran_RemainResult == null) {
                return pRemain;
            } else {
                if (IOUTran_RemainResult.Where(q => q.wFmDate <= pDate && q.wToDate > pDate).Count() > 0) {
                    return IOUTran_RemainResult.Where(q => q.wFmDate <= pDate && q.wToDate > pDate).FirstOrDefault().wAmount ?? 0;
                } else {
                    return pRemain;
                }
            }
        }

        #endregion
    }
}
