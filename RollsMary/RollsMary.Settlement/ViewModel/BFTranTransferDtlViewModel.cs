using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model.Messages;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Settlement.ViewModel {
    public class BFTranTransferDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BFTranTransferDtlViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository __repository;
        #endregion

        #region Constructor
        public BFTranTransferDtlViewModel(ISettlementRepository repository) {
            __repository = repository;

        }
        #endregion

        #region getter and setter
        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.wYearMthText = Lang.txtInputPeriod;
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                    //_UcDateVM.HasAllYearMthLst = true;
                }
                return _UcDateVM;
            }
        }

        private ObservableCollection<GetBFTranLstResult> _GetBFTranLst;
        public ObservableCollection<GetBFTranLstResult> GetBFTranLst {
            get { return _GetBFTranLst; }
            set { Set(() => GetBFTranLst, ref _GetBFTranLst, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowDropDownComp = false;
                    _UcCompanyVM.IsShowLocation = true;
                    _UcCompanyVM.IsShowCurrCode = true;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowCage = false;
                    _UcCompanyVM.PropertyChanged += _UcCompanyVM_PropertyChanged;
                }
                return _UcCompanyVM;
            }
        }

        private bool _IsNew;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); } }

        private bool _IsEdit;
        public bool IsEdit { get { return _IsEdit; } set { Set(() => IsEdit, ref _IsEdit, value); } }

        private GetBFTranTransfer_ByRowIDResult _DrinkBFTransferDtlResult;
        public GetBFTranTransfer_ByRowIDResult DrinkBFTransferDtlResult {
            get {
                if (_DrinkBFTransferDtlResult == null) {
                    _DrinkBFTransferDtlResult = new GetBFTranTransfer_ByRowIDResult();
                }
                _DrinkBFTransferDtlResult.PropertyChanged += _DrinkBFTransferDtlResult_PropertyChanged;
                return _DrinkBFTransferDtlResult;
            }
            set {
                Set(() => DrinkBFTransferDtlResult, ref _DrinkBFTransferDtlResult, value);
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcFromAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcFromAgentCodeVM {
            get {
                //Load when using control
                if (_UcFromAgentCodeVM == null) {
                    _UcFromAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    _UcFromAgentCodeVM.wAgentCodeText = Lang.txtAgentCodeFrom;
                    //_UcFromAgentCodeVM.IsShowAgentRemark = false;
                    _UcFromAgentCodeVM.PropertyChanged += _UcFromAgentCodeVM_PropertyChanged;

                }
                return _UcFromAgentCodeVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcToAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcToAgentCodeVM {
            get {
                //Load when using control
                if (_UcToAgentCodeVM == null) {
                    _UcToAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    _UcToAgentCodeVM.wAgentCodeText = Lang.txtAgentCodeTo;
                    //_UcToAgentCodeVM.IsShowAgentRemark = false;
                }
                return _UcToAgentCodeVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAmountViewModel _UcAmountVM;
        public RollsMary.Base.ViewModel.UserControls.UcAmountViewModel UcAmountVM {
            get {
                //Load when using control
                if (_UcAmountVM == null) {
                    _UcAmountVM = new RollsMary.Base.ViewModel.UserControls.UcAmountViewModel();
                    _UcAmountVM.IsTenk = false;
                    _UcAmountVM.IsEnabledwCurrCode = false;
                    _UcAmountVM.IsReadOnlywFxRate = true;
                    _UcAmountVM.wTxtAmount = Lang.txtPoint;
                    _UcAmountVM.VisCurrCode = Visibility.Collapsed;
                    _UcAmountVM.PropertyChanged += _UcAmountVM_PropertyChanged;
                }
                return _UcAmountVM;
            }
        }

        #endregion getter and setter

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BFTRANTRANSFERDTL;
            SetDtlTitleName(Lang.typeBFTRANTRANSFERDTL_Core);

            base.Set_ViewModel();

        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (DrinkBFTransferDtlResult == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgPlsEditInfo);
                return false;
            }
            if (DrinkBFTransferDtlResult.wRemark == "" || String.IsNullOrWhiteSpace(UcFromAgentCodeVM.wAgentCodeIn)
                || String.IsNullOrWhiteSpace(UcToAgentCodeVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            }

            if ((UcAmountVM.wAmount == 0)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
                return false;
            }

            if (!CheckAmount()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override bool Before_DelCommand() {
            return base.Before_DelCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        #endregion public function

        #region private function
        private async void DeleteData() {
            PreSet();
            var _rtn = await __repository.SetProcessBFTranTransfer(new List<GetBFTranTransfer_ByRowIDResult>() { DrinkBFTransferDtlResult }, 'D');
            if (SysInfo.IsOK(_rtn.msg)) {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private async void SaveData() {
            char _pActionType = ' ';

            if (IsNew) {
                _pActionType = 'I';
            } else if (IsEdit) {
                _pActionType = 'U';
            }

            PreSet();

            var rp = await __repository.SetProcessBFTranTransfer(new List<GetBFTranTransfer_ByRowIDResult>() { DrinkBFTransferDtlResult }, _pActionType);

            if (SysInfo.IsOK(rp.msg)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + rp.msg);
            }


        }

        /// <summary>
        /// 设置部分控件启用
        /// </summary>
        /// <param name="IsEnabled"></param>
        private void IsUcEnabled(bool IsEnabled) {
            UcFromAgentCodeVM.wIsEnabled = IsEnabled;
            UcToAgentCodeVM.wIsEnabled = IsEnabled;
            UcCompanyVM.wIsEnabled = IsEnabled;
            UcDateVM.wIsEnabled = IsEnabled;
            UcAmountVM.IsReadOnlywAmount = !IsEnabled;
        }

        private void _DrinkBFTransferDtlResult_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (DrinkBFTransferDtlResult != null) {
                switch (e.PropertyName) {
                    case "wPointType":
                    case "wIsShare":
                        LoadBFTranData();
                        break;
                    default:
                        break;
                }
            }
        }

        private void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (DrinkBFTransferDtlResult != null && UcFromAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wYear":
                    case "wMonth":
                        LoadBFTranData();
                        break;
                    default:
                        break;
                }
            }
        }

        private void LoadData() {
            var param = ((EditDrinkBFTransferMessage)ParamIn);
            IsNew = (param.bActionType == ActionType.INSERT);
            IsEdit = (param.bActionType == ActionType.EDIT);

            if (IsNew) {
                LoadNewData(); // Add new point and new return point
                Set_CommandEnable(CommandLst.DelCommand, false);
            } else if (IsEdit) {
                _UcToAgentCodeVM.IsShowAgentRemark = false;
                DrinkBFTransferDtlResult = param.pData;
                LoadEditData();
            }

        }

        private void LoadNewData() {
            IsUcEnabled(true);

            UcCompanyVM.wLocation = LoginInfo.wLocation;

            UcFromAgentCodeVM.wAgentCode = "";
            UcFromAgentCodeVM.AgentData = null;
            UcFromAgentCodeVM.wAgentCName = "";

            UcToAgentCodeVM.wAgentCode = "";
            UcToAgentCodeVM.AgentData = null;
            UcToAgentCodeVM.wAgentCName = "";

            DrinkBFTransferDtlResult = new GetBFTranTransfer_ByRowIDResult() {

                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth),
                wToAgentCodeIn = "",
                wFrAgentCodeIn = "",
                wCurrCode = LoginInfo.wCurrCode,
                wTotalAmt = 0,
                wRemark = "",
                wIsShare = true,
                wPointType = "NORMAL"
            };
        }

        private void LoadEditData() {
            //Company 
            UcCompanyVM.wLocation = DrinkBFTransferDtlResult.wLocation;
            UcCompanyVM.wCurrCode = DrinkBFTransferDtlResult.wCurrCode;
            UcCompanyVM.wIsEnabled = false;
            //Agent 
            UcFromAgentCodeVM.Reset();
            UcFromAgentCodeVM.wAgentCodeIn = DrinkBFTransferDtlResult.wFrAgentCodeIn;
            UcToAgentCodeVM.Reset();
            UcToAgentCodeVM.wAgentCodeIn = DrinkBFTransferDtlResult.wToAgentCodeIn;
            //YearMth
            UcDateVM.wYear = (!string.IsNullOrEmpty(DrinkBFTransferDtlResult.wYearMth)) ? DrinkBFTransferDtlResult.wYearMth.Substring(0, 4) : "";
            UcDateVM.wMonth = (!string.IsNullOrEmpty(DrinkBFTransferDtlResult.wYearMth)) ? DrinkBFTransferDtlResult.wYearMth.Substring(4, 2) : "";

            UcAmountVM.wAmount = (decimal)DrinkBFTransferDtlResult.wTotalAmt;

            IsUcEnabled(false);
        }

        private void _UcCompanyVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (DrinkBFTransferDtlResult != null) {
                LoadBFTranData();
            }
        }

        private void _UcFromAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            var obj = (UcAgentViewModel)sender;
            if (e.PropertyName == "wAgentCodeIn" && DrinkBFTransferDtlResult != null && obj.AgentData != null) {
                LoadBFTranData();
            }
        }

        /// <summary>
        /// 判断输入的搬积分是否大于总余数
        /// </summary>
        private bool CheckAmount() {

            if (GetBFTranLst == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnTotalAmt);
                return false;
            }

            decimal? _total = 0;
            decimal? _amount = UcAmountVM.wAmount;

            _total = GetBFTranLst.Sum(s => s.wOutstandingBFPointAmt);
            //如果总积分数大于要搬的积分数
            if (_total >= _amount) {
                return true;
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnTotalAmt);
                return false;
            }
        }

        private void _UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAmount" && GetBFTranLst != null) {
                CheckAmount();
            }
        }

        private void PreSet() {
            if (IsNew) {

                DrinkBFTransferDtlResult.wFrAgentCodeIn = UcFromAgentCodeVM.wAgentCodeIn;
                DrinkBFTransferDtlResult.wToAgentCodeIn = UcToAgentCodeVM.wAgentCodeIn;

                DrinkBFTransferDtlResult.wLocation = UcCompanyVM.wLocation != null ? UcCompanyVM.wLocation : LoginInfo.wLocation;
                DrinkBFTransferDtlResult.wLocationGrp = UcCompanyVM.SelectedLocation != null ? UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp;
                DrinkBFTransferDtlResult.wCurrCode = UcCompanyVM.wCurrCode;

                DrinkBFTransferDtlResult.wYearMth = UcDateVM.wYearMth;

                DrinkBFTransferDtlResult.wTotalAmt = UcAmountVM.wAmount;
                DrinkBFTransferDtlResult.wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth);

            }
            DrinkBFTransferDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
        }

        private async void LoadBFTranData() {
            if (UcFromAgentCodeVM.AgentData != null) {
                GetBFTranLstRt _rt = new GetBFTranLstRt();
                _rt.pAgentCodeIn = UcFromAgentCodeVM.AgentData.wAgentCodeIn;
                _rt.pCompLocation = UcCompanyVM.wLocation != null ? UcCompanyVM.wLocation : LoginInfo.wLocation;
                _rt.pCompLocationGrp = UcCompanyVM.SelectedLocation != null ? UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp;
                _rt.pCurrCode = UcCompanyVM.wCurrCode;
                _rt.pIsShare = (bool)DrinkBFTransferDtlResult.wIsShare;
                _rt.pPointType = DrinkBFTransferDtlResult.wPointType;
                _rt.pYearMth = UcDateVM.wYearMth;

                GetBFTranLstRp _rp = await __repository.GetBFTranLst(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetBFTranLst = new ObservableCollection<GetBFTranLstResult>(_rp.wLst);
                    } else {
                        if (GetBFTranLst != null) {
                            GetBFTranLst.Clear();
                        }
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                //IswAmount();
            }
        }
        #endregion
    }
}
