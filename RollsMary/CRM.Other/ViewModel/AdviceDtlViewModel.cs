using CRM.Other.OtherService;
using CRM.Other.Service;
using CRM.Share.ShareService;
using CRM.Share.ViewModel.UserControls;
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

namespace CRM.Other.ViewModel {

    /// <summary>
    /// CRM > 其他 > 集團建議記錄 
    /// </summary>
    public class AdviceDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AdviceDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IOtherRepository _repository;
        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        #endregion private properties
        public AdviceDtlViewModel(IOtherRepository pRepository) {
            _repository = pRepository;
        }

        private bool __isHighPriority;
        public bool IsHighPriority {
            get { return __isHighPriority; }
            set {
                Set(() => IsHighPriority, ref __isHighPriority, value);
                RaisePropertyChanged("IsHighPriority");
            }
        }

        private UcUserViewModel __followUserVM;
        public UcUserViewModel FollowUserVM {
            get { return __followUserVM ?? (__followUserVM = new UcUserViewModel()); }
        }

        private UcUserViewModel __ucUserVM_ReceivedBy;
        public UcUserViewModel UcUserVM_ReceivedBy {
            get {
                if (__ucUserVM_ReceivedBy == null) {
                    __ucUserVM_ReceivedBy = new UcUserViewModel();
                    __ucUserVM_ReceivedBy.PropertyChanged += __ucUserVM_ReceivedBy_PropertyChanged;
                }
                return __ucUserVM_ReceivedBy;
            }
        }

