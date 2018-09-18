using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {
    public class FollowStaffViewModel : Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FollowStaffViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        #endregion private properties
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PLACE_FOLLOWSTAFF;
            ModuleTitle = Lang.typePLACE_FOLLOWSTAFF_Core;
            TitleName = Lang.typePLACE_FOLLOWSTAFF_Core;

            var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/icoUpload.png", UriKind.Relative);
            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSource);
            LabelExt1 = Lang.global_txtShiftCut;
            Ext1ActionType = "SHIFTCUT";
            base.Set_ViewModel();
        }

        #region Constructor
        public FollowStaffViewModel(IPlaceRepository repository) {
            __repository = repository;
        }
        #endregion
        #region properties
        private ObservableCollection<GetCustWinLossStaffResult> __FollowStaffResult;
        public ObservableCollection<GetCustWinLossStaffResult> FollowStaffResult {
            get { return __FollowStaffResult; }
            set { Set(() => FollowStaffResult, ref __FollowStaffResult, value); }
        }

        private GetCustWinLossStaffResult __CustWinLossStaffData;

        public GetCustWinLoss_PLACEResult CustWinLossData { get; set; }

        private bool __IsSwitchShift = false;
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

        private long? wRejectUseID;
        #endregion

        #region public functions
        public override void Preload() {
            if (ParamIn != null && ParamIn.bData is GetCustWinLoss_PLACEResult) {
                CustWinLossData = (GetCustWinLoss_PLACEResult)ParamIn.bData;
            } else if (ParamIn.bData is GetCustWinLossTranByCompResult) {
                CustWinLossData = ParamIn.bData.CastWithPropertyNames<GetCustWinLoss_PLACEResult>();
            }
            LoadData();

            base.Preload();
        }
        #endregion

        #region private functions
        private async void LoadData() {
            try {
                IsBusy = true;
                GetCustWinLossStaffRt _rt = new GetCustWinLossStaffRt();
                _rt.pCustWinLossTranRID = CustWinLossData.RowID;
                GetCustWinLossStaffRp _a = await __repository.GetCustWinLossStaffAsync(_rt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        FollowStaffResult = new ObservableCollection<GetCustWinLossStaffResult>(_a.wLst);
                    } else {
                        if (FollowStaffResult != null) {
                            FollowStaffResult.Clear();
                        } else {
                            FollowStaffResult = new ObservableCollection<GetCustWinLossStaffResult>();
                            GetShiftUser_PlaceFollow(false);
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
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
            GetShiftUser_PlaceFollow(false);
        }

        public override void Run_SearchCommand() {
            OnShiftUserLstCommand();
        }

        public override void Run_Ext1Command() {
            GetShiftUser_PlaceFollow(true);
            base.Run_Ext1Command();
        }

        private async void GetShiftUser_PlaceFollow(bool isSwitchShift) {
            __IsSwitchShift = isSwitchShift;
            if (FollowStaffResult.Where(s => s.wStatus == 'P').Count() > 0) {
                ShowMessage(DialogType.Information, Lang.wFollowStaff + Lang.global_txtHasPeddingFollowStaff);
            } else if (FollowStaffResult.Where(s => s.wStatus == 'S').Count() > 0) {
                ShowMessage(DialogType.Information, Lang.wFollowStaff + Lang.global_txtShiftCutAlready);
            } else {
                try {
                    IsBusy = true;
                    GetShiftUser_PlaceFollowRt _rt = new GetShiftUser_PlaceFollowRt();
                    _rt.pCompNo = CustWinLossData.wCompNo;
                    _rt.pDeptCode = "FRONT";
                    _rt.pDate = DateTime.UtcNow.AddHours(8).Date;
                    _rt.pShift = LoginInfo.wInputShift.First();
                    _rt.pSetDateTime = DateTime.UtcNow.AddHours(8);
                    _rt.pRejectUseID = wRejectUseID ?? 0;
                    GetShiftUser_PlaceFollowRp _a = await __repository.GetShiftUser_PlaceFollow(_rt);
                    if (_a.msg == "OK") {
                        if (_a.wRecordCount > 0) {
                            GetShiftUser_PlaceFollowResult newFollowStaffResult = _a.wLst.FirstOrDefault();
                            __CustWinLossStaffData = new GetCustWinLossStaffResult();
                            __CustWinLossStaffData.wFollowBy = newFollowStaffResult.wUserRID;
                            __CustWinLossStaffData.wCName = newFollowStaffResult.wCName;
                            __CustWinLossStaffData.wCustWinLossTranRID = CustWinLossData.RowID;
                            __CustWinLossStaffData.wUpdDt = DateTime.UtcNow.AddHours(8);
                            __CustWinLossStaffData.wStatus = 'P';
                            SetData(__CustWinLossStaffData, __CustWinLossStaffData.wStatus);
                            //FollowStaffResult.Add(__CustWinLossStaffData);
                        } else {
                            //if (FollowStaffResult != null) {
                            //    FollowStaffResult.Clear();
                            //}
                            ShowMessage(DialogType.Information, Lang.global_msgNoAvaibleFollower);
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
            var obj = (GetCustWinLossStaffResult)pRecord;
            Check_ActionCodeProcess("APPROVEDATA", new ModelBase() {
                bData = obj,
                bActionType = ActionType.EDIT
            });
        }

        private void RejectData(object pRecord) {
            var obj = (GetCustWinLossStaffResult)pRecord;
            if (String.IsNullOrEmpty(obj.wRemark))
                ShowMessage(DialogType.Error, Lang.txtMsgInfoPlsInput + Lang.global_txtRemark);
            else {
                Check_ActionCodeProcess("REJECT", new ModelBase() {
                    bData = obj,
                    bActionType = ActionType.EDIT
                });
            }
        }

        private void OnShiftUserLstCommand() {
            string pRtnToken = "IOURefNo";
            Messenger.Default.Register<Base.Model.PopupReturnMessage>(this, pRtnToken, m => {
                Messenger.Default.Unregister<Base.Model.PopupReturnMessage>(this, pRtnToken);

                if (m.pResult == PopupResultType.Success) {
                    __CustWinLossStaffData = new GetCustWinLossStaffResult();
                    __CustWinLossStaffData.wFollowBy = ((RollsMary.Place.Model.ShiftUserModel)m.pResultModel).ShiftUserData.wUserRID;
                    __CustWinLossStaffData.wCName = ((RollsMary.Place.Model.ShiftUserModel)m.pResultModel).ShiftUserData.wCName;
                    __CustWinLossStaffData.wCustWinLossTranRID = CustWinLossData.RowID;
                    __CustWinLossStaffData.wUpdDt = DateTime.UtcNow.AddHours(8);
                    __CustWinLossStaffData.wStatus = 'P';
                    SetData(__CustWinLossStaffData, __CustWinLossStaffData.wStatus);
                }
            });

            ActionType _actionType = ActionType.SEARCH;
            if (FollowStaffResult.Where(s => s.wStatus == 'P').Count() > 0) {
                _actionType = ActionType.SEARCH;
            } else {
                _actionType = ActionType.INSERT;
            }
            //ShowMessage(DialogType.Information, Lang.wFollowStaff + Lang.global_txtHasPeddingFollowStaff);

            CreatePopup(typeof(ShiftUserLstView), pRtnToken, new ModelBase() { bFunctionCd = FunctionCd, bData = CustWinLossData.wCompNo, bActionType = _actionType }, true, ActionType.SEARCH);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Save
            //CreatePageAgentRoveDtl(pParam);
            if (pParam != null && pParam.bData is GetCustWinLossStaffResult) {
                if (pActionType == "APPROVEDATA")
                    SetData(pParam.bData as GetCustWinLossStaffResult, 'O');
                if (pActionType == "REJECT")
                    SetData(pParam.bData as GetCustWinLossStaffResult, 'R');
            }
        }

        private async void SetData(GetCustWinLossStaffResult pData, char pStatus) {
            if (pData != null) {
                pData.wUpdDt = DateTime.UtcNow.AddHours(8);
                pData.wStatus = pStatus;
                char actionType = 'I';
                if (pStatus == 'O') {
                    if (pData.wFollowBy == base.UpdateUserRid) {
                        pData.wStartDt = pData.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                    } else {
                        ShowMessage(DialogType.Error, Lang.typePLACE_FOLLOWSTAFF_Core + Lang.txtError);
                        pData.wStatus = 'P';
                        return;
                    }
                    actionType = 'U';
                }
                if (pStatus == 'R') {
                    wRejectUseID = pData.wFollowBy;
                    pData.wAuthBy = base.UpdateUserRid ?? 0;
                    actionType = 'U';
                }
                SetCustWinLossStaffRt _rt = new SetCustWinLossStaffRt();
                _rt.pData = pData;
                _rt.bActionType = actionType;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetCustWinLossStaffRp _rtn = await __repository.SetCustWinLossStaff(_rt);
                if (_rtn.msg == "OK") {
                    //20170726 Task #35629 RollsMary auto refresh
                    SetQuickTranRequestWithLoginUsrRp _rp = await __repository.SetQuickTranRequestWithLoginUsrAsync(new SetQuickTranRequestWithLoginUsrRt() { pCompNo = LoginInfo.wCompNo, pUsrRIDLst = new long[] { base.UpdateUserRid ?? 0 }, bActionType = 'I', bMainCompNo = LoginInfo.wCompMainNo });
                    //__CustWinLossStaffData.RowID = _rtn.wLst.FirstOrDefault().RowID ?? 0;
                    if (actionType == 'U' && pStatus != 'R') {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                    } else {
                        LoadData();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            }
        }
        #endregion
    }
}
