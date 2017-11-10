using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運管理Dtl->跟單員工
    /// </summary>
    public class FollowStaffViewModel : Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FollowStaffViewModel>(TypeKey);
        }

        #region private properties

        OperateDbRepository __repositoryDb;
        #endregion private properties
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATE_FOLLOWSTAFF;
            ModuleTitle = Lang.typeOPERATE_FOLLOWSTAFF_Core;
            TitleName = Lang.typeOPERATE_FOLLOWSTAFF_Core;

            // var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/icoUpload.png", UriKind.Relative);
            //ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSource);
            //  LabelExt1 = Lang.global_txtShiftCut;
            //   Ext1ActionType = "OPERATESHIFTCUT";
            base.Set_ViewModel();
        }

        #region Constructor
        public FollowStaffViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region properties
        private ObservableCollection<GetOperateTranStaffResult> __FollowStaffResult;
        public ObservableCollection<GetOperateTranStaffResult> FollowStaffResult {
            get { return __FollowStaffResult; }
            set { Set(() => FollowStaffResult, ref __FollowStaffResult, value); }
        }

        private GetOperateTranStaffResult __FollowStaffData;

        public GetOperateTranDtlResult OperateTranDtl { get; set; }

        private bool __IsSwitchShift = false;

        private UcListViewModel _UcListVM;
        public UcListViewModel UcListVM {
            get {
                if (_UcListVM == null) {
                    _UcListVM = new UcListViewModel() { ItemList = Share.Global.OptionLst.FollowerStatusOptLst.GameOptions, ItemListName = "" };
                }
                return _UcListVM;
            }
        }

        private bool _IsHavePlaceStaff = false;
        //public bool IsUcListVMEnabled {
        //    get {
        //        return _IsUcListVMEnabled;
        //    }
        //    set {
        //        Set(() => IsUcListVMEnabled, ref _IsUcListVMEnabled, value);
        //    }
        //}

        private string _wSameOperateRefNo;
        public string wSameOperateRefNo {
            get {

                return _wSameOperateRefNo;
            }
            set { Set(() => wSameOperateRefNo, ref _wSameOperateRefNo, value); }
        }

        #endregion

        #region Command
        //Grid Command
        private ICommand _ApproveGrid;
        public ICommand ApproveGrid {
            get {
                if (_ApproveGrid == null) {
                    _ApproveGrid = new RelayCommand<object>((param) => ApproveData(param));
                }
                return _ApproveGrid;
            }
        }

        private ICommand _RejectGrid;
        public ICommand RejectGrid {
            get {
                if (_RejectGrid == null) {
                    _RejectGrid = new RelayCommand<object>((param) => RejectData(param));
                }
                return _RejectGrid;
            }
        }

        private ICommand __ShiftUserLstCommand;

        public ICommand ShiftUserLstCommand {
            get {
                if (__ShiftUserLstCommand == null) {
                    __ShiftUserLstCommand = new RelayCommand(OnShiftUserLstCommand);
                }
                return __ShiftUserLstCommand;
            }
        }


        private ICommand _ShiftCutGrid;
        public ICommand ShiftCutGrid {
            get {
                if (_ShiftCutGrid == null) {
                    _ShiftCutGrid = new RelayCommand<object>((param) => ShiftCutData(param));
                }
                return _ShiftCutGrid;
            }
        }



        private ICommand _FollowEndGrid;
        public ICommand FollowEndGrid {
            get {
                if (_FollowEndGrid == null) {
                    _FollowEndGrid = new RelayCommand<object>((param) => FollowEndData(param));
                }
                return _FollowEndGrid;
            }
        }

        private ICommand _AddSameOpFollowerCommand;
        public ICommand AddSameOpFollowerCommand {
            get {
                if (_AddSameOpFollowerCommand == null) {
                    _AddSameOpFollowerCommand = new RelayCommand(OnAddSameOpFollowerCommand);
                }
                return _AddSameOpFollowerCommand;
            }
        }

        private long? wRejectUseID;
        #endregion

        #region public functions
        public override void Preload() {
            if (ParamIn != null && ParamIn.bData is GetOperateTranDtlResult) {
                OperateTranDtl = (GetOperateTranDtlResult)ParamIn.bData;
            }

            _IsHavePlaceStaff = OperateTranDtl.wHavePlaceStaff == 1 ? true : false;
            UcListVM.wIsEnabled = _IsHavePlaceStaff;
            LoadData();
            Set_CommandEnable(CommandLst.Ext1Command, false);

            base.Preload();
        }
        #endregion

        #region private functions
        private async void LoadData() {
            try {
                IsBusy = true;
                GetOperateTranStaffRt _pRt = new GetOperateTranStaffRt() { pOperateTranDtlRID = OperateTranDtl.RowID, pOpLocationGrpRID = OperateTranDtl.wLocationGrpRid, pIsCheck = false, pIsHavePlaceStaff = _IsHavePlaceStaff };
                GetOperateTranStaffRp _a = await __repositoryDb.GetOperateTranStaff(_pRt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        FollowStaffResult = new ObservableCollection<GetOperateTranStaffResult>(_a.wLst);
                    } else {
                        if (FollowStaffResult != null) {
                            FollowStaffResult.Clear();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        } else {
                            FollowStaffResult = new ObservableCollection<GetOperateTranStaffResult>();
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            // OP_GetShiftUser_OperateFollow(false); OP#2323click時不用自動加新的跟單員工
                        }

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }
        }


        public override void Run_AddCommand() {
            base.Run_AddCommand();
            OP_GetShiftUser_OperateFollow(false);
        }

        public override void Run_SearchCommand() {
            OnShiftUserLstCommand();
        }

        //public override void Run_Ext1Command() {
        //    OP_GetShiftUser_OperateFollow(true);
        //    base.Run_Ext1Command();
        //}

        public override void Run_CloseCommand() {

            string _wFollowerLst = string.Join(",", FollowStaffResult.Where(r => r.wStatus == 'O').Select(s => s.wFollowByCName).ToList());
            ParamOut = new Model.ShiftUserModel() { ShiftUserData = new OP_GetAllShiftUserResult() { wCNameField = _wFollowerLst } };
            PopupClose(true);
            //   base.Run_CloseCommand();
        }



        private async void OP_GetShiftUser_OperateFollow(bool isSwitchShift) {
            __IsSwitchShift = isSwitchShift;
            //2017-3-21 OP#2323 加入新跟單員工時，不會expire之前的員工(可以多人同時跟單)，所以comment下面幾句
            //if (FollowStaffResult.Where(s => s.wStatus == 'P').Count() > 0) {
            //    ShowMessage(DialogType.Information, Lang.wFollowStaff + Lang.global_txtHasPeddingFollowStaff);
            //} else 
            if (FollowStaffResult.Where(s => s.wStatus == 'S').Count() > 0) {
                ShowMessage(DialogType.Information, Lang.wFollowStaff + Lang.global_txtShiftCutAlready);
            } else {
                try {
                    IsBusy = true;
                    OP_GetShiftUser_OperateFollowRt _rt = new OP_GetShiftUser_OperateFollowRt();
                    _rt.pOperateLocationGrpField = OperateTranDtl.wLocationGrpRid ?? 0;
                    //營運跟單員工(OP#2323)   如果是營運，使用"OPERATE"的跟單人  如果是場面，使用"PLACE"的跟單人，只限有連緊場面的可以使用(太陽城場館)
                    //因為有場面的人會幫手跟單
                    _rt.pTypeField = (UcListVM.SelectedValue == null || string.IsNullOrEmpty(UcListVM.SelectedValue)) ? "OPERATE" : UcListVM.SelectedValue;
                    //  _rt.pTypeField = IsUcListVMEnabled ? UcListVM.SelectedValue : "OPERATE";
                    _rt.pDateField = DateTime.UtcNow.AddHours(8).Date;
                    _rt.pShiftField = LoginInfo.wInputShift.First();
                    _rt.pSetDatetimeField = DateTime.UtcNow.AddHours(8);
                    _rt.pRejectUsrField = wRejectUseID ?? 0;
                    _rt.pCompNoField = Convert.ToInt16(OperateTranDtl.wGameSite);

                    OP_GetShiftUser_OperateFollowRp _a = await __repositoryDb.OP_GetShiftUser_OperateFollow(_rt);
                    if (_a.msg == "OK") {
                        if (_a.wRecordCount > 0) {
                            OP_GetShiftUser_OperateFollowResult newFollowStaffResult = _a.wLst.FirstOrDefault();
                            __FollowStaffData = new GetOperateTranStaffResult();
                            __FollowStaffData.wType = newFollowStaffResult.wTypeField;
                            __FollowStaffData.wFollowBy = newFollowStaffResult.wUserRIDField;
                            __FollowStaffData.wFollowByCName = newFollowStaffResult.wCNameField;
                            __FollowStaffData.wOperateTranDtlRID = OperateTranDtl.RowID;
                            __FollowStaffData.wUpdDt = DateTime.UtcNow.AddHours(8);
                            __FollowStaffData.wType = newFollowStaffResult.wTypeField;
                            __FollowStaffData.wStatus = 'P';
                            SetData(__FollowStaffData, __FollowStaffData.wStatus);
                            //FollowStaffResult.Add(__FollowStaffData);
                        } else {
                            //if (FollowStaffResult != null) {
                            //    FollowStaffResult.Clear();
                            //}
                            ShowMessage(DialogType.Information, Lang.global_msgNoAvaibleFollower);
                            LoadData();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                    }
                } finally {
                    IsBusy = false;
                }
            }
        }


        private void ApproveData(object pRecord) {
            var obj = (GetOperateTranStaffResult)pRecord;
            Check_ActionCodeProcess("APPROVEDATA", new ModelBase() {
                bData = obj,
                bActionType = ActionType.EDIT
            });
        }

        private void RejectData(object pRecord) {
            var obj = (GetOperateTranStaffResult)pRecord;
            if (String.IsNullOrEmpty(obj.wRemark))
                ShowMessage(DialogType.Error, Lang.txtMsgInfoPlsInput + Lang.global_txtRemark);
            else {
                Check_ActionCodeProcess("REJECT", new ModelBase() {
                    bData = obj,
                    bActionType = ActionType.EDIT
                });
            }
        }

        private void ShiftCutData(object pRecord) {
            var obj = (GetOperateTranStaffResult)pRecord;
            //
            Check_ActionCodeProcess("OPERATESHIFTCUT", new ModelBase() {
                bData = obj,
                bActionType = ActionType.EDIT
            });

        }

        private void FollowEndData(object pRecord) {
            var obj = (GetOperateTranStaffResult)pRecord;

            Check_ActionCodeProcess("FOLLOWEND", new ModelBase() {
                bData = obj,
                bActionType = ActionType.EDIT
            });

        }


        private void OnShiftUserLstCommand() {
            string pRtnToken = "IOURefNo";
            Messenger.Default.Register<Base.Model.PopupReturnMessage>(this, pRtnToken, m => {
                Messenger.Default.Unregister<Base.Model.PopupReturnMessage>(this, pRtnToken);

                if (m.pResult == PopupResultType.Success) {
                    __FollowStaffData = new GetOperateTranStaffResult();
                    __FollowStaffData.wFollowBy = ((RollsMary.Operate.Model.ShiftUserModel)m.pResultModel).ShiftUserData.wUserRIDField;
                    __FollowStaffData.wFollowByCName = ((RollsMary.Operate.Model.ShiftUserModel)m.pResultModel).ShiftUserData.wCNameField;
                    __FollowStaffData.wOperateTranDtlRID = OperateTranDtl.RowID;
                    __FollowStaffData.wUpdDt = DateTime.UtcNow.AddHours(8);
                    __FollowStaffData.wType = ((RollsMary.Operate.Model.ShiftUserModel)m.pResultModel).ShiftUserData.wTypeField;
                    __FollowStaffData.wStatus = 'P';
                    SetData(__FollowStaffData, __FollowStaffData.wStatus);
                }
            });

            ActionType _actionType = ActionType.SEARCH;
            if (FollowStaffResult.Where(s => s.wStatus == 'P').Count() > 0) {
                _actionType = ActionType.SEARCH;
            } else {
                _actionType = ActionType.INSERT;
            }
            //ShowMessage(DialogType.Information, Lang.wFollowStaff + Lang.global_txtHasPeddingFollowStaff);
            GetOperateTranStaffResult param = new GetOperateTranStaffResult() { wLocationGrpRid = OperateTranDtl.wLocationGrpRid, wType = string.IsNullOrEmpty(UcListVM.SelectedValue) ? "OPERATE" : UcListVM.SelectedValue, wCompNo = Convert.ToInt16(OperateTranDtl.wGameSite) };

            CreatePopup(typeof(ShiftUserLstView), pRtnToken, new ModelBase() { bFunctionCd = FunctionCd, bData = param, bActionType = _actionType }, true, ActionType.SEARCH);
        }

        private async void OnAddSameOpFollowerCommand() {

            if (string.IsNullOrEmpty(wSameOperateRefNo)) {
                ShowMessage(DialogType.Information, Lang.msgInfoPlsInput + Lang.txtSameOperateRefNo);
                return;
            }
            GetShiftUser_SameOperateRt _rt = new GetShiftUser_SameOperateRt() { pOperateRefNo = wSameOperateRefNo };
            GetShiftUser_SameOperateRp _getSameOpFollowerLst = await __repositoryDb.GetShiftUser_SameOperate(_rt);


            if (_getSameOpFollowerLst.msg == "OK" && _getSameOpFollowerLst.wRecordCount > 0) {

                List<GetOperateTranStaffResult> _sameOpFollowerLst = new List<GetOperateTranStaffResult>();

                foreach (var item in _getSameOpFollowerLst.wLst) {
                    if (FollowStaffResult.Where(r => (r.wStatus == 'O' || r.wStatus == 'P') && r.wFollowBy == item.wFollowBy).Count() <= 0) {
                        GetShiftUser_SameOperateResult newFollowStaffResult = item;// _GetSameOpFollowerLst.wLst.FirstOrDefault();
                        __FollowStaffData = new GetOperateTranStaffResult();
                        __FollowStaffData.wFollowBy = newFollowStaffResult.wFollowBy;
                        __FollowStaffData.wFollowByCName = newFollowStaffResult.wCName;
                        __FollowStaffData.wOperateTranDtlRID = OperateTranDtl.RowID;
                        __FollowStaffData.wUpdDt = DateTime.UtcNow.AddHours(8);
                        __FollowStaffData.wType = string.IsNullOrEmpty(UcListVM.SelectedValue) ? "OPERATE" : UcListVM.SelectedValue;
                        __FollowStaffData.wStatus = 'P';
                        _sameOpFollowerLst.Add(__FollowStaffData);
                        //  SetData(__FollowStaffData, __FollowStaffData.wStatus);
                    }

                }

                if (_sameOpFollowerLst.Count() > 0) {
                    SetOperateTranStaffRt _opTranStaffrt = new SetOperateTranStaffRt() {
                        pGetOperateTranStaffLst = _sameOpFollowerLst.ToArray(),
                        pActionType = 'I',
                        pMainCompNo = LoginInfo.wCompMainNo
                    };
                    SetOperateTranStaffRp _rtn = await __repositoryDb.SetOperateTranStaff(_opTranStaffrt);
                    if (_rtn.msg == "OK") {
                        List<GetOperateTranStaffResult> _orgStaffLst = FollowStaffResult.ToList();

                        GetOperateTranStaffRt _pRt = new GetOperateTranStaffRt() { pOperateTranDtlRID = OperateTranDtl.RowID, pOpLocationGrpRID = OperateTranDtl.wLocationGrpRid, pIsCheck = false, pIsHavePlaceStaff = _IsHavePlaceStaff };
                        GetOperateTranStaffRp _a = await __repositoryDb.GetOperateTranStaff(_pRt);
                        if (_a.msg == "OK") {
                            if (_a.wRecordCount > 0) {
                                FollowStaffResult = new ObservableCollection<GetOperateTranStaffResult>(_a.wLst);
                            } else {
                                if (FollowStaffResult != null) {
                                    FollowStaffResult.Clear();
                                    // ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                                } else {
                                    FollowStaffResult = new ObservableCollection<GetOperateTranStaffResult>();
                                    // ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                                    // OP_GetShiftUser_OperateFollow(false); OP#2323click時不用自動加新的跟單員工
                                }

                            }

                            if (FollowStaffResult.Count() <= _orgStaffLst.Count()) {
                                ShowMessage(DialogType.Information, Lang.global_msgIfFollowerNotInGrp);
                            } else {
                                wSameOperateRefNo = "";
                                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            }


                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                        }


                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                    }

                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgFollowerRepeated);

                }
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Save
            //CreatePageAgentRoveDtl(pParam);
            if (pParam != null && pParam.bData is GetOperateTranStaffResult) {
                if (pActionType == "APPROVEDATA")
                    SetData(pParam.bData as GetOperateTranStaffResult, 'O');
                if (pActionType == "REJECT")
                    SetData(pParam.bData as GetOperateTranStaffResult, 'R');
                //OP#2323 FOLLOWEND:結束,僅結束此跟單員工; SHIFTCUT: 換更,結束跟單員工,並加入新的跟單員工
                if (pActionType == "FOLLOWEND")
                    SetData(pParam.bData as GetOperateTranStaffResult, 'C');
                if (pActionType == "OPERATESHIFTCUT")
                    SetData(pParam.bData as GetOperateTranStaffResult, 'S');
            }
        }

        private async void SetData(GetOperateTranStaffResult pData, char pStatus) {
            if (pData != null) {
                pData.wUpdDt = DateTime.UtcNow.AddHours(8);
                pData.wStatus = pStatus;
                char actionType = 'I';
                if (pStatus == 'O') {
                    //不用跟單人本人確認  2017-3-24 
                    //if (!SysInfo.IsAutoInputActionForDev) {
                    //    if (pData.wFollowBy == base.UpdateUserRid) {
                    //        pData.wStartDt = pData.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                    //    } else {
                    //        ShowMessage(DialogType.Error, Lang.typePLACE_FOLLOWSTAFF_Core + Lang.txtError);
                    //        pData.wStatus = 'P';
                    //        return;
                    //    }
                    //} else {
                    pData.wStartDt = pData.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                    //}


                    actionType = 'U';
                }
                if (pStatus == 'R') {
                    wRejectUseID = pData.wFollowBy;
                    pData.wAuthBy = base.UpdateUserRid ?? 0;
                    actionType = 'U';
                }

                if (pStatus == 'C') {
                    pData.wStatus = pStatus;
                    pData.wEndDt = DateTime.UtcNow.AddHours(8);
                    actionType = 'U';
                }
                if (pStatus == 'S') {
                    wRejectUseID = pData.wFollowBy;
                    pData.wStatus = 'C';
                    pData.wEndDt = DateTime.UtcNow.AddHours(8);
                    actionType = 'U';
                }

                SetOperateTranStaffRt _rt = new SetOperateTranStaffRt();
                _rt.pGetOperateTranStaffLst = new GetOperateTranStaffResult[] { pData };
                _rt.pActionType = actionType;
                _rt.pMainCompNo = LoginInfo.wCompMainNo;
                SetOperateTranStaffRp _rtn = await __repositoryDb.SetOperateTranStaff(_rt);
                if (_rtn.msg == "OK") {
                    //__FollowStaffData.RowID = _rtn.wLst.FirstOrDefault().RowID ?? 0;
                    if (actionType == 'U' && pStatus != 'R' && pStatus != 'C' && pStatus != 'S') {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        // OP#2323 營運管理Dtl界面的TextBox改為手動輸入跟單員工
                        //  ParamOut = new Model.ShiftUserModel() { ShiftUserData = new OP_GetAllShiftUserResult() { wCNameField = pData.wFollowByCName } };
                        LoadData();
                        // PopupClose(true);
                        // base.Run_CloseCommand();
                    } else if (pStatus == 'C' || pStatus == 'P' || pStatus == 'R') {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        LoadData();
                    } else if (pStatus == 'S') {
                        OP_GetShiftUser_OperateFollow(false);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            }
        }
        #endregion 


    }
}
