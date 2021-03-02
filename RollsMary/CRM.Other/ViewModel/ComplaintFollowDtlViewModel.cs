using CRM.Other.OtherService;
using CRM.Other.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Other.ViewModel {

    /// <summary>
    /// CRM > 其他 > 投訴管理 
    /// </summary>
    public class ComplaintFollowDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ComplaintFollowDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        private IOtherRepository _repository;

        //private ObservableCollection<Option> __FollowByLst;
        //public ObservableCollection<Option> FollowByLst {
        //    get { return this.__FollowByLst; }
        //    set {
        //        Set(() => FollowByLst, ref __FollowByLst, value);
        //        RaisePropertyChanged("FollowByLst");
        //    }
        //}

        //private long _SelectedFollowBy;
        //public long SelectedFollowBy {
        //    get { return this._SelectedFollowBy; }
        //    set {
        //        Set(() => SelectedFollowBy, ref _SelectedFollowBy, value);
        //    }
        //}

        private ObservableCollection<Option> __FollowDeptCdLst;
        public ObservableCollection<Option> FollowDeptCdLst {
            get { return this.__FollowDeptCdLst; }
            set {
                Set(() => FollowDeptCdLst, ref __FollowDeptCdLst, value);
                RaisePropertyChanged("FollowDeptCdLst");
            }
        }

        private string _SelectedFollowDeptCd;
        public string SelectedFollowDeptCd {
            get { return this._SelectedFollowDeptCd; }
            set {
                Set(() => SelectedFollowDeptCd, ref _SelectedFollowDeptCd, value);
            }
        }

        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__StatusLst; }
            set {
                Set(() => StatusLst, ref __StatusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        private char _SelectedStatus;
        public char SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }

        private long _ComplaintRid;
        public long ComplaintRid {
            get { return this._ComplaintRid; }
            set {
                Set(() => ComplaintRid, ref _ComplaintRid, value);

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

        private string __RefNo;
        public string RefNo {
            get { return __RefNo; }
            set {
                Set(() => RefNo, ref __RefNo, value);
                RaisePropertyChanged("RefNo");
            }
        }

        private GetComplaintFollowResult __ComplaintFollowResultData;
        public GetComplaintFollowResult ComplaintFollowResultData {
            get { return __ComplaintFollowResultData; }
            set {
                Set(() => ComplaintFollowResultData, ref __ComplaintFollowResultData, value);
                RaisePropertyChanged("GetComplaintFollowResultData");
            }
        }

        private ObservableCollection<GetComplaintFollowLstResult> __ComplaintFollowLstData;
        public ObservableCollection<GetComplaintFollowLstResult> ComplaintFollowLstData {
            get { return __ComplaintFollowLstData; }
            set { Set(() => ComplaintFollowLstData, ref __ComplaintFollowLstData, value); }
        }

        private ObservableCollection<GetComplaintUserLstResult> __ComplaintUserLstData;
        public ObservableCollection<GetComplaintUserLstResult> ComplaintUserLstData {
            get { return __ComplaintUserLstData; }
            set { Set(() => ComplaintUserLstData, ref __ComplaintUserLstData, value); }
        }

        private UcDateViewModel _UcDateTranDateTime;
        public UcDateViewModel UcDateTranDateTime {
            set { UcDateTranDateTime = value; }
            get {
                //Load when using control
                if (_UcDateTranDateTime == null) {
                    _UcDateTranDateTime = new UcDateViewModel();
                    _UcDateTranDateTime.IsShowYear = false;
                    _UcDateTranDateTime.IsShowYearMth = false;
                    _UcDateTranDateTime.IsShowDateText = false;
                    _UcDateTranDateTime.IsShowDate = true;
                    _UcDateTranDateTime.IsShowTime = true;
                }
                return _UcDateTranDateTime;
            }
        }
        private UcDateViewModel _UcDateSolveDateTime;
        public UcDateViewModel UcDateSolveDateTime {
            set { UcDateSolveDateTime = value; }
            get {
                //Load when using control
                if (_UcDateSolveDateTime == null) {
                    _UcDateSolveDateTime = new UcDateViewModel();
                    _UcDateSolveDateTime.IsShowYear = false;
                    _UcDateSolveDateTime.IsShowYearMth = false;
                    _UcDateSolveDateTime.IsShowDateText = false;
                    _UcDateSolveDateTime.IsShowDate = true;
                    _UcDateSolveDateTime.IsShowTime = true;
                }
                return _UcDateSolveDateTime;
            }
        }
        private UcUserViewModel __ucUserVM_FollowBy;

        public UcUserViewModel UcUserVM_FollowBy {
            get {
                if (__ucUserVM_FollowBy == null) {
                    __ucUserVM_FollowBy = new UcUserViewModel();
                    __ucUserVM_FollowBy.PropertyChanged += __ucUserVM_FollowBy_PropertyChanged;
                }
                return __ucUserVM_FollowBy;
            }
        }


        void __ucUserVM_FollowBy_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDeptCd") {
                if (FollowDeptCdLst != null) {
                    var _q = FollowDeptCdLst.Where(q => q.Key == __ucUserVM_FollowBy.wDeptCd);
                    if (_q.Any()) {
                        SelectedFollowDeptCd = __ucUserVM_FollowBy.wDeptCd;
                    } else {
                        SelectedFollowDeptCd = "";
                    }
                }
            }
        }
        public ComplaintFollowDtlViewModel(IOtherRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPLAINTFOLLOWDTL;
            ModuleTitle = "COMPLAINTFOLLOWDTL";
            TitleName = Lang.typeCOMPLAINTFOLLOWDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsEnable = true;

            ComplaintFollowResultData = new GetComplaintFollowResult {
                wFollowBy = 0,
                wFollowDeptCd = "",
                wPreventContent = "",
                wSolveContent = "",
                wContent = ""
            };

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadComplaintFollow(ParamIn.bRowID);
                } else {
                    SelectedStatus = 'A';
                }

            } else {
                if ((ParamIn.bData as GetComplaintResult) != null) {
                    ComplaintRid = (ParamIn.bData as GetComplaintResult).RowID;
                }
                SelectedStatus = 'A';
                //ComplaintFollowResultData.wTranDt = DateTime.UtcNow.AddHours(8);
                UcDateTranDateTime.wDate = DateTime.UtcNow.AddHours(8);
                UcDateTranDateTime.wTime = DateTime.UtcNow.AddHours(8);
                UcUserVM_FollowBy.SetUsrData(0);
            }
            RefNo = ParamIn.bRefNo;

            // LoadComplaintUserData();
            LoadDepartment();
            LoadStatus();
            base.Preload();
        }

        private async void LoadComplaintFollow(long pRowID) {
            try {

                GetComplaintFollowRt _rt = new GetComplaintFollowRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetComplaintFollowRp _u = await _repository.GetComplaintFollowAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        UcDateTranDateTime.IsEnable = false;
                        GetComplaintFollowResult[] _lst = _u.wLst;
                        ComplaintFollowResultData = _lst.FirstOrDefault();
                        ComplaintRid = _lst.FirstOrDefault().wComplaintRid;
                        UcDateTranDateTime.wDate = ComplaintFollowResultData.wTranDt;
                        UcDateTranDateTime.wTime = ComplaintFollowResultData.wTranDt;
                        UcDateSolveDateTime.wDate = ComplaintFollowResultData.wSolveDt;
                        UcDateSolveDateTime.wTime = ComplaintFollowResultData.wSolveDt;
                        // SelectedFollowBy = ComplaintFollowResultData.wFollowBy;

                        UcUserVM_FollowBy.SetUsrData(ComplaintFollowResultData.wFollowBy);

                        SelectedFollowDeptCd = ComplaintFollowResultData.wFollowDeptCd;
                        SelectedStatus = ComplaintFollowResultData.wStatus;

                    } else {
                        if (ComplaintFollowLstData != null)
                            ComplaintFollowLstData.Clear();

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
            if (UcUserVM_FollowBy.UsrData == null || UcUserVM_FollowBy.UsrData.RowID == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wFollowBy)));
                return false;
            } else if (UcDateTranDateTime.wDateTime == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wFollowDateTime)));
                return false;
            }
            //else if (UcDateSolveDateTime.wDateTime == null) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wSolveDt)));
            //    return false;
            //}
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    // if (ParamIn.bActionType == ActionType.INSERT) {
                    //     ParamIn.bActionType = ActionType.UPDATE;
                    //   
                    // } else {
                    Run_CloseCommand();
                    // }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        private bool SaveResults() {
            try {
                ComplaintFollowResultData.wTranDt = (DateTime)UcDateTranDateTime.wDateTime;
                ComplaintFollowResultData.wSolveDt = UcDateSolveDateTime.wDateTime;
                ComplaintFollowResultData.wComplaintRid = ComplaintRid;
                ComplaintFollowResultData.wFollowBy = UcUserVM_FollowBy.UsrData.RowID;
                ComplaintFollowResultData.wFollowDeptCd = SelectedFollowDeptCd;
                ComplaintFollowResultData.wStatus = SelectedStatus;
                ComplaintFollowResultData.wUpdBy = (long)LoginInfo.wUserRid;

                SetComplaintFollowRt _rt = new SetComplaintFollowRt();
                GetComplaintFollowResult[] _lst = new GetComplaintFollowResult[1];
                _lst[0] = ComplaintFollowResultData;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetComplaintFollowRp _rp = _repository.SetComplaintFollow(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Complaint Follow Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ComplaintFollowResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                        // if (ParamIn.bActionType == ActionType.INSERT)
                        //     LoadComplaint(_rp.wLst.FirstOrDefault().RowID);

                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Complaint Follow Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion


        //private async void LoadComplaintUserData() {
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
        //                FollowByLst = optList;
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
        private void LoadStatus() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }


        private void LoadDepartment() {
            //IsBusy = true;
            try {
                FollowDeptCdLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }
    }

}
