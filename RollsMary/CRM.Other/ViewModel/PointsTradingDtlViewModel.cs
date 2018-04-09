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
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Other.ViewModel {

    /// <summary>
    /// CRM > 其他 > 積分買賣記錄
    /// </summary>
    public class PointsTradingDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PointsTradingDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IOtherRepository _repository;
        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        private bool __isFirstLoad = true;
        #endregion private properties
        public PointsTradingDtlViewModel(IOtherRepository pRepository) {
            _repository = pRepository;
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
            set {
                Set(() => IsHighPriority, ref __isHighPriority, value);
                RaisePropertyChanged("IsHighPriority");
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
        //private ObservableCollection<Option> __CrtByLst;
        //public ObservableCollection<Option> CrtByLst {
        //    get { return this.__CrtByLst; }
        //    set {
        //        Set(() => CrtByLst, ref __CrtByLst, value);
        //        RaisePropertyChanged("CrtByLst");
        //    }
        //}
        //private long _SelectedCrtBy;
        //public long SelectedCrtBy {
        //    get { return this._SelectedCrtBy; }
        //    set {
        //        Set(() => SelectedCrtBy, ref _SelectedCrtBy, value);
        //    }
        //}

        private ObservableCollection<GetComplaintUserLstResult> __ComplaintUserLstData;
        public ObservableCollection<GetComplaintUserLstResult> ComplaintUserLstData {
            get { return __ComplaintUserLstData; }
            set { Set(() => ComplaintUserLstData, ref __ComplaintUserLstData, value); }
        }

        private ObservableCollection<Option> __TradingStatusLst;
        public ObservableCollection<Option> TradingStatusLst {
            get { return this.__TradingStatusLst; }
            set {
                Set(() => TradingStatusLst, ref __TradingStatusLst, value);
                RaisePropertyChanged("TradingStatusLst");
            }
        }

        private string _SelectedTradingStatus;
        public string SelectedTradingStatus {
            get { return this._SelectedTradingStatus; }
            set {
                Set(() => SelectedTradingStatus, ref _SelectedTradingStatus, value);
            }
        }

        private ObservableCollection<Option> __PointsTypeLst;
        public ObservableCollection<Option> PointsTypeLst {
            get { return this.__PointsTypeLst; }
            set {
                Set(() => PointsTypeLst, ref __PointsTypeLst, value);
                RaisePropertyChanged("PointsTypeLst");
            }
        }
        private string _SelectedPointsType;
        public string SelectedPointsType {
            get { return this._SelectedPointsType; }
            set {
                Set(() => SelectedPointsType, ref _SelectedPointsType, value);
            }
        }

        private ObservableCollection<Option> __TradingTypeLst;
        public ObservableCollection<Option> TradingTypeLst {
            get { return this.__TradingTypeLst; }
            set {
                Set(() => TradingTypeLst, ref __TradingTypeLst, value);
                RaisePropertyChanged("TradingTypeLst");
            }
        }
        private string _SelectedTradingType;
        public string SelectedTradingType {
            get { return this._SelectedTradingType; }
            set {
                Set(() => SelectedTradingType, ref _SelectedTradingType, value);
            }
        }


        private long _PointsTradingRid;
        public long PointsTradingRid {
            get { return this._PointsTradingRid; }
            set {
                Set(() => PointsTradingRid, ref _PointsTradingRid, value);

            }
        }

        private Visibility __isVisEditMode;
        public Visibility IsVisEditMode {
            get { return __isVisEditMode; }
            set {
                Set(() => IsVisEditMode, ref __isVisEditMode, value);
                RaisePropertyChanged("IsVisEditMode");
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
                RaisePropertyChanged("IsEnable");
            }
        }
        private bool __IsEnable_Agent;
        public bool IsEnable_Agent {
            get { return __IsEnable_Agent; }
            set {
                Set(() => IsEnable_Agent, ref __IsEnable_Agent, value);
                RaisePropertyChanged("IsEnable_Agent");
            }
        }

        private GetPointsTradingResult __PointsTradingResultData;
        public GetPointsTradingResult PointsTradingResultData {
            get { return __PointsTradingResultData; }
            set {
                if (Set(() => PointsTradingResultData, ref __PointsTradingResultData, value)) {
                    if (PointsTradingResultData?.wTargetAmt == null || PointsTradingResultData?.wAmtDone == null) {
                        PointsTradingResultData.wOutstandAmt = 0;
                    } else {
                        PointsTradingResultData.wOutstandAmt = PointsTradingResultData.wTargetAmt - PointsTradingResultData.wAmtDone;
                    }
                }

                if (__PointsTradingResultData != null)
                    __PointsTradingResultData.PropertyChanged += __PointsTradingResultData_PropertyChanged;
            }
        }

        private void __PointsTradingResultData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wTargetAmt" && !this.__isFirstLoad) {
                if (PointsTradingResultData?.wTargetAmt == null || PointsTradingResultData?.wAmtDone == null) {
                    PointsTradingResultData.wOutstandAmt = 0;
                } else {
                    PointsTradingResultData.wOutstandAmt = PointsTradingResultData.wTargetAmt - PointsTradingResultData.wAmtDone;
                }
            }

        }

        private ObservableCollection<GetPointsTradingLstResult> __PointsTradingLstData;
        public ObservableCollection<GetPointsTradingLstResult> PointsTradingLstData {
            get { return __PointsTradingLstData; }
            set { Set(() => PointsTradingLstData, ref __PointsTradingLstData, value); }
        }

        private ObservableCollection<GetPointsTradingRemarksLstResult> __PointsTradingRemarksLstData;
        public ObservableCollection<GetPointsTradingRemarksLstResult> PointsTradingRemarksLstData {
            get { return __PointsTradingRemarksLstData; }
            set { Set(() => PointsTradingRemarksLstData, ref __PointsTradingRemarksLstData, value); }
        }

        private ObservableCollection<GetPointsTradingHistoryLstResult> __PointsTradingHistoryLstData;
        public ObservableCollection<GetPointsTradingHistoryLstResult> PointsTradingHistoryLstData {
            get { return __PointsTradingHistoryLstData; }
            set { Set(() => PointsTradingHistoryLstData, ref __PointsTradingHistoryLstData, value); }
        }


        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                }
                return _UcAgentVM;
            }
        }

        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }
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

        private void NewTradingRemarksDtl() {
            ModelBase _param = new ModelBase() { bData = new PointsTradingRemarksDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "TradingRemarksDetail";
            _param.bData = PointsTradingResultData;
            _param.bRowID = PointsTradingRid;
            CreatePopup(typeof(PointsTradingRemarksDtlView), "", _param, true, ActionType.INSERT);
            LoadPointsTrading(PointsTradingResultData.RowID);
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

        private void NewTradingHistoryDtl() {
            ModelBase _param = new ModelBase() { bData = new PointsTradingHistoryDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "TradingHistoryDetail";
            _param.bData = PointsTradingResultData;
            _param.bRowID = PointsTradingRid;
            CreatePopup(typeof(PointsTradingHistoryDtlView), "", _param, true, ActionType.INSERT);
            LoadPointsTrading(PointsTradingRid);
        }

        private GetPointsTradingHistoryLstResult _PointsTradingHistoryLstResult;
        public GetPointsTradingHistoryLstResult PointsTradingHistoryLstResult {
            get {
                return _PointsTradingHistoryLstResult;
            }
            set {
                Set(() => PointsTradingHistoryLstResult, ref _PointsTradingHistoryLstResult, value);
            }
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

        private void EditRemarksDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new PointsTradingRemarksDtlView(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = ((GetPointsTradingRemarksLstResult)pRecord).RowID;
            _param.bPageActionType = "EditPointsTradingRemarksDetail";
            _param.bData = (GetPointsTradingRemarksLstResult)pRecord;
            CreatePopup(typeof(PointsTradingRemarksDtlView), "", _param, true, ActionType.UPDATE);
            LoadPointsTradingRemarksLstData(PointsTradingResultData.RowID);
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

        private void EditHistoryDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new PointsTradingHistoryDtlView(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = ((GetPointsTradingHistoryLstResult)pRecord).RowID;
            _param.bPageActionType = "EditPointsTradingHistoryDetail";
            _param.bData = (GetPointsTradingHistoryLstResult)pRecord;
            CreatePopup(typeof(PointsTradingHistoryDtlView), "", _param, true, ActionType.UPDATE);
            LoadPointsTrading(PointsTradingRid);
            LoadPointsTradingHistoryLstData(PointsTradingResultData.RowID);
        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsVisEditMode = Visibility.Collapsed;
            IsHighPriority = false;
            IsEnable = true;
            IsEnable_Agent = true;
            UcAgentVM.wIsEnabled = true;
            this.__isFirstLoad = true;
            PointsTradingResultData = new GetPointsTradingResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadPointsTrading(ParamIn.bRowID);
                } else {
                    PointsTradingResultData.wTradingStatus = "INPROGRESS";
                }
            } else {
                if ((ParamIn.bData as GetPointsTradingLstResult) != null) {
                    PointsTradingRid = (ParamIn.bData as GetPointsTradingLstResult).RowID;
                }
                //PointsTradingResultData.wTradingStatus = "INPROGRESS";
                // SelectedReceivedDeptCd = LoginInfo.wDept;
                // SelectedReceivedBy =(long)LoginInfo.wUserRid;
                PointsTradingResultData.wRequestDt = DateTime.UtcNow.AddHours(8);
                PointsTradingResultData.wTargetExpiryDate = DateTime.UtcNow.AddHours(8);
                PointsTradingResultData.wStatus = 'A';
                SelectedPointsType = "SHARE";
                SelectedTradingType = "BUY";
                SelectedTradingStatus = "INPROGRESS";
            }
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                UcUserVM.SetUsrData(LoginInfo.wUserRid ?? 0);
            }

            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            LoadPointsType();
            LoadTradingType();
            LoadTradingStatus();
            this.__isFirstLoad = false;
            base.Preload();
        }

        private async void LoadPointsTrading(long pRowID) {
            try {

                GetPointsTradingRt _rt = new GetPointsTradingRt() {
                    pRowID = pRowID,
                    pLangCd = LoginInfo.wUsrSysLang,
                    pStatus = 'A',
                    bIp = LoginInfo.wCurrentIp
                };
                GetPointsTradingRp _u = await _repository.GetPointsTradingAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetPointsTradingResult[] _lst = _u.wLst;
                        PointsTradingResultData = _lst.FirstOrDefault();
                        PointsTradingRid = _lst.FirstOrDefault().RowID;
                        IsVisEditMode = Visibility.Visible;
                        UcAgentVM.IsShowAgentRemark = false;
                        UcAgentVM.isVisbrdShareInt = Visibility.Collapsed;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = PointsTradingResultData.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        UcUserVM.SetUsrData(PointsTradingResultData.wFollowStaffRid);
                        SelectedPointsType = PointsTradingResultData.wPointsType;
                        SelectedTradingType = PointsTradingResultData.wTradingType;
                        SelectedTradingStatus = PointsTradingResultData.wTradingStatus;
                        LoadPointsTradingRemarksLstData(PointsTradingRid);
                        LoadPointsTradingHistoryLstData(PointsTradingRid);
                    } else {
                        if (PointsTradingLstData != null)
                            PointsTradingLstData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private async void LoadPointsTradingRemarksLstData(long pRid) {
            try {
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
                        GetPointsTradingRemarksLstRp _u = await _repository.GetPointsTradingRemarksLstAsync(_rt);
                        if (_u.msg == "OK") {
                            if (_u.wRecordCount > 0) {
                                GetPointsTradingRemarksLstResult[] _lst = _u.wLst;
                                PointsTradingRemarksLstData = new ObservableCollection<GetPointsTradingRemarksLstResult>(_lst);
                            } else {
                                if (PointsTradingRemarksLstData != null)
                                    PointsTradingRemarksLstData.Clear();

                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                        }
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private async void LoadPointsTradingHistoryLstData(long pRid) {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if ((pRid > 0)) {
                        GetPointsTradingHistoryLstRt _rt = new GetPointsTradingHistoryLstRt() {
                            pPointsTradingRid = pRid,
                            pLangCd = LoginInfo.wUsrSysLang,
                            pStatus = 'A',
                            pPageSize = 99999,
                            pPageNum = 1,
                            bIp = LoginInfo.wCurrentIp
                        };
                        GetPointsTradingHistoryLstRp _u = await _repository.GetPointsTradingHistoryLstAsync(_rt);
                        if (_u.msg == "OK") {
                            if (_u.wRecordCount > 0) {
                                GetPointsTradingHistoryLstResult[] _lst = _u.wLst;
                                PointsTradingHistoryLstData = new ObservableCollection<GetPointsTradingHistoryLstResult>(_lst);
                            } else {
                                if (PointsTradingHistoryLstData != null)
                                    PointsTradingHistoryLstData.Clear();

                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                        }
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
            } else if (PointsTradingResultData.wTargetDiscountRatio > 100) {
                ShowMessage(DialogType.Caution, string.Format(Lang.msgOverMaxValue, string.Concat(Lang.wTargetDiscount), "100"));
                return false;
            } else if (PointsTradingResultData.wTargetDiscountRatio < 0) {
                ShowMessage(DialogType.Caution, Lang.wTargetDiscount + " - " + Lang.msgNotAllowLessThanZero);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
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

        private bool SaveResults() {
            try {
                PointsTradingResultData.RowID = PointsTradingRid;
                PointsTradingResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                PointsTradingResultData.wPointsType = SelectedPointsType;
                PointsTradingResultData.wTradingType = SelectedTradingType;
                PointsTradingResultData.wFollowStaffRid = UcUserVM.wUsrRid ?? 0;
                if (ParamIn.bActionType == ActionType.INSERT) {
                    PointsTradingResultData.wCrtBy = base.UpdateUserRid ?? 0;
                }

                PointsTradingResultData.wUpdBy = base.UpdateUserRid ?? 0;
                PointsTradingResultData.wTradingStatus = SelectedTradingStatus;


                SetPointsTradingRt _rt = new SetPointsTradingRt();
                GetPointsTradingResult[] _lst = new GetPointsTradingResult[1];
                _lst[0] = PointsTradingResultData;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetPointsTradingRp _rp = _repository.SetPointsTrading(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Points Trading Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        PointsTradingResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                        if (ParamIn.bActionType == ActionType.INSERT) {
                            LoadPointsTrading(_rp.wLst.FirstOrDefault().RowID);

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

        private void LoadTradingStatus() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_STATUS").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                TradingStatusLst = sList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void LoadPointsType() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TYPE").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                PointsTypeLst = sList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadTradingType() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "POINTS_TRADING_TYPE").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                TradingTypeLst = sList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

    }

}
