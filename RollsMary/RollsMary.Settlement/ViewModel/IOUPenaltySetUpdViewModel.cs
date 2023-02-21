using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows;

namespace RollsMary.Settlement.ViewModel {
    public class IOUPenaltySetUpdViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOUPenaltySetUpdViewModel>(TypeKey);
        }

        #region properties
        private ISettlementRepository __repository;
        private bool __isIndividual;
        private string __locationGrp = "";
        private bool __isPageNew;
        #endregion

        public IOUPenaltySetUpdViewModel(ISettlementRepository repository) {
            __repository = repository;
        }

        #region getter and setter

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel() {
                        IsShowAllCompany = false,
                        IsShowComp = false,
                        IsShowAllLocation = false,
                        IsShowCurrCode = true,
                    };

                }
                return _UcCompanyVM;
            }
        }

        //股東組
        private UcAgentViewModel _UcShareGrpVM;
        public UcAgentViewModel UcShareGrpVM {
            get {
                if (_UcShareGrpVM == null) {
                    _UcShareGrpVM = new UcAgentViewModel(this.FunctionCd);
                    _UcShareGrpVM.wAgentCodeText = Lang.wIsShareGrp;
                    _UcShareGrpVM.wIsEnabled = false;
                }
                return _UcShareGrpVM;
            }
        }
        //股東
        private UcAgentViewModel _UcShareVM;
        public UcAgentViewModel UcShareVM {
            get {
                if (_UcShareVM == null) {
                    _UcShareVM = new UcAgentViewModel(this.FunctionCd);
                    _UcShareVM.wAgentCodeText = Lang.global_txtAgentTypeShare;
                    _UcShareVM.wIsEnabled = false;
                }
                return _UcShareVM;
            }
        }
        //個人戶口
        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.wAgentCodeText = Lang.txtIndividualAgent;
                }
                return _UcAgentVM;
            }
        }
        //轉碼戶口
        private UcAgentViewModel _UcAgentRollVM;
        public UcAgentViewModel UcAgentRollVM {
            get {
                if (_UcAgentRollVM == null) {
                    _UcAgentRollVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentRollVM.wAgentCodeText = Lang.wAgentCodeInRoll;
                }
                return _UcAgentRollVM;
            }
        }

        private UcDateTimePeriodViewModel _UcDateVM;
        public UcDateTimePeriodViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateTimePeriodViewModel();
                    _UcDateVM.IsShowTime = false;
                    _UcDateVM.IsShowDateShift = false;
                }
                return _UcDateVM;
            }
        }
        private Visibility _VisSpLocationGrp = Visibility.Collapsed;
        public Visibility VisSpLocationGrp { get { return _VisSpLocationGrp; } set { Set(() => VisSpLocationGrp, ref _VisSpLocationGrp, value); } }

        private Visibility _VisSpShareGroup = Visibility.Visible;
        public Visibility VisSpShareGroup { get { return _VisSpShareGroup; } set { Set(() => VisSpShareGroup, ref _VisSpShareGroup, value); } }

        private Visibility _VisAgentVM = Visibility.Visible;
        public Visibility VisAgentVM { get { return _VisAgentVM; } set { Set(() => VisAgentVM, ref _VisAgentVM, value); } }

        private Visibility _VisSpUpdateInfo = Visibility.Visible;
        public Visibility VisSpUpdateInfo { get { return _VisSpUpdateInfo; } set { Set(() => VisSpUpdateInfo, ref _VisSpUpdateInfo, value); } }

        private string _penaltyType = "IOU";
        public string penaltyType { get { return _penaltyType; } set { Set(() => penaltyType, ref _penaltyType, value); } }

        private GetIOUPenaltySetListResult _IOUPenalty;
        public GetIOUPenaltySetListResult IOUPenalty { get { return _IOUPenalty; } set { Set(() => IOUPenalty, ref _IOUPenalty, value); } }

        private string _wRefNo;
        public string wRefNo { get { return _wRefNo; } set { Set(() => wRefNo, ref _wRefNo, value); } }


        private string __wRollSource = "";
        public string wRollSource { get { return __wRollSource; } set { Set(() => wRollSource, ref __wRollSource, value); } }

        public List<Option> RollSourceLst {
            get {

                List<Option> _Rtn = Share.Global.OptionLst.RollSource.Options_RollSource_IOUPenalty_All;

                return _Rtn;
            }
        }
        #endregion

        #region public function

        public override void Preload() {
            __isPageNew = (ParamIn.bActionType == ActionType.INSERT);
            LoadData();
            base.Preload();
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.IOUPENALTYSETUPD;
            //@@ModuleTitle = Lang.txtUpdIOU_Day_Rate;
            this.TitleName = Lang.txtUpdIOU_Day_Rate;
            base.Set_ViewModel();
        }



        public override void Run_SaveCommand() {
            if ((__isIndividual == true && UcAgentVM.wAgentCodeIn == null) || (__isIndividual == false && UcShareGrpVM.wAgentCodeIn == null) ||
               UcDateVM.wFmDate == null || UcDateVM.wToDate == null) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + ": " + Lang.global_txtAgent + ", " + Lang.txtIOUDate);
            } else {
                SaveData();
                base.Run_SaveCommand();
            }
        }

        #endregion

        #region private functions
        private void LoadData() {
            if (__isPageNew) {
                __isIndividual = true;
                IOUPenalty = new GetIOUPenaltySetListResult();
            } else {
                IOUPenalty = (GetIOUPenaltySetListResult)ParamIn.bData;
                __isIndividual = IOUPenalty.wType == 'I' ? true : false;
                __locationGrp = IOUPenalty.wCompLocationGrp;
            }
            if (__locationGrp == "") {
                VisSpLocationGrp = Visibility.Visible;
            }
            VisSpShareGroup = (__isIndividual == true) ? Visibility.Collapsed : Visibility.Visible;
            VisAgentVM = (__isIndividual == true) ? Visibility.Visible : Visibility.Collapsed;
            VisSpUpdateInfo = (__isIndividual == true) ? Visibility.Visible : Visibility.Collapsed;

            //UcDateVM.wFmDate = Convert.ToDateTime(LoginInfo.wYearMth.Substring(0, 4) + "/" +
            //LoginInfo.wYearMth.Substring(4, 2) + "/" + "01").AddDays(-1);
            UcDateVM.wFmDate = LoginInfo.wInputDate;
            UcDateVM.wToDate = DateTime.Now;
            if (IOUPenalty != null) {
                if (__isIndividual == false) {
                    // For Share Grp
                    UcShareGrpVM.wAgentCodeIn = IOUPenalty.wAgentCodeIn_Group;
                    if (IOUPenalty.wAgentCodeIn_Share != null && IOUPenalty.wAgentCodeIn_Share != "") {
                        UcShareVM.wAgentCodeIn = IOUPenalty.wAgentCodeIn_Share;
                    }

                } else {
                    // For Individual Agent
                    UcAgentVM.wAgentCodeIn = IOUPenalty.wAgentCodeIn;
                }
            }
        }

        private async void SaveData() {
            int? _compNo = LoginInfo.wCompNo;
            string _cageCodeIn = LoginInfo.wCageCodeIn;
            string _agentCodeIn_Group = "";
            string _agentCodeIn_Share = "";
            string _agentCodeIn = "";
            DateTime? _fromDate = UcDateVM.wFmDate;
            DateTime? _toDate = UcDateVM.wToDate;
            string _iouRefNo = wRefNo;
            string _agentCodeIn_Roll = "";
            int? _creditDay = 0;
            decimal? _penaltyRate = 0;
            string _penaltyType = penaltyType;

            if (__locationGrp == "") {
                __locationGrp = UcCompanyVM.SelectedLocation.wLocationGrp;
            }
            //
            if (__isIndividual == false) {
                _agentCodeIn_Group = UcShareGrpVM.wAgentCodeIn;
                if (UcShareVM.wAgentCodeIn != null) {
                    _agentCodeIn_Share = UcShareVM.wAgentCodeIn;
                }
            } else {
                _agentCodeIn = UcAgentVM.wAgentCodeIn;
                if (UcAgentRollVM.wAgentCodeIn != null) {
                    _agentCodeIn_Roll = UcAgentRollVM.wAgentCodeIn;
                }
                _creditDay = Convert.ToInt16(IOUPenalty.wCreditDay ?? 0);
                _penaltyRate = (decimal)(IOUPenalty.wPenaltyRate ?? 0);
            }
            UpdIOU_CreditDay_RateRt _rt = new UpdIOU_CreditDay_RateRt() {
                pCompNo = _compNo,
                pCageCodeIn = _cageCodeIn,
                pAgentCodeIn_Group = _agentCodeIn_Group,
                pAgentCodeIn_Share = _agentCodeIn_Share,
                pAgentCodeIn = _agentCodeIn,
                pFromDate = _fromDate,
                pToDate = _toDate,
                pIOURefNo = _iouRefNo ?? "",
                pConditionType = "NORMAL",
                pAgentCodeInRoll = _agentCodeIn_Roll,
                pCreditDay = _creditDay,
                pPenaltyRate = _penaltyRate ?? 0,
                pUpdby = base.UpdateUserRid ?? 0,
                pLocationGrp = __locationGrp,
                pType = _penaltyType,
                pCurrCode = UcCompanyVM.wCurrCode,
                pRollSource = wRollSource
            };
            string _u = await __repository.UpdIOU_CreditDay_Rate(_rt);
            if (_u == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u);
            }
        }
        #endregion
    }
}