        private UcDateViewModel __ucDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (__ucDateVM == null) {
                    __ucDateVM = new UcDateViewModel();
                    __ucDateVM.IsShowDate = true;
                    __ucDateVM.IsShowTime = false;
                    __ucDateVM.wDateText = Lang.wDate;
                }
                return __ucDateVM;
            }
        }

        void __ucUserVM_ReceivedBy_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

        }
        //private ObservableCollection<Option> __ReceivedByLst;
        //public ObservableCollection<Option> ReceivedByLst {
        //    get { return this.__ReceivedByLst; }
        //    set {
        //        Set(() => ReceivedByLst, ref __ReceivedByLst, value);
        //        RaisePropertyChanged("ReceivedByLst");
        //    }
        //}
        //private long _SelectedReceivedBy;
        //public long SelectedReceivedBy {
        //    get { return this._SelectedReceivedBy; }
        //    set {
        //        Set(() => SelectedReceivedBy, ref _SelectedReceivedBy, value);
        //    }
        //}


        private ObservableCollection<GetComplaintUserLstResult> __ComplaintUserLstData;
        public ObservableCollection<GetComplaintUserLstResult> ComplaintUserLstData {
            get { return __ComplaintUserLstData; }
            set { Set(() => ComplaintUserLstData, ref __ComplaintUserLstData, value); }
        }

        private ObservableCollection<Option> __TypeLst;
        public ObservableCollection<Option> TypeLst {
            get { return this.__TypeLst; }
            set {
                Set(() => TypeLst, ref __TypeLst, value);
                RaisePropertyChanged("TypeLst");

            }
        }

        private string _SelectedType;
        public string SelectedType {
            get { return this._SelectedType; }
            set {
                Set(() => SelectedType, ref _SelectedType, value);
                LoadSubType();
            }
        }
        private ObservableCollection<Option> __SubTypeLst;
        public ObservableCollection<Option> SubTypeLst {
            get { return this.__SubTypeLst; }
            set {
                Set(() => SubTypeLst, ref __SubTypeLst, value);
                RaisePropertyChanged("SubTypeLst");
            }
        }

        private string _SelectedSubType;
        public string SelectedSubType {
            get { return this._SelectedSubType; }
            set {
                Set(() => SelectedSubType, ref _SelectedSubType, value);
            }
        }

        private ObservableCollection<Option> __ReceivedDeptCdLst;
        public ObservableCollection<Option> ReceivedDeptCdLst {
            get { return this.__ReceivedDeptCdLst; }
            set {
                Set(() => ReceivedDeptCdLst, ref __ReceivedDeptCdLst, value);
                RaisePropertyChanged("ReceivedDeptCdLst");
            }
        }

        private string _SelectedReceivedDeptCd;
        public string SelectedReceivedDeptCd {
            get { return this._SelectedReceivedDeptCd; }
            set {
                Set(() => SelectedReceivedDeptCd, ref _SelectedReceivedDeptCd, value);
            }
        }

        private ObservableCollection<Option> __AdviceStatusLst;
        public ObservableCollection<Option> AdviceStatusLst {
            get { return this.__AdviceStatusLst; }
            set {
                Set(() => AdviceStatusLst, ref __AdviceStatusLst, value);
                RaisePropertyChanged("AdviceStatusLst");
            }
        }
        private string _SelectedAdviceStatus;
        public string SelectedAdviceStatus {
            get { return this._SelectedAdviceStatus; }
            set {
                Set(() => SelectedAdviceStatus, ref _SelectedAdviceStatus, value);
            }
        }
        private string _deptCdName;
        public string DeptCdName {
            get { return this._deptCdName; }
            set {
                Set(() => DeptCdName, ref _deptCdName, value);
            }
        }

        private long _AdviceRid;
        public long AdviceRid {
            get { return this._AdviceRid; }
            set {
                Set(() => AdviceRid, ref _AdviceRid, value);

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

        private GetAdviceResult __AdviceResultData;
        public GetAdviceResult AdviceResultData {
            get { return __AdviceResultData; }
            set {
                Set(() => AdviceResultData, ref __AdviceResultData, value);
                RaisePropertyChanged("GetAdviceResultData");
            }
        }

        private ObservableCollection<GetAdviceLstResult> __AdviceLstData;
        public ObservableCollection<GetAdviceLstResult> AdviceLstData {
            get { return __AdviceLstData; }
            set { Set(() => AdviceLstData, ref __AdviceLstData, value); }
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

        private Option __selectedDeptCd;
        public Option SelectedDeptCd {
            get { return this.__selectedDeptCd; }
            set {
                Set(() => SelectedDeptCd, ref __selectedDeptCd, value);
                SelectedReceivedDeptCd = value != null ? value.Key : string.Empty;
            }
        }

        //private ObservableCollection<GetAdviceFollowLstResult> __adviceFollowLst;
        //public ObservableCollection<GetAdviceFollowLstResult> AdviceFollowLst {
        //    get { return __adviceFollowLst; }
        //    set { Set(() => AdviceFollowLst, ref __adviceFollowLst, value); }
        //}

        #region ICOMMAND
        //private ICommand __addFollowUserCommand;
        //public ICommand AddFollowUserCommand {
        //    get { return __addFollowUserCommand ?? (__addFollowUserCommand = new RelayCommand(AddFollowUser)); }
        //}

        //private void AddFollowUser() {
        //    var _param = new ModelBase() {
        //        bRowID = AdviceResultData.RowID,
        //        bPageActionType = "AdviceFollowDtl",
        //        bActionType = ActionType.INSERT,
        //        bFunctionCd = FunctionCd
        //    };
        //    CreatePopup(typeof(AdviceFollowDtlView), string.Empty, _param, true, ActionType.INSERT);

        //    LoadAdviceFollow(AdviceResultData.RowID);
        //}

        //private ICommand __editFollowUserCommand;
        //public ICommand EditFollowUserCommand {
        //    get { return __editFollowUserCommand ?? (__editFollowUserCommand = new RelayCommand<GetAdviceFollowLstResult>(EditFollowUser)); }
        //}

        //private void EditFollowUser(GetAdviceFollowLstResult result) {
        //    if (result != null) {
        //        var _param = new ModelBase() {
        //            bRowID = result.RowID,
        //            bPageActionType = "AdviceFollowDtl",
        //            bActionType = ActionType.UPDATE,
        //            bFunctionCd = FunctionCd
        //        };
        //        CreatePopup(typeof(AdviceFollowDtlView), string.Empty, _param, true, ActionType.INSERT);

        //        LoadAdviceFollow(AdviceResultData.RowID);
        //    }
        //}
        #endregion

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ADVICEDTL;
            ModuleTitle = "ADVICEDTL";
            TitleName = Lang.typeADVICEDTL_Core;
            base.Set_ViewModel();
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
            AdviceResultData = new GetAdviceResult();

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadAdvice(ParamIn.bRowID);
                    TaskSheetLstRt.pRelatedRid = ParamIn.bRowID;
                    TaskSheetLstRt.pRelatedType = "eAdvice";

                    //LoadAdviceFollow(ParamIn.bRowID);
                } else {
                    AdviceResultData.wStatus = 'A';
                }
            } else {
                if ((ParamIn.bData as GetAdviceLstResult) != null) {
                    AdviceRid = (ParamIn.bData as GetAdviceLstResult).RowID;
                }
                AdviceResultData.wAim = "";
                AdviceResultData.wRefNo = "";
                AdviceResultData.wStatus = 'A';
                AdviceResultData.wAgentCodeIn = "";
                AdviceResultData.wContent = "";
                SelectedReceivedDeptCd = LoginInfo.wDept;
                UcUserVM_ReceivedBy.SetUsrData((long)LoginInfo.wUserRid);
                AdviceResultData.wDate = DateTime.UtcNow.AddHours(8);
                SelectedAdviceStatus = "OPEN";
                //UcDateVM.wDate = AdviceResultData.wDate;
                //UcDateVM.wTime = AdviceResultData.wDate;

                FollowUserVM.SetUsrData(0);
            }

            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            UcAgentVM.wAgentCodeMinWidth = 100;
            // LoadReceivedByData();
            LoadDepartment();
            LoadType();
            LoadSubType();
            LoadAdviceStatus();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                SelectedType = "01";
                SelectedSubType = "0102";
            }
            if (ReceivedDeptCdLst != null && ReceivedDeptCdLst.Count > 0 && SelectedReceivedDeptCd != null) {
                SelectedDeptCd = ReceivedDeptCdLst.Where(obj => obj.Key == SelectedReceivedDeptCd).FirstOrDefault();
            }
            base.Preload();
        }

        private async void LoadAdvice(long pRowID) {
            try {

                GetAdviceRt _rt = new GetAdviceRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetAdviceRp _u = await _repository.GetAdviceAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAdviceResult[] _lst = _u.wLst;
                        AdviceResultData = _lst.FirstOrDefault();

                        AdviceRid = _lst.FirstOrDefault().RowID;
                        IsHighPriority = AdviceResultData.wIsHighPriority == 'Y' ? true : false;
                        UcUserVM_ReceivedBy.SetUsrData(AdviceResultData.wReceivedBy);
                        SelectedReceivedDeptCd = AdviceResultData.wReceivedDeptCd;
                        if (ReceivedDeptCdLst != null && ReceivedDeptCdLst.Count > 0 && SelectedReceivedDeptCd != null) {
                            SelectedDeptCd = ReceivedDeptCdLst.Where(obj => obj.Key == SelectedReceivedDeptCd).FirstOrDefault();
                        }
                        SelectedType = AdviceResultData.wType;
                        SelectedSubType = AdviceResultData.wSubType;
                        SelectedAdviceStatus = AdviceResultData.wAdviceStatus;
                        FollowUserVM.SetUsrData(AdviceResultData.wFollowBy);

                        IsVisEditMode = Visibility.Visible;
                        UcAgentVM.IsShowAgentRemark = false;
                        //UcAgentVM.wIsEnabled = false;
                        UcAgentVM.isVisbrdShareInt = Visibility.Collapsed;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = AdviceResultData.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;
                        //UcDateVM.wDate = AdviceResultData.wDate;
                        //UcDateVM.wTime = AdviceResultData.wDate;

                    } else {
                        if (AdviceLstData != null)
                            AdviceLstData.Clear();
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            //收集部門
            if (SelectedDeptCd == null) {
                if (!string.IsNullOrWhiteSpace(DeptCdName) && ReceivedDeptCdLst != null && ReceivedDeptCdLst.Count > 0) {
                    if (ReceivedDeptCdLst.Where(obj => obj.Title == DeptCdName).ToList().Count == 0) {
                        DeptCdName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wCollectDeptCd)));
                        return false;
                    } else {
                        SelectedDeptCd = ReceivedDeptCdLst.Where(dl => dl.Title == DeptCdName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DeptCdName) && (ReceivedDeptCdLst == null || ReceivedDeptCdLst.Count == 0)) {
                    DeptCdName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wCollectDeptCd)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(AdviceResultData.wAim)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSubject)));
                return false;
            } else if (AdviceResultData.wDate == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wDate)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedReceivedDeptCd)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wReceivedDeptCd)));
                return false;
            } else if (string.IsNullOrWhiteSpace(UcAgentVM?.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgentCode));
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
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Advice Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }


        private bool SaveResults() {
            try {
                AdviceResultData.RowID = AdviceRid;
                //AdviceResultData.wDate = (DateTime)UcDateVM.wDate;
                AdviceResultData.wIsHighPriority = IsHighPriority ? 'Y' : 'N';
                AdviceResultData.wReceivedBy = UcUserVM_ReceivedBy.UsrData.RowID;
                AdviceResultData.wReceivedDeptCd = SelectedReceivedDeptCd;
                AdviceResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "";
                AdviceResultData.wType = SelectedType;
                AdviceResultData.wSubType = SelectedSubType;
                AdviceResultData.wAdviceStatus = SelectedAdviceStatus;
                AdviceResultData.wFollowBy = FollowUserVM.UsrData?.RowID ?? 0;
                AdviceResultData.wUpdBy = (long)LoginInfo.wUserRid;

                SetAdviceRt _rt = new SetAdviceRt();
                GetAdviceResult[] _lst = new GetAdviceResult[1];
                _rt.bIp = LoginInfo.wCurrentIp;
                _lst[0] = AdviceResultData;
                _rt.pLst = _lst;
                SetAdviceRp _rp = _repository.SetAdvice(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Advice Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        AdviceResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                        if (ParamIn.bActionType == ActionType.INSERT) {
                            LoadAdvice(_rp.wLst.FirstOrDefault().RowID);
                            TaskSheetLstRt.pRelatedRid = _rp.wLst.FirstOrDefault().RowID;
                            TaskSheetLstRt.pRelatedType = "eAdvice";
                        }
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Advice Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        //private async void LoadAdviceFollow(long pAdviceRID) {
        //    try {
        //        if ((pAdviceRID > 0)) {
        //            var _rt = new GetAdviceFollowLstRt() {
        //                pAdviceRID = pAdviceRID,
        //                pLangCd = LoginInfo.wUsrSysLang,
        //                bIp = LoginInfo.wCurrentIp
        //            };

        //            var _rp = await Task.Run(() => _repository.GetAdviceFollowLst(_rt));
        //            if (_rp?.msg == "OK") {
        //                if (_rp.wLst?.Length > 0) {
        //                    AdviceFollowLst = new ObservableCollection<GetAdviceFollowLstResult>(_rp.wLst);
        //                } else {
        //                    AdviceFollowLst?.Clear();
        //                }
        //            } else {
        //                if (_rp != null)
        //                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
        //            }
        //        }
        //    } catch (Exception e) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
        //    }
        //}

        private void LoadAdviceStatus() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> sList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "ADVICE_STATUS").ToList())
                        sList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                AdviceStatusLst = sList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void LoadType() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> optList = new ObservableCollection<Option>();

                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "ADVICE_TYPE").ToList())
                        optList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                TypeLst = optList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        private void LoadSubType() {
            //IsBusy = true;
            try {
                ObservableCollection<Option> optList = new ObservableCollection<Option>();
                optList.Add(new Option { Title = "", Key = "" });
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "ADVICE_SUB_TYPE" && obj.wParentCode == SelectedType).ToList())
                        optList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                SubTypeLst = optList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadDepartment() {
            //IsBusy = true;
            try {
                ReceivedDeptCdLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
        //private async void LoadReceivedByData() {
        //    try {
        //        GetComplaintUserLstRt _rt = new GetComplaintUserLstRt() {
        //            pLangCd = LoginInfo.wUsrSysLang
        //        };
        //        GetComplaintUserLstRp _u = await _repository.GetComplaintUserLstAsync(_rt);
        //        if (_u.msg == "OK") {
        //            if (_u.wRecordCount > 0) {
        //                GetComplaintUserLstResult[] _lst = _u.wLst;
        //                ComplaintUserLstData = new ObservableCollection<GetComplaintUserLstResult>(_lst);

        //                ObservableCollection<Option> optList = new ObservableCollection<Option>();
        //                if (ComplaintUserLstData != null && ComplaintUserLstData.Count > 0) {
        //                    foreach (GetComplaintUserLstResult result in ComplaintUserLstData.ToList())
        //                        optList.Add(new Option { Title = result.wName, Key = result.RowID.ToString() });
        //                }
        //                ReceivedByLst = optList;
        //            } else {
        //                if (ComplaintUserLstData != null)
        //                    ComplaintUserLstData.Clear();
        //            }
        //        } else {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
        //        }
        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
        //    }
        //}
    }

}
