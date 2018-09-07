using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Operate.ViewModel {
    public class OperateFollowViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            if (UcUnderPagerVM != null) {
                UcUnderPagerVM.PropertyChanged -= _UcUnderPagerVM_PropertyChanged;
                UcUnderPagerVM.Cleanup();
            }

            //_spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateFollowViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OPERATEFOLLOW;
            ModuleTitle = Lang.typeOPERATEFOLLOW_Core;
            TitleName = Lang.typeOPERATEFOLLOW_Core;
            base.Set_ViewModel();
        }


        private bool __isUnderBusy;
        public bool IsUnderBusy { get { return __isUnderBusy; } set { Set(() => IsUnderBusy, ref __isUnderBusy, value); } }

        private OperateDbRepository _repository = new OperateDbRepository();

        private string _SerachTextStaff;
        public string SerachTextStaff {
            get {
                return _SerachTextStaff;
            }
            set {
                Set(() => SerachTextStaff, ref _SerachTextStaff, value);
            }
        }

        private string _SerachTextTran;
        public string SerachTextTran {
            get {
                return _SerachTextTran;
            }
            set {
                Set(() => SerachTextTran, ref _SerachTextTran, value);
            }
        }
        private bool _CheckALL;
        public bool CheckALL {
            get {
                return _CheckALL;
            }
            set {
                Set(() => CheckALL, ref _CheckALL, value);
                if (OperateTranFollowListResult != null && OperateTranFollowListResult.Count > 0) {
                    foreach (var item in OperateTranFollowListResult) {
                        item.wIsCheck = value;
                    }
                }
            }
        }
        private ObservableCollection<GetFollowStaffLstResult> _OpFollowStaffListResult;
        public ObservableCollection<GetFollowStaffLstResult> OpFollowStaffListResult {
            get {
                return _OpFollowStaffListResult;
            }
            set {
                Set(() => OpFollowStaffListResult, ref _OpFollowStaffListResult, value);
            }
        }

        private ObservableCollection<GetOperateTranFollowLstResult> _OperateTranFollowListResult;
        public ObservableCollection<GetOperateTranFollowLstResult> OperateTranFollowListResult {
            get {
                return _OperateTranFollowListResult;
            }
            set {
                Set(() => OperateTranFollowListResult, ref _OperateTranFollowListResult, value);
            }
        }

        private ObservableCollection<MenuItemLocation> _MenuLst;
        public ObservableCollection<MenuItemLocation> MenuLst {
            get {
                //測試數據
                //return new ObservableCollection<MenuSour>() {
                //    new MenuSour() {
                //        Title = "澳門|星際",
                //        Children = new List<MenuSour>(){
                //        new MenuSour() { Title="澳門" ,
                //            Children = new List<MenuSour>(){
                //                new MenuSour() { Title="新葡京1" },
                //                new MenuSour() { Title="新葡京2" },
                //                new MenuSour() { Title="新葡京3" }
                //            }
                //        },
                //        new MenuSour() { Title="美國" ,
                //            Children = new List<MenuSour>(){
                //                new MenuSour() { Title="威尼斯人1" },
                //                new MenuSour() { Title="威尼斯人1" },
                //                new MenuSour() { Title="威尼斯人1" }
                //            }},
                //        new MenuSour() { Title="韓國" }
                //        }
                //    }
                //};
                return _MenuLst;

            }
            set { Set(() => MenuLst, ref _MenuLst, value); }
        }

        private RelayCommand<object> __locationMovementCommand;

        public RelayCommand<object> LocationMovementCommand {
            get {
                return __locationMovementCommand ??
                       (__locationMovementCommand =
                           new RelayCommand<object>(OnLocationMovementCommand, item => !IsBusy)
                       );
            }
        }

        private RelayCommand<object> __popPageCommand;

        public RelayCommand<object> PopPageCommand {
            get {
                return __popPageCommand ??
                       (__popPageCommand =
                           new RelayCommand<object>(OnPopPageCommand, item => !IsBusy)
                       );
            }
        }

        private RelayCommand<object> __cancelCommand;

        public RelayCommand<object> CancelCommand {
            get {
                return __cancelCommand ??
                       (__cancelCommand =
                           new RelayCommand<object>(OnCancelCommand, item => !IsBusy)
                       );
            }
        }

        private RelayCommand<object> __serachDataCommand;

        public RelayCommand<object> SerachDataCommand {
            get {
                return __serachDataCommand ??
                       (__serachDataCommand =
                           new RelayCommand<object>(OnSerachDataCommand, item => !IsBusy)
                       );
            }
        }




        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }


        private UcPagerViewModel _UcUnderPagerVM;

        public UcPagerViewModel UcUnderPagerVM {
            get {
                if (_UcUnderPagerVM == null) {
                    _UcUnderPagerVM = new UcPagerViewModel();
                    _UcUnderPagerVM.PropertyChanged += _UcUnderPagerVM_PropertyChanged;
                }
                return _UcUnderPagerVM;
            }
        }

        public override void Preload() {
            //if (ParamIn != null && ParamIn.bRt != null && (ParamIn.bRt as GetAgentListRt) != null) {
            //    GetAgentListRt _rt = (ParamIn.bRt as GetAgentListRt);
            //    //SearchPanelVM.wText1 = _rt.pAgentCode;
            //    _spvm.wText2 = _rt.pCName;
            //    Run_Base_Command(CommandLst.SearchCommand);
            //} 
            LoadMenuSource();
            _UcPagerVM.PageNum = 1;
            _UcUnderPagerVM.PageNum = 1;

            base.Preload();
        }

        //Command Function

        private void OnLocationMovementCommand(object pItem) {
            object[] pItems = (object[])pItem;
            MenuItemLocation ml = (MenuItemLocation)pItems[1];
            if (string.IsNullOrWhiteSpace(ml.ParentCode)) {
                return;
            }
            Check_ActionCodeProcess("LOCATION_MOVE", new ModelBase() { bData = pItem });
        }
        private void OnPopPageCommand(object pItem) {
            object[] pItems = (object[])pItem;
            string sType = pItems[0].ToString();
            switch (sType) {
                case "OperateTran":
                    string tranNo = (string)pItems[1];
                    CreatePopupCustom(typeof(View.Popup.PopupOperateTranFollowDtlView), this.FunctionCd, new ModelBase() { bRefNo = tranNo },
                                      false, ActionType.NONE, true, true, false);
                    break;
                case "FollowStaff":
                    CreatePopupCustom(typeof(View.Popup.PopupFollowStaffView),
                       this.FunctionCd,
                       new ModelBase() { bGuid = "", bActionType = ActionType.UPDATE },
                       true, ActionType.UPDATE, true, true, false, System.Windows.Controls.ScrollBarVisibility.Auto, Lang.btnStaff);
                    break;
                case "LocationMovement":
                    var checkTrans = OperateTranFollowListResult.Where(w => w.wIsCheck).ToList();
                    if (checkTrans.Count > 0) {

                    } else {

                    }
                    CreatePopupCustom(typeof(View.Popup.PopupOperateTranFollowMovementView),
                       this.FunctionCd,
                       new ModelBase() { bGuid = "", bActionType = ActionType.UPDATE },
                       true, ActionType.UPDATE, true, true, false, System.Windows.Controls.ScrollBarVisibility.Auto, Lang.txtOpTranFollowMovement);
                    break;
            }


        }
        private void OnCancelCommand(object pItem) {
            object[] pItems = (object[])pItem;
            string sType = pItems[0].ToString();
            string rowId = pItems[1].ToString();
            if (sType == "CancelFollowStaff") {
                Check_ActionCodeProcess("CANCEL_STAFF", new ModelBase() { bRowID = 0, bData = "" });
            } else {
                Check_ActionCodeProcess("CANCEL_FOLLOW", new ModelBase() { bRowID = 0, bData = "" });
            }
        }
        private void OnSerachDataCommand(object pItem) {
            object[] pItems = (object[])pItem;
            string sType = pItems[0].ToString();
            string serachStr = pItems[1].ToString();
            if (sType == "SerachFollowStaff") {
                LoadFollowStaff();
            } else {
                LoadOperateTranFollow();
            }
        }
        public override void Run_AddCommand() {
            //ModelBase _param = new EditAgentMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I', Key = "NewStore" };
            // CreatePageAgentDtl(_param);
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            //if (_spvm != null) {
            //    _spvm.Reset();
            //    SetInitSearchPanel();
            //}
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = _spvm.GetSearchStr();
            //__PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_Base_Command(CommandLst.SearchCommand);
        }

        #region Function

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadFollowStaff();
                    break;
            }
        }

        //_UcUnderPagerVM_PropertyChanged
        void _UcUnderPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadOperateTranFollow();
                    break;
            }
        }

        private async void LoadFollowStaff() {
            //測試數據
            //OpFollowStaffListResult = new ObservableCollection<GetFollowStaffLstResult>() {
            //        new GetFollowStaffLstResult() { wDate=DateTime.Now, wShift=1, wFollowByCName="陳小文", wDutyLocation="澳門|威尼斯人", wStatus="O", wRemark="未上班"
            //          , wRefNo="YAT00001,YAT00002,YAT00003,"},
            //        new GetFollowStaffLstResult() { wDate=DateTime.Now, wShift=2, wFollowByCName="陳小文", wDutyLocation="香港|威尼斯人",  wStatus="A", wRemark="7：50 已上班"
            //          , wRefNo="YAT00001,YAT00002,"},
            //        new GetFollowStaffLstResult() { wDate=DateTime.Now, wShift=3, wFollowByCName="陳小文", wDutyLocation="澳門|威尼斯人", wStatus="F", wRemark=""
            //        , wRefNo="YAT00001,YAT00002,"},
            //        new GetFollowStaffLstResult() { wDate=DateTime.Now, wShift=4, wFollowByCName="陳小文", wDutyLocation="泰國|太陽城",  wStatus="A", wRemark=""
            //        , wRefNo="YAT00001,YAT00002,YAT00003,"},
            //        new GetFollowStaffLstResult() { wDate=DateTime.Now, wShift=1, wFollowByCName="陳小文", wDutyLocation="澳門|威尼斯人", wStatus="O", wRemark=""
            //        , wRefNo="YAT00001,YAT00002,YAT00003,"},
            //        new GetFollowStaffLstResult() { wDate=DateTime.Now, wShift=2, wFollowByCName="陳小文", wDutyLocation="澳門|威尼斯人",  wStatus="O", wRemark=""
            //        , wRefNo="YAT00001,YAT00002,"},
            //    };
            //_UcPagerVM.RecordCount = OpFollowStaffListResult.Count;


            try {
                IsBusy = true;
                if (OpFollowStaffListResult != null) {
                    OpFollowStaffListResult.Clear();
                }
                GetFollowStaffLstRt _rt = new GetFollowStaffLstRt();
                _rt.pFilterStr = SerachTextStaff;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                _rt.bSort = _UcPagerVM.SortParam;
                GetFollowStaffLstRp _a = await _repository.GetFollowStaffLst(_rt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        OpFollowStaffListResult = new ObservableCollection<GetFollowStaffLstResult>(_a.wLst);
                        _UcPagerVM.RecordCount = OpFollowStaffListResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadOperateTranFollow() {
            //測試數據
            //var lis = new List<GetOperateTranFollowListResult>(){
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00001", wHasReject = "Y", wHasNewOpTableHis = "N", wDutyLocation="澳門 | 威尼斯人", wCurDateTime= DateTime.Now.AddHours(-1), wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="A"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00002", wHasReject = "N", wHasNewOpTableHis = "Y", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now, wFollowStatus="UN_ASSIGN",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="B"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00003", wHasReject = "N", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now, wFollowStatus="ALL_REJECT",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="L", wAssignMode="MANUAL", wGroupNo="C"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00004", wHasReject = "Y", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now.AddHours(0.5), wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="1"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00005", wHasReject = "N", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now, wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="1"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00006", wHasReject = "N", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now.AddHours(1), wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="1"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00007", wHasReject = "Y", wHasNewOpTableHis = "Y", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now, wFollowStatus="ACCEPT",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="D"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00008", wHasReject = "N", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now, wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="2"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00009", wHasReject = "N", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now.AddHours(3), wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="E"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00010", wHasReject = "N", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now, wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="2"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00011", wHasReject = "N", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now, wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="3"  },
            //        new GetOperateTranFollowListResult(){ wOperateTranNo="YAT00012", wHasReject = "N", wHasNewOpTableHis = "N", wDutyLocation="澳門|威尼斯人", wCurDateTime= DateTime.Now.AddHours(2), wFollowStatus="OS",wOpFollowCName="陳小文", wOpMoveFollowCName="陳大文", wStatus="O", wAssignMode="AUTO", wGroupNo="3"  },
            //    };
            try {
                IsUnderBusy = true;
                if (OperateTranFollowListResult != null) {
                    OperateTranFollowListResult.Clear();
                }
                GetOperateTranFollowLstRt _rt = new GetOperateTranFollowLstRt();
                _rt.pFilterStr = SerachTextTran;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                _rt.bSort = _UcPagerVM.SortParam;
                GetOperateTranFollowLstRp _a = await _repository.GetOperateTranFollowLst(_rt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        //OperateTranFollowListResult = new ObservableCollection<GetOperateTranFollowLstResult>(_a.wLst);
                        _UcUnderPagerVM.RecordCount = _a.wLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                    } else {
                        _UcUnderPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
                var lis = _a.wLst;
                if (_UcUnderPagerVM.RecordCount > 0) {
                    var lisGroup = lis.GroupBy(g => g.wGroupNo).Select(s => new { wGroupNo = s.Key, Count = s.Count() }).ToList();
                    //if (UcUnderPagerVM.SortParam.Contains("DESC")) {
                    //    lis = lis.OrderByDescending(o => o.wCurDateTime).ToList();
                    //} else {
                    //    lis = lis.OrderBy(o => o.wCurDateTime).ToList();
                    //}

                    foreach (var item in lisGroup) {
                        var grpLis = lis.Where(w => w.wGroupNo == item.wGroupNo).ToList();
                        if (item.Count == 1) {
                            grpLis[0].wIsGroup = false;
                            grpLis[0].wIsShowButton = Visibility.Visible;
                            continue;
                        }
                        for (int i = 0; i < grpLis.Count; i++) {
                            grpLis[i].wIsGroup = true;
                            if (i == 0) {
                                grpLis[i].wIsShowButton = Visibility.Visible;
                            } else {
                                grpLis[i].wIsShowButton = Visibility.Collapsed;
                            }
                        }
                    }
                    bool aIndex = false;
                    foreach (var item in lis) {
                        if (!item.wIsGroup) {
                            item.wAlternationIndex = aIndex;
                        } else {
                            var wgroup = lisGroup.Where(w => w.wGroupNo == item.wGroupNo).FirstOrDefault();
                            if (wgroup == null) {
                                continue;
                            } else {
                                lis.Where(w => w.wGroupNo == item.wGroupNo).ToList().ForEach(f => f.wAlternationIndex = aIndex);
                                lisGroup.Remove(wgroup);
                            }
                        }
                        aIndex = !aIndex;
                    }
                    OperateTranFollowListResult = new ObservableCollection<GetOperateTranFollowLstResult>(lis);
                } else {
                    OperateTranFollowListResult = new ObservableCollection<GetOperateTranFollowLstResult>();
                }
            } finally {
                IsUnderBusy = false;
            }
            //if (AgentResult != null) {
            //    try {
            //        IsUnderBusy = true;
            //        GetAgentListRt _upderRt = new GetAgentListRt();
            //        _upderRt.bIp = string.Empty;
            //        _upderRt.bUsrId = LoginInfo.wUserId;
            //        _upderRt.bToken = string.Empty;
            //        _upderRt.bPageSize = _UcUnderPagerVM.PageSize;
            //        _upderRt.bPageNum = _UcUnderPagerVM.PageNum;

            //        _upderRt.pAgentCodeIn = AgentResult.wAgentCodeIn;
            //        _upderRt.pShowLevel = "";
            //        _upderRt.pStype = "0";
            //        _upderRt.pAgentCode = "";
            //        _upderRt.pTel = "";
            //        _upderRt.pCName = "";
            //        _upderRt.bUserLineGrp = "";
            //        _upderRt.pType = "1";
            //        //if (AgentUnderListResult != null) {
            //        //    AgentUnderListResult.Clear();
            //        //    _UcUnderPagerVM.RecordCount = 0;
            //        //}
            //        GetAgentListRp _a = await _repository.GetAgentList(_upderRt);
            //        if (_a.msg == "OK") {
            //            if (_a.wRecordCount > 0) {
            //                AgentUnderListResult = new ObservableCollection<GetAgentListResult>(_a.wLst);
            //                _UcUnderPagerVM.RecordCount = _a.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            //            } else {
            //                if (AgentUnderListResult != null) {
            //                    AgentUnderListResult.Clear();
            //                }
            //                _UcUnderPagerVM.RecordCount = 0;

            //            }
            //        } else {
            //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
            //        }
            //    } finally {
            //        IsUnderBusy = false;
            //    }
            //}
        }

        private async void LoadMenuSource() {
            var _rt = new OP_GetValue_GetOperateLocationGrpLstRt() {
                pTitleField = "",
                pActiveField = 'Y',
                pTypeField = "OPERATELOCATION",
                bPageNumField = 1,
                bPageSizeField = 99999
            };
            var _rp = await _repository.OP_GetValue_GetOperateLoacationGrpLst(_rt);
            var _rpMapping = _repository.GetOperateLocationMapping(new GetOperateLocationMappingRt() { pLoacationGrpRid = null });
            var _rpLoacationDtl = await _repository.GetOperateLoacationGrpDtl(new GetOperateLocationMappingRt() { pLoacationGrpRid = null, bPageNum = 1, bPageSize = 99999 });
            if (_rp.msg == "OK" && _rpMapping.msg == "OK" && _rpLoacationDtl.msg == "OK") {
                var head = new MenuItemLocation() { Title = "", Code = "", Children = new List<MenuItemLocation>() };
                var menuLst = new List<MenuItemLocation>();
                menuLst.Add(head);
                foreach (var item in _rp.wLst) {
                    var location = new MenuItemLocation() {
                        Code = item.wCodeField,
                        Title = item.wTitleField,
                        Children = new List<MenuItemLocation>()
                    };
                    head.Children.Add(location);
                    var childMap = _rpMapping.wLst.Where(w => w.wLocationGrpRid == item.rowIDField).ToList();
                    foreach (var map in childMap) {
                        var side = _rpLoacationDtl.wLst.Where(w => w.wCodeField == map.wPlaceCode).FirstOrDefault();
                        if (side != null) {
                            location.Children.Add(new MenuItemLocation() {
                                Code = side.wCodeField,
                                Title = side.wTitleField,
                                ParentCode = item.wCodeField,
                                ParentTitle = item.wTitleField,
                            });
                        }
                    }
                }
                MenuLst = new ObservableCollection<MenuItemLocation>(menuLst);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pActionType == "CANCEL_STAFF") {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                }
            } else if (pActionType == "CANCEL_FOLLOW") {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                }
            } else if (pActionType == "LOCATION_MOVE") {
                var ret = CreatePopupCustom(typeof(View.Popup.PopupChangeLocationView), this.FunctionCd, new ModelBase() { bData = pParam.bData, bActionType = ActionType.UPDATE },
                                       false, ActionType.UPDATE, true, true, false);
                //var ret = CreatePopup(typeof(View.Popup.PopupChangeLocationView).Module.Name,
                //   typeof(View.Popup.PopupChangeLocationView).FullName,
                //   "", new ModelBase() { bData = pParam.bData, bActionType = ActionType.UPDATE },
                //   false, ActionType.UPDATE);
                if (ret) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }
            }
        }


        #endregion

    }
}
