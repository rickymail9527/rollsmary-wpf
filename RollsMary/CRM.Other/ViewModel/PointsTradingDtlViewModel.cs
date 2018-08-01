using CRM.Other.OtherService;
using CRM.Other.Service;
using CRM.Other.View;
using CRM.Share.ShareService;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Other.ViewModel {

    /// <summary>
    /// CRM > 其他 > 積分買賣記錄
    /// </summary>
    public class PointsTradingDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (__ucAgentVM != null) {
                __ucAgentVM.Reset();
                __ucAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PointsTradingDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IOtherRepository __repository;
        private bool __isFirstLoad = true;
        #endregion private properties

        public PointsTradingDtlViewModel(IOtherRepository pRepository) {
            __repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POINTSTRADINGDTL;
            ModuleTitle = "POINTSTRADINGDTL";
            TitleName = Lang.typePOINTSTRADINGDTL_Core;
            base.Set_ViewModel();
        }

        private bool __isHighPriority;
        public bool IsHighPriority {
            get { return __isHighPriority; }
            set { Set(() => IsHighPriority, ref __isHighPriority, value); }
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

        private ObservableCollection<GetComplaintUserLstResult> __complaintUserLst;
        public ObservableCollection<GetComplaintUserLstResult> ComplaintUserLst {
            get { return __complaintUserLst; }
            set { Set(() => ComplaintUserLst, ref __complaintUserLst, value); }
        }

        private ObservableCollection<Option> __tradingStatusLst;
        public ObservableCollection<Option> TradingStatusLst {
            get { return this.__tradingStatusLst; }
            set { Set(() => TradingStatusLst, ref __tradingStatusLst, value); }
        }

        private string __selectedTradingStatus;
        public string SelectedTradingStatus {
            get { return this.__selectedTradingStatus; }
            set { Set(() => SelectedTradingStatus, ref __selectedTradingStatus, value); }
        }

        private ObservableCollection<Option> __pointsTypeLst;
        public ObservableCollection<Option> PointsTypeLst {
            get { return this.__pointsTypeLst; }
            set { Set(() => PointsTypeLst, ref __pointsTypeLst, value); }
        }
        private string __selectedPointsType;
        public string SelectedPointsType {
            get { return this.__selectedPointsType; }
            set { Set(() => SelectedPointsType, ref __selectedPointsType, value); }
        }

        private ObservableCollection<Option> __tradingTypeLst;
        public ObservableCollection<Option> TradingTypeLst {
            get { return this.__tradingTypeLst; }
            set { Set(() => TradingTypeLst, ref __tradingTypeLst, value); }
        }
        private string __selectedTradingType;
        public string SelectedTradingType {
            get { return this.__selectedTradingType; }
            set { Set(() => SelectedTradingType, ref __selectedTradingType, value); }
        }


        private long __pointsTradingRid;
        public long PointsTradingRid {
            get { return this.__pointsTradingRid; }
            set { Set(() => PointsTradingRid, ref __pointsTradingRid, value); }
        }

        private Visibility __isVisEditMode;
        public Visibility IsVisEditMode {
            get { return __isVisEditMode; }
            set { Set(() => IsVisEditMode, ref __isVisEditMode, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }
        private bool __isEnable_Agent;
        public bool IsEnable_Agent {
            get { return __isEnable_Agent; }
            set { Set(() => IsEnable_Agent, ref __isEnable_Agent, value); }
        }

        private GetPointsTradingResult __pointsTradingResult;
        public GetPointsTradingResult PointsTradingResult {
            get { return __pointsTradingResult; }
            set {
                if (Set(() => PointsTradingResult, ref __pointsTradingResult, value)) {
                    if (PointsTradingResult?.wTargetAmt == null || PointsTradingResult?.wAmtDone == null) {
                        PointsTradingResult.wOutstandAmt = 0;
                    } else {
                        PointsTradingResult.wOutstandAmt = PointsTradingResult.wTargetAmt - PointsTradingResult.wAmtDone;
                    }
                }

                if (__pointsTradingResult != null)
                    __pointsTradingResult.PropertyChanged += __pointsTradingResult_PropertyChanged;
            }
        }

        private void __pointsTradingResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wTargetAmt" && !this.__isFirstLoad) {
                if (PointsTradingResult?.wTargetAmt == null || PointsTradingResult?.wAmtDone == null) {
                    PointsTradingResult.wOutstandAmt = 0;
                } else {
                    PointsTradingResult.wOutstandAmt = PointsTradingResult.wTargetAmt - PointsTradingResult.wAmtDone;
                }
            }

        }

        private ObservableCollection<GetPointsTradingLstResult> __pointsTradingLst;
        public ObservableCollection<GetPointsTradingLstResult> PointsTradingLst {
            get { return __pointsTradingLst; }
            set { Set(() => PointsTradingLst, ref __pointsTradingLst, value); }
        }

        private ObservableCollection<GetPointsTradingRemarksLstResult> __pointsTradingRemarksLst;
        public ObservableCollection<GetPointsTradingRemarksLstResult> PointsTradingRemarksLst {
            get { return __pointsTradingRemarksLst; }
            set { Set(() => PointsTradingRemarksLst, ref __pointsTradingRemarksLst, value); }
        }

        private ObservableCollection<GetPointsTradingHistoryLstResult> __pointsTradingHistoryLst;
        public ObservableCollection<GetPointsTradingHistoryLstResult> PointsTradingHistoryLst {
            get { return __pointsTradingHistoryLst; }
            set { Set(() => PointsTradingHistoryLst, ref __pointsTradingHistoryLst, value); }
        }


        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (__ucAgentVM == null) {
                    __ucAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.IncludeTerminate = "I";
                }
                return __ucAgentVM;
            }
        }

        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }

        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                return __ucTaskSheetLstViewModel ?? (__ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel());
            }
        }

        private ICommand __newTradingRemarksCmd;
        public ICommand NewTradingRemarksCmd {
            get {
                if (__newTradingRemarksCmd == null) {
                    __newTradingRemarksCmd = new RelayCommand(() => NewTradingRemarksDtl());
                }
                return __newTradingRemarksCmd;
            }
        }

        private async void NewTradingRemarksDtl() {
            ModelBase _param = new ModelBase() { bData = new PointsTradingRemarksDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "TradingRemarksDetail";
            _param.bData = PointsTradingResult;
            _param.bRowID = PointsTradingRid;
            CreatePopup(typeof(PointsTradingRemarksDtlView), "", _param, true, ActionType.INSERT);

            this.IsBusy = true;
            await this.LoadData(PointsTradingRid);
            this.IsBusy = false;
        }

        private ICommand __newTradingHistoryCmd;
        public ICommand NewTradingHistoryCmd {
            get {
                if (__newTradingHistoryCmd == null) {
                    __newTradingHistoryCmd = new RelayCommand(() => NewTradingHistoryDtl());
                }
                return __newTradingHistoryCmd;
            }
        }

        private async void NewTradingHistoryDtl() {
            ModelBase _param = new ModelBase() { bData = new PointsTradingHistoryDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "TradingHistoryDetail";
            _param.bData = PointsTradingResult;
            _param.bRowID = PointsTradingRid;
            CreatePopup(typeof(PointsTradingHistoryDtlView), "", _param, true, ActionType.INSERT);

            this.IsBusy = true;
            await this.LoadData(PointsTradingRid);
            this.IsBusy = false;
        }

        private GetPointsTradingHistoryLstResult __pointsTradingHistoryLstResult;
        public GetPointsTradingHistoryLstResult PointsTradingHistoryLstResult {
            get { return __pointsTradingHistoryLstResult; }
            set { Set(() => PointsTradingHistoryLstResult, ref __pointsTradingHistoryLstResult, value); }
        }

        private ICommand __editRemarksCmd;
        public ICommand EditRemarksCmd {
            get {
                if (__editRemarksCmd == null) {
                    __editRemarksCmd = new RelayCommand<object>((param) => EditRemarksDtl(param));
                }
                return __editRemarksCmd;
            }
        }

        private async void EditRemarksDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new PointsTradingRemarksDtlView(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = ((GetPointsTradingRemarksLstResult)pRecord).RowID;
            _param.bPageActionType = "EditPointsTradingRemarksDetail";
            _param.bData = (GetPointsTradingRemarksLstResult)pRecord;
            CreatePopup(typeof(PointsTradingRemarksDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            var _rp = await Task.Factory.StartNew(() => LoadPointsTradingRemarksLst(PointsTradingResult.RowID));
            this.LoadPointsTradingRemarksLstCallback(_rp);
            this.IsBusy = false;
        }

        private ICommand __editHistoryCmd;
        public ICommand EditHistoryCmd {
            get {
                if (__editHistoryCmd == null) {
                    __editHistoryCmd = new RelayCommand<object>((param) => EditHistoryDtl(param));
                }
                return __editHistoryCmd;
            }
        }

        private async void EditHistoryDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new PointsTradingHistoryDtlView(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = ((GetPointsTradingHistoryLstResult)pRecord).RowID;
            _param.bPageActionType = "EditPointsTradingHistoryDetail";
            _param.bData = (GetPointsTradingHistoryLstResult)pRecord;
            CreatePopup(typeof(PointsTradingHistoryDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData(PointsTradingRid);
            this.IsBusy = false;
        }

        private ICommand __delHistoryCommand;
        public ICommand DelHistoryCommand {
            get {
                if (__delHistoryCommand == null) {
                    __delHistoryCommand = new RelayCommand<object>((param) => DelHistoryDtl(param));
                }
                return __delHistoryCommand;
            }
        }

        private async void DelHistoryDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new PointsTradingHistoryDtlView(), bActionType = ActionType.DELETE, bFunctionCd = FunctionCd };
            _param.bRowID = ((GetPointsTradingHistoryLstResult)pRecord).RowID;
            _param.bPageActionType = "EditPointsTradingHistoryDetail";
            _param.bData = (GetPointsTradingHistoryLstResult)pRecord;
            CreatePopup(typeof(PointsTradingHistoryDtlView), "", _param, true, ActionType.DELETE);

            this.IsBusy = true;
            await this.LoadData(PointsTradingRid);
            this.IsBusy = false;
        }

        // preload完data，設置窗口居中
        private bool __isWindowCenterScreen;
        public bool IsWindowCenterScreen {
            get { return __isWindowCenterScreen; }
            set { Set(() => IsWindowCenterScreen, ref __isWindowCenterScreen, value); }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        public async void OnLoaded() {

            this.IsBusy = true;

            IsVisEditMode = Visibility.Collapsed;
            IsHighPriority = false;
            IsEnable = true;
            IsEnable_Agent = true;
            UcAgentVM.wIsEnabled = true;
            this.__isFirstLoad = true;
            PointsTradingResult = new GetPointsTradingResult();

            await this.LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    bool hasError = await this.LoadData(ParamIn.bRowID);
                    if (hasError) {
                        base.PopupClose();
                        return;
                    }
                } else {
                    PointsTradingResult.wTradingStatus = "INPROGRESS";
                }
            } else {
                if ((ParamIn.bData as GetPointsTradingLstResult) != null) {
                    PointsTradingRid = (ParamIn.bData as GetPointsTradingLstResult).RowID;
                }
                PointsTradingResult.wRequestDt = DateTime.UtcNow.AddHours(8);
                PointsTradingResult.wTargetExpiryDate = DateTime.UtcNow.AddHours(8);
                PointsTradingResult.wStatus = 'A';
                SelectedPointsType = "SHARE";
                SelectedTradingType = "BUY";
                SelectedTradingStatus = "INPROGRESS";
            }

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                UcUserVM.SetUsrData(LoginInfo.wUserRid ?? 0);
            }

            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            this.__isFirstLoad = false;
            this.IsBusy = false;

            base.Preload();

            // preload完data，設置窗口居中
            this.IsWindowCenterScreen = true;
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _tradingStatusLst = null;
                ObservableCollection<Option> _pointsTypeLst = null;
                ObservableCollection<Option> _tradingTypeLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _tradingStatusLst = this.LoadTradingStatus(),
                        () => _pointsTypeLst = this.LoadPointsType(),
                        () => _tradingTypeLst = this.LoadTradingType());
                });

                TradingStatusLst = _tradingStatusLst;
                PointsTypeLst = _pointsTypeLst;
                TradingTypeLst = _tradingTypeLst;

            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private async Task<bool> LoadData(long pRowID) {
            bool hasError = false;
            if (pRowID > 0) {
                GetPointsTradingRp _getPointsTradingRp = null;
                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _getPointsTradingRp = this.LoadPointsTrading(pRowID));
                });
                hasError = this.LoadPointsTradingCallback(_getPointsTradingRp);
                if (!hasError) {
                    await this.LoadRelatedData(PointsTradingRid);
                }
            } else {
                hasError = true;
                ShowMessage(DialogType.Error, string.Format(Lang.txtMsgNoRecord, pRowID));
            }
            return hasError;
        }

        private async Task LoadRelatedData(long pRowID) {
            GetPointsTradingRemarksLstRp _remarkLstRp = null;
            GetPointsTradingHistoryLstRp _historyLstRp = null;
            await Task.Factory.StartNew(() => {
                Parallel.Invoke(
                    () => _remarkLstRp = this.LoadPointsTradingRemarksLst(pRowID),
                    () => _historyLstRp = this.LoadPointsTradingHistoryLst(pRowID));
            });

            this.LoadPointsTradingRemarksLstCallback(_remarkLstRp);
            this.LoadPointsTradingHistoryLstCallback(_historyLstRp);

        }

        private GetPointsTradingRp LoadPointsTrading(long pRowID) {
            GetPointsTradingRt _rt = new GetPointsTradingRt() {
                pRowID = pRowID,
                pLangCd = LoginInfo.wUsrSysLang,
                pStatus = 'A',
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetPointsTrading(_rt);
        }

        private bool LoadPointsTradingCallback(GetPointsTradingRp _rp) {
            bool hasError = true;
            try {
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        GetPointsTradingResult[] _lst = _rp.wLst;
                        PointsTradingResult = _lst.FirstOrDefault();
                        PointsTradingRid = _lst.FirstOrDefault().RowID;
                        IsVisEditMode = Visibility.Visible;
                        UcAgentVM.IsShowAgentRemark = false;
                        UcAgentVM.isVisbrdShareInt = Visibility.Collapsed;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = PointsTradingResult.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        UcUserVM.SetUsrData(PointsTradingResult.wFollowStaffRid);
                        SelectedPointsType = PointsTradingResult.wPointsType;
                        SelectedTradingType = PointsTradingResult.wTradingType;
                        SelectedTradingStatus = PointsTradingResult.wTradingStatus;
                    } else {
                        if (PointsTradingLst != null)
                            PointsTradingLst.Clear();
                    }
                    hasError = false;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return hasError;
        }

        private GetPointsTradingRemarksLstRp LoadPointsTradingRemarksLst(long pRid) {
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if ((pRid > 0)) {
                    GetPointsTradingRemarksLstRt _rt = new GetPointsTradingRemarksLstRt() {
                        pPointsTradingRid = pRid,
                        pLangCd = LoginInfo.wUsrSysLang,
                        pStatus = 'A',
                        pPageSize = 99999,
                        pPageNum = 1,
                        bIp = LoginInfo.wCurrentIp
                    };
                    return __repository.GetPointsTradingRemarksLst(_rt);
                }
            }
            return null;
        }

        private void LoadPointsTradingRemarksLstCallback(GetPointsTradingRemarksLstRp _rp) {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if (_rp?.msg == "OK") {
                        if (_rp.wLst?.Length > 0) {
                            GetPointsTradingRemarksLstResult[] _lst = _rp.wLst;
                            PointsTradingRemarksLst = new ObservableCollection<GetPointsTradingRemarksLstResult>(_lst);
                        } else {
                            if (PointsTradingRemarksLst != null)
                                PointsTradingRemarksLst.Clear();

                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private GetPointsTradingHistoryLstRp LoadPointsTradingHistoryLst(long pRid) {
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if ((pRid > 0)) {
                    GetPointsTradingHistoryLstRt _rt = new GetPointsTradingHistoryLstRt() {
                        pPointsTradingRid = pRid,
                        pLangCd = LoginInfo.wUsrSysLang,
                        pStatus = ' ',
                        pPageSize = int.MaxValue,
                        pPageNum = 1,
                        bIp = LoginInfo.wCurrentIp
                    };
                    return __repository.GetPointsTradingHistoryLst(_rt);
                }
            }
            return null;
        }

        private void LoadPointsTradingHistoryLstCallback(GetPointsTradingHistoryLstRp _rp) {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if (_rp?.msg == "OK") {
                        if (_rp.wLst.Length > 0) {
                            GetPointsTradingHistoryLstResult[] _lst = _rp.wLst;
                            _rp.wLst.Foreach(item => item.isEnabelDel = item.wStatus == 'T' ? false : true);
                            PointsTradingHistoryLst = new ObservableCollection<GetPointsTradingHistoryLstResult>(_lst);
                        } else {
                            if (PointsTradingHistoryLst != null)
                                PointsTradingHistoryLst.Clear();

                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mAgent)));
                return false;
            } else if (PointsTradingResult.wTargetDiscountRatio > 100) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgOverMaxValue, string.Concat(Lang.wTargetDiscount), "100"));
                return false;
            } else if (PointsTradingResult.wTargetDiscountRatio < 0) {
                ShowMessage(DialogType.Caution, Lang.wTargetDiscount + " - " + Lang.msgNotAllowLessThanZero);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            try {
                bool isNoError = await SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                    } else {
                        Run_CloseCommand();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private async Task<bool> SaveResults() {
            try {
                PointsTradingResult.RowID = PointsTradingRid;
                PointsTradingResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                PointsTradingResult.wPointsType = SelectedPointsType;
                PointsTradingResult.wTradingType = SelectedTradingType;
                PointsTradingResult.wFollowStaffRid = UcUserVM.wUsrRid ?? 0;
                if (ParamIn.bActionType == ActionType.INSERT) {
                    PointsTradingResult.wCrtBy = base.UpdateUserRid ?? 0;
                }

                PointsTradingResult.wUpdBy = base.UpdateUserRid ?? 0;
                PointsTradingResult.wTradingStatus = SelectedTradingStatus;


                SetPointsTradingRt _rt = new SetPointsTradingRt();
                GetPointsTradingResult[] _lst = new GetPointsTradingResult[1];
                _lst[0] = PointsTradingResult;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetPointsTradingRp _rp = __repository.SetPointsTrading(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PointsTradingResult.RowID = _rp.wLst.FirstOrDefault().RowID;

                        if (ParamIn.bActionType == ActionType.INSERT) {

                            this.IsBusy = true;
                            await this.LoadData(_rp.wLst.FirstOrDefault().RowID);
                            this.IsBusy = false;

                        }
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        private ObservableCollection<Option> LoadTradingStatus() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_STATUS"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }

        private ObservableCollection<Option> LoadPointsType() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TYPE"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
            }
            return sList;
        }

        private ObservableCollection<Option> LoadTradingType() {
            ObservableCollection<Option> sList = new ObservableCollection<Option>();
            if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_TYPE"))
                    sList.Add(new Option { Title = result.wTitle, Key = result.wCode });
            }
            return sList;
        }

    }

}
