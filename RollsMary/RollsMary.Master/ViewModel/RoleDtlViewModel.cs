using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.Helpers;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading;
using System.Windows;
using System.Windows.Controls;




namespace RollsMary.Master.ViewModel {
    public class RoleDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoleDtlViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        private int __expandAdded = 0;
        /// <summary>
        /// IsHasTree的，是否Hidden Sub tree，即不顯示Tree的圖標
        /// </summary>
        private bool __IsHiddenSubTree = false;
        /// <summary>
        /// 是否默認展開Tree
        /// </summary>
        private bool __IsDefaultExpendTree = false;
        private string __SearchRole = string.Empty;
        private bool __SearchIsOnlyShowSelected = false;
        private string __SearchRootRole = string.Empty;
        private string __SearchActionType = string.Empty;

        //是否初始化SearchPanel的Data
        private bool __isInitSearchPanelData = false;
        /// <summary>
        /// this role ref
        /// </summary>
        private int __functionRefRecord = -1;
        #endregion

        #region Constructor
        public RoleDtlViewModel(IMasterRepository repository) {
            _repository = repository;
            OpenCloseCommand = new RelayCommand<FunctionRowItemModel>(OnOpenCloseCommand);
            OpenRoleFunctionItemCommand = new RelayCommand<FunctionRowItemModel>(OnOpenRoleFunctionItem);
            OpenRoleActionItemCommand = new RelayCommand<FunctionColumnActionTypeModel>(OnOpenRoleActionItem);
        }
        #endregion

        #region getters and setters

        private GetRole_ByRowIDResult _RoleResult;

        public GetRole_ByRowIDResult RoleResult {
            get { return _RoleResult; }
            set { Set(() => RoleResult, ref _RoleResult, value); }
        }

        public List<UcCompanyModel> CompanyResult {
            get {
                return Share.Global.SysInfo.UcCompany.ToList();
            }
        }

        private ObservableCollection<FunctionRowItemModel> _FunctionItemList;

        public ObservableCollection<FunctionRowItemModel> FunctionItemList {
            get { return _FunctionItemList; }
            set {
                Set(() => FunctionItemList, ref _FunctionItemList, value);

            }
        }

        private ObservableCollection<FunctionRowItemModel> _FilterFunctionItemList;
        public ObservableCollection<FunctionRowItemModel> FilterFunctionItemList {
            get { return _FilterFunctionItemList; }
            set {
                Set(() => FilterFunctionItemList, ref _FilterFunctionItemList, value);

            }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wRoleCd, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 2, pCheckBox_Text = Lang.txtOnlyShowSelected, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pVisibility = true,
                        pSeq = 5,
                        pUcList_ItemList = new List<Option>(),
                        pUcList_ItemListName = Lang.txtRoleRoot,
                        pParentPanel = ParentPanel.NormalPanel

                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pVisibility = true,
                        pSeq = 6,
                        pUcList_ItemList = new List<Option>(),
                        pUcList_ItemListName = Lang.txtIncludeActionType,
                        pParentPanel = ParentPanel.NormalPanel

                    });
                }
                return _spvm;
            }
        }

        private ObservableCollection<FunctionRowItemModel> _FunctionTitle;

        public ObservableCollection<FunctionRowItemModel> FunctionTitle {
            get { return _FunctionTitle; }
            set { Set(() => FunctionTitle, ref _FunctionTitle, value); }
        }

        private bool _wIsSelectVisAll = false;

        public bool wIsSelectVisAll {
            get { return _wIsSelectVisAll; }
            set {
                Set(() => wIsSelectVisAll, ref _wIsSelectVisAll, value);
                foreach (var item in FunctionItemList) {
                    item.wIsSelectRowAll = wIsSelectVisAll;

                }
            }
        }

        private long _CloneRoleRid = -1;

        public long CloneRoleRid {
            get { return _CloneRoleRid; }
            set {
                //新增
                if ((((EditRoleMessage)ParamIn).pActionType == 'I')) {
                    Set(() => CloneRoleRid, ref _CloneRoleRid, value);
                } else {
                    //修改
                    if (value == -1) {
                        Set(() => CloneRoleRid, ref _CloneRoleRid, value);
                    } else {
                        string _cloneRoleTitle = RoleList.Where(s => s.wRoleRid == _CloneRoleRid).Select(s => s.wTitle).FirstOrDefault() ?? "";
                        if (MessageBox.Show(string.Format(Lang.global_txtAskConfirmCloneRole, _cloneRoleTitle, RoleResult.wTitle), Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                            Set(() => CloneRoleRid, ref _CloneRoleRid, value);
                            string _cloneRoleCd = RoleList.Where(s => s.wRoleRid == _CloneRoleRid).Select(s => s.wRoleCd).FirstOrDefault() ?? "";
                            LoadRoleFunction(_CloneRoleRid, _cloneRoleCd);
                        } else {
                            _CloneRoleRid = -1;
                            RaisePropertyChanged("CloneRoleRid");

                        }
                    }
                }

            }
        }


        public bool IsEnable {
            get {
                if ((EditRoleMessage)ParamIn == null) {
                    return false;
                }
                return ((EditRoleMessage)ParamIn).pActionType == 'I';
            }
        }

        public bool IsAddNew {
            get {
                if ((EditRoleMessage)ParamIn == null) {
                    return true;
                }
                return ((EditRoleMessage)ParamIn).pActionType == 'I';
            }
        }

        public bool IsVisClone {
            get { return IsAddNew; }
        }

        private List<GetRoleFunctionList_ByRoleCdResult> _RoleFunctionList;


        private List<string> _ActionTypeList;

        public List<string> ActionTypeList {
            get { return _ActionTypeList; }
            set { Set(() => ActionTypeList, ref _ActionTypeList, value); }
        }

        private List<string> _OtherActionTypeList;

        public List<string> OtherActionTypeList {
            get { return _OtherActionTypeList; }
            set { Set(() => OtherActionTypeList, ref _OtherActionTypeList, value); }
        }

        private ObservableCollection<GetRoleList_ByCompNoResult> _RoleList;

        public ObservableCollection<GetRoleList_ByCompNoResult> RoleList {
            get { return _RoleList; }
            set { Set(() => RoleList, ref _RoleList, value); }
        }

        private UcListViewModel _UcListVM;
        public UcListViewModel UcListVM {
            get {
                if (_UcListVM == null) {
                    _UcListVM = new UcListViewModel() { ItemList = Share.Global.OptionLst.ReadCardOrActCodeOptLst.Options, ItemListName = Lang.txtCheckUserActionMode };
                }
                return _UcListVM;
            }
        }

        #endregion getters and setters

        #region "Command"
        //Command Function
        public RelayCommand<FunctionRowItemModel> OpenCloseCommand { get; set; }

        public RelayCommand<FunctionRowItemModel> OpenRoleFunctionItemCommand { get; set; }

        public RelayCommand<FunctionColumnActionTypeModel> OpenRoleActionItemCommand { get; set; }

        private RelayCommand<object> __checkEnCommand;
        public RelayCommand<object> CheckEnCommand {
            get { return __checkEnCommand ?? (__checkEnCommand = new RelayCommand<object>(OnCheckEnData)); }
        }

        #endregion "Command"

        #region public function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLEDTL;
            SetDtlTitleName(Lang.txtRoleDtl);
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            RaisePropertyChanged("IsEnable");
            RaisePropertyChanged("IsAddNew");
            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            ResetSearchData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {

            SearchData();
            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            OnExportExcel();
            base.Run_ExportCommand();
        }

        public override bool Before_ExportCommand() {

            return base.Before_ExportCommand();
        }

        public override bool Before_SaveCommand() {
            if (RoleResult.wRoleCd == null || RoleResult.wTitle == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            if (!new Regex(@"^[\x00-\x7F]+$").IsMatch(RoleResult.wRoleCd)) {
                ShowMessage(DialogType.Caution, Lang.txtMsgOnlyEnglishCharacterAllowed);
                return false;
            }

            //2019-12-13 OP#35774, 權限加停用,有用戶使用情況下不能停用
            if (((EditRoleMessage)ParamIn).pActionType == 'U' && RoleResult.wStatus == 'T' && RoleResult.wUserCount > 0) {
                ShowMessage(DialogType.Warning, Lang.msgErrorRoleUserCount);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override bool Before_DelCommand() {
            if (((EditRoleMessage)ParamIn).pActionType == 'U' && RoleResult.wUserCount > 0) {
                ShowMessage(DialogType.Warning, Lang.msgErrorRoleUserCountDel);
                return false;
            }

            return base.Before_DelCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            SaveData('D');
            base.Run_DelCommand();
        }
        #endregion public function

        #region private Function

        private async void LoadData() {
            //RoleList_ByCompNo
            GetRoleList_ByCompNoRp _rpRole = await _repository.GetRoleList_ByCompNo(
                    new GetRoleList_ByCompNoRt() { pCompNo = LoginInfo.wCompNo, pLineGrp = LoginInfo.wLineGrp, bCageCodeIn = LoginInfo.wCageCodeIn });

            if (_rpRole.msg == "OK") {
                List<GetRoleList_ByCompNoResult> _roleList = new List<GetRoleList_ByCompNoResult>(_rpRole.wLst.OrderBy(s => s.wTitle));
                GetRoleList_ByCompNoResult _select = new GetRoleList_ByCompNoResult() { wRoleRid = -1, wRoleCd = "", wTitle = Lang.statusPlsSelect };
                _roleList.Insert(0, _select);
                RoleList = new ObservableCollection<GetRoleList_ByCompNoResult>(_roleList);

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpRole.msg);
            }

            if (((EditRoleMessage)ParamIn).pActionType == 'I') {
                RoleResult = new GetRole_ByRowIDResult() { wCompNo = LoginInfo.wCompNo, wCageCodeIn = LoginInfo.wCageCodeIn, wStatus = 'A' };
                UcListVM.SelectedItem = UcListVM.ItemList.Where(p => p.Key == "1").FirstOrDefault();

                Set_CommandEnable(CommandLst.DelCommand, false);
            } else {
                GetRole_ByRowIDRp _u = await _repository.GetRole_ByRowId((ParamIn == null) ? -1 : ((EditRoleMessage)ParamIn).RowId);
                RoleResult = _u.wLst;
                if (RoleResult.wCheckActionMode == '1') {
                    UcListVM.SelectedItem = UcListVM.ItemList.Where(p => p.Key == "1").FirstOrDefault();
                } else if (RoleResult.wCheckActionMode == '2') {
                    UcListVM.SelectedItem = UcListVM.ItemList.Where(p => p.Key == "2").FirstOrDefault();
                } else {
                    UcListVM.SelectedItem = null;
                }
                LoadRoleFunction(RoleResult.RowID, RoleResult.wRoleCd);
            }

        }


        private async void SaveData(char? bActionType = null) {
            RoleResult.wUpdBy = base.UpdateUserRid ?? 0;
            RoleResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            RoleResult.wCheckActionMode = UcListVM.SelectedItem == null ? ' ' : ((UcListVM.SelectedItem.Key ?? "").FirstOrDefault());
            if ((((EditRoleMessage)ParamIn).pActionType == 'I')) {
                RoleResult.wCrtDt = DateTime.UtcNow.AddHours(8);
                RoleResult.wCrtBy = RoleResult.wUpdBy;
                RoleResult.wLineGrp = LoginInfo.wLineGrp;
                RoleResult.wCloneRoleRid = _CloneRoleRid;
            }
            bActionType = (bActionType == null) ? ((EditRoleMessage)ParamIn).pActionType : bActionType.Value;
            SetBaseRp _rtn = await _repository.SetRole(new List<GetRole_ByRowIDResult>() { RoleResult }, bActionType.Value);
            if (_rtn.msg == "OK") {
                RoleResult.RowID = _rtn.ReturnRowID;
                ((EditRoleMessage)ParamIn).pActionType = 'U';
                RaisePropertyChanged("IsEnable");
                RaisePropertyChanged("IsAddNew");
                if (_RoleFunctionList != null && _RoleFunctionList.Count() > 0 && bActionType != null) {
                    foreach (var item in FunctionItemList) {
                        string _cd = item.wFunctionCd;
                        foreach (var _type in item.ActionTypeList) {
                            if (_type.wIsShow) {
                                UpdateRoleFunctionList(_cd, item.wParentCd, _type.wActionType, _type.wIsChecked);
                            }
                        }
                        foreach (var _type in item.OtherActionTypeList) {
                            UpdateRoleFunctionList(_cd, item.wParentCd, _type.wActionType, _type.wIsChecked);
                        }

                    }
                    //var s = FunctionItemList.Where(x => x.ActionTypeList.Any(y=>y.wIsChecked)).ToList();
                    //var v = _RoleFunctionList.Where(x => x.wRoleStatus == 'A').ToList();
                    string _rtn2 = await _repository.SetRoleFunction_ByList(_RoleFunctionList, LoginInfo.wCompNo, LoginInfo.wCageCodeIn, RoleResult.RowID, RoleResult.wRoleCd);
                    if (_rtn2 == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand();
                        LoadRoleFunction(RoleResult.RowID, RoleResult.wRoleCd);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn2, Thread.CurrentThread.CurrentUICulture));

                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    //Run_CloseCommand();
                    LoadRoleFunction(RoleResult.RowID, RoleResult.wRoleCd);
                }


            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.ResourceManager.GetString(_rtn.msg, Thread.CurrentThread.CurrentUICulture));

            }
        }
        //GetRoleFunctionList_ByRoleCdRp
        private async void LoadRoleFunction(long pRoleRid, string pRoleCd) {
            IsBusy = true;
            try {
                GetRoleFunctionList_ByRoleCdRp _u = await _repository.GetRoleFunctionList_ByRoleCd(pRoleRid, pRoleCd);
                if (_u.msg == "OK") {
                    _RoleFunctionList = new List<GetRoleFunctionList_ByRoleCdResult>(_u.wLst);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    IsBusy = false;
                    return;
                }
                CloneRoleRid = -1;
                //"MENU", "RESET", "SEARCH"
                ActionTypeList = RoleUtil.GetActionTypeList;
                OtherActionTypeList = RoleUtil.GetOtherActionTypeList(_RoleFunctionList);
                //AGENT,ROOT, 1 / AGENTDTL,AGENT,2  
                FunctionItemList = new ObservableCollection<FunctionRowItemModel>(RoleUtil.GetFunctionItem(_RoleFunctionList, ActionTypeList, OtherActionTypeList));
                // FilterFunctionItemList = new ObservableCollection<FunctionRowItemModel>(_FunctionItemList.Where(c => c.IsHidden == false));
                int _sort = 0;
                foreach (var item in FunctionItemList) {
                    item.wListSort = _sort;
                    if (item.wParentCd == "ROOT") {
                        item.IsHasExpend = IsHasExpend(item, FunctionItemList);
                    }
                    _sort++;
                }


                FunctionTitle = new ObservableCollection<FunctionRowItemModel>();
                ObservableCollection<FunctionColumnActionTypeModel> _titleColumns = new ObservableCollection<FunctionColumnActionTypeModel>();
                foreach (var item in ActionTypeList) {
                    _titleColumns.Add(new FunctionColumnActionTypeModel() { wActionType = item });
                }
                FunctionTitle.Add(new FunctionRowItemModel() { wFunctionCd = "", ActionTypeList = _titleColumns });
                SearchFunctionItemList();
            } finally {
                IsBusy = false;
            }
            UpdateRefNum();
        }


        private async void UpdateRefNum() {

            GetFunction_RefNumByRoleRp _rp = await _repository.GetFunction_RefNumByRole(
                            new GetFunction_RefNumByRoleRt() {
                                pCompNo = LoginInfo.wCompNo,
                                bCageCodeIn = LoginInfo.wCageCodeIn,
                                pLineGrp = LoginInfo.wLineGrp,
                                pFunctionCd = "",
                                pExcludeRoleRid = _RoleResult.RowID
                            });

            if (_rp.msg == "OK") {
                List<GetFunction_RefNumByRoleResult> _refNumList = new List<GetFunction_RefNumByRoleResult>(_rp.wLst);
                foreach (var item in _FunctionItemList) {
                    item.wDbFunctionCdRefNum = _refNumList.Where(s => s.wFunctionCd == item.wFunctionCd && s.wParentCd == item.wParentCd).Select(s => s.wRefNum).FirstOrDefault() ?? 0;

                }

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            GetFunctionAction_RefNumByRoleRp _rpAction = await _repository.GetFunctionAction_RefNumByRole(
                 new GetFunctionAction_RefNumByRoleRt() {
                     pCompNo = LoginInfo.wCompNo,
                     bCageCodeIn = LoginInfo.wCageCodeIn,
                     pLineGrp = LoginInfo.wLineGrp,
                     pFunctionCd = "",
                     pExcludeRoleRid = _RoleResult.RowID

                 });
            if (_rpAction.msg == "OK") {
                List<GetFunctionAction_RefNumByRoleResult> _refNumActionList = new List<GetFunctionAction_RefNumByRoleResult>(_rpAction.wLst);
                foreach (var item in _FunctionItemList) {
                    foreach (var actionType in item.ActionTypeList) {
                        actionType.wDbActionRefNum = _refNumActionList.Where(s => s.wFunctionCd == item.wFunctionCd && s.wActionType == actionType.wActionType).Select(s => s.wRefNum).FirstOrDefault() ?? 0;
                    }
                }

                foreach (var item in _FunctionItemList) {
                    foreach (var actionType in item.OtherActionTypeList) {
                        actionType.wDbActionRefNum = _refNumActionList.Where(s => s.wFunctionCd == item.wFunctionCd && s.wActionType == actionType.wActionType).Select(s => s.wRefNum).FirstOrDefault() ?? 0;
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpAction.msg);
            }

        }


        private void OnExportExcel() {
            String strExtend = string.Format("pReport={0}&pRoleCd={1}&pTitle={2}"
                                           , "rRoleFunctionListReport", RoleResult.wRoleCd, RoleResult.wTitle);
            Call_ExcelExport(strExtend, "rRoleFunctionListReport");
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (Share.Helper.CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }



        private void OnOpenCloseCommand(FunctionRowItemModel pObj) {
            ChangeExpandedTree(pObj);


            // __expandAdded++;
            //if (item.IsHasExpend && !__IsHiddenSubTree) {
            // FilterFunctionItemList.Insert(_sort, _data);
            //int _Level = 0;
            //FilterSubTree(_Level, pObj.wFunctionCd, pObj);
        }

        private void OnSelectRowAllCommand(FunctionRowItemModel pObj) {

        }

        private void OnOpenRoleFunctionItem(FunctionRowItemModel pObj) {
            string pRtnToken = "FunctionItemRefNo";
            //Messenger.Default.Register<Base.Model.PopupReturnMessage>(this, pRtnToken, m => {
            //    Messenger.Default.Unregister<Base.Model.PopupReturnMessage>(this, pRtnToken);
            //    UpdateRefNum();
            //    if (m.pResult == PopupResultType.Success) {
            //        FunctionRowItemExtModel _ref = ((FunctionRowRefModel)m.pResultModel).FunctionRowRefData;
            //        if (_ref != null) {
            //            FunctionRowItemModel _current = FilterFunctionItemList.Where(s => s.wFunctionCd == _ref.wFunctionCd).FirstOrDefault();
            //            if (_current != null) {
            //                foreach (FunctionColumnActionTypeModel item in _ref.ActionTypeList) {
            //                    FunctionColumnActionTypeModel _currentItem = _current.ActionTypeList.Where(s => s.wActionType == item.wActionType).FirstOrDefault();
            //                    if (_currentItem == null) {
            //                        _currentItem = _current.OtherActionTypeList.Where(s => s.wActionType == item.wActionType).FirstOrDefault();
            //                    }
            //                    if (_currentItem != null) {
            //                        _currentItem.wIsChecked = (_ref.IsDelete) ? false : (item.wIsChecked);
            //                    }
            //                }
            //            }

            //        }

            //    }
            //});

            CreatePopup(typeof(RoleFunctionItemView), pRtnToken, new ModelBase() {
                bRowID = RoleResult.RowID,
                bData = pObj,
                bFunctionCd = ViewModelCode.ROLEFUNCTIONITEM,
                bActionType = ActionType.EDIT
            },
                        true, ActionType.EDIT);
        }

        private void OnOpenRoleActionItem(FunctionColumnActionTypeModel pActionObj) {
            string pRtnToken = "ActionItemRefNo";
            //Messenger.Default.Register<Base.Model.PopupReturnMessage>(this, pRtnToken, m => {
            //    Messenger.Default.Unregister<Base.Model.PopupReturnMessage>(this, pRtnToken);
            //    UpdateRefNum();
            //    if (m.pResult == PopupResultType.Success) {

            //    }
            //});

            FunctionRowItemModel _functionObj = _FunctionItemList.Where(s => s.wFunctionCd == pActionObj.wParentCd && s.wParentCd == pActionObj.wFunctionParentCd).FirstOrDefault();
            ActionItemParamModel _paramObj = new ActionItemParamModel() { pActionTypeData = pActionObj, pFunctionRowData = _functionObj };


            CreatePopup(typeof(RoleActionItemView), pRtnToken, new ModelBase() {
                bRowID = RoleResult.RowID,
                bData = _paramObj,
                bFunctionCd = ViewModelCode.ROLEACTIONITEM,
                bActionType = ActionType.EDIT
            },
                  true, ActionType.EDIT);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);

            if (pFunctionCd == ViewModelCode.ROLEFUNCTIONITEM.ToString()) {
                UpdateRefNum();
                if (pRtnType == PopupResultType.Success) {
                    FunctionRowItemExtModel _ref = ((FunctionRowRefModel)pRtn).FunctionRowRefData;
                    if (_ref != null) {
                        FunctionRowItemModel _current = FilterFunctionItemList.Where(s => s.wFunctionCd == _ref.wFunctionCd).FirstOrDefault();
                        if (_current != null) {
                            foreach (FunctionColumnActionTypeModel item in _ref.ActionTypeList) {
                                FunctionColumnActionTypeModel _currentItem = _current.ActionTypeList.Where(s => s.wActionType == item.wActionType).FirstOrDefault();
                                if (_currentItem == null) {
                                    _currentItem = _current.OtherActionTypeList.Where(s => s.wActionType == item.wActionType).FirstOrDefault();
                                }
                                if (_currentItem != null) {
                                    _currentItem.wIsChecked = (_ref.IsDelete) ? false : (item.wIsChecked);
                                }
                            }
                        }
                    }
                }
            } else if (pFunctionCd == ViewModelCode.ROLEACTIONITEM.ToString()) {
                UpdateRefNum();
            }

        }

        private void SearchData() {
            __SearchRole = _spvm.wText1;
            __SearchRootRole = _spvm.UcList1VM.Key;
            __SearchIsOnlyShowSelected = (_spvm.wCheckBox1 == "Y") ? true : false;
            __SearchActionType = _spvm.UcList2VM.Key;
            if (!string.IsNullOrEmpty(__SearchRole) || !string.IsNullOrEmpty(__SearchRootRole)) {
                __IsDefaultExpendTree = true;
            }
            SearchFunctionItemList();
        }

        private void ResetSearchData() {
            SearchFunctionItemList();
        }
        private void SearchFunctionItemList() {
            FilterFunctionItemList = new ObservableCollection<FunctionRowItemModel>();
            if (FunctionItemList != null) {
                foreach (var item in FunctionItemList.Where(s => s.wParentCd == "ROOT")) {
                    item.IsHiddenSubTree = __IsHiddenSubTree;
                    item.SubTreeList = new List<FunctionRowItemModel>();
                    //add current to FilterFunctionItemList
                    bool _isRootMarch = IsRootItemMarchSearch(item);
                    if (_isRootMarch) {
                        FilterFunctionItemList.Add(item);
                    }
                    //if (item.IsHasExpend && !__IsHiddenSubTree) {
                    int _Level = 0;
                    //add sub
                    if (item.IsHasExpend) {
                        item.IsExpandedTree = __IsDefaultExpendTree;
                    }
                    FilterSubTree(_Level, item.wFunctionCd, item, _isRootMarch);

                    //}
                }
            }
            InitSearchPanelExtData();
        }

        private void InitSearchPanelExtData() {
            if (__isInitSearchPanelData) {
                return;
            }
            __isInitSearchPanelData = true;
            List<Option> _lst = new List<Option>();
            List<Option> _actionLst = new List<Option>();
            _lst.Add(new Option() { Title = Lang.global_txtSelectAll, Key = "" });
            _actionLst.Add(new Option() { Title = Lang.global_txtSelectAll, Key = "" });

            if (FunctionItemList != null) {
                foreach (var item in FunctionItemList.Where(s => s.wParentCd == "ROOT")) {
                    if (item.IsHasExpend) {
                        _lst.Add(new Option() { Title = item.wTitle, Key = item.wFunctionCd });
                    }
                }
                if (FunctionTitle != null && FunctionTitle.Count() > 0) {
                    foreach (FunctionColumnActionTypeModel item in FunctionTitle[0].ActionTypeList) {
                        _actionLst.Add(new Option() { Title = item.wActionTypeLangDesc, Key = item.wActionType });
                    }
                    foreach (FunctionColumnActionTypeModel item in FunctionTitle[0].OtherActionTypeList) {
                        _actionLst.Add(new Option() { Title = item.wActionTypeLangDesc, Key = item.wActionType });
                    }
                }
                if (_spvm != null) {
                    _spvm.UcList1VM.ItemList = _lst;
                    _spvm.UcList2VM.ItemList = _actionLst;
                    _spvm.RefreshLayout();
                    //RaisePropertyChanged("SearchPanelVM");
                }
            }

        }

        private bool IsRootItemMarchSearch(FunctionRowItemModel pRoot) {
            if (!IsBaseItemMarchSearch(pRoot)) {
                return false;
            }
            if (!string.IsNullOrEmpty(__SearchRootRole) && pRoot.wFunctionCd != __SearchRootRole) {
                return false;
            }
            return true;


        }
        private bool IsItemMarchSearch(FunctionRowItemModel pItem, FunctionRowItemModel pTreeRoot) {
            if (!IsBaseItemMarchSearch(pItem)) {
                return false;
            }

            if (!string.IsNullOrEmpty(__SearchRootRole) && pTreeRoot.wFunctionCd != __SearchRootRole) {
                return false;
            }

            return true;
        }

        private bool IsBaseItemMarchSearch(FunctionRowItemModel pItem) {
            if (!string.IsNullOrEmpty(__SearchRole) && !pItem.wFullTitle.ToUpper().Contains(__SearchRole.ToUpper()) && !pItem.wFunctionCd.ToUpper().Contains(__SearchRole.ToUpper())) {
                return false;
            }
            if (__SearchIsOnlyShowSelected && !pItem.wIsHasActionChecked) {
                return false;
            }
            if (!string.IsNullOrEmpty(__SearchActionType) && !pItem.IsIncludeActionType(__SearchActionType)) {
                return false;
            }

            return true;

        }



        private void FilterSubTree(int pLevel, string pFunctionCd, FunctionRowItemModel pTreeRootRow, bool pIsRootMarch = true) {
            pLevel++;
            if (pLevel == 10) {
                return;
            }
            bool _isNeedUpdateSelectVisAll = false;
            foreach (var _data in _FunctionItemList) {

                if (_data.wParentCd == pFunctionCd) {
                    //  _data.IsHidden = !pTreeRootRow.IsExpandedTree;
                    if (IsItemMarchSearch(_data, pTreeRootRow)) {
                        //隱藏Tree的條件，將隱藏部分放到pTreeRootRow
                        if (pTreeRootRow.IsHasExpend && !__IsHiddenSubTree) {
                            if (pTreeRootRow.SubTreeList == null) {
                                pTreeRootRow.SubTreeList = new List<FunctionRowItemModel>();
                            }
                            pTreeRootRow.SubTreeList.Add(_data);
                        }
                        if (pTreeRootRow.IsExpandedTree || !pIsRootMarch) {
                            FilterFunctionItemList.Add(_data);
                        }


                    }
                    FilterSubTree(pLevel, _data.wFunctionCd, pTreeRootRow, pIsRootMarch);
                    /*
                    if (pTreeRootRow.IsHasExpend && !pTreeRootRow.IsExpandedTree) {
                        FilterFunctionItemList.Remove(_data);
                    }
                    else {
                        int _sort = GetFitlerFunctionSort(_data);
                        __expandAdded++;
                        //if (item.IsHasExpend && !__IsHiddenSubTree) {
                        FilterFunctionItemList.Insert(_sort, _data);
                        if (_wIsSelectVisAll && _data.wIsSelectRowAll != _wIsSelectVisAll) {
                            _isNeedUpdateSelectVisAll = true;
                            _wIsSelectVisAll = false;
                            RaisePropertyChanged("wIsSelectVisAll");

                        }

                    }
                     * */

                }
            }
        }

        private void ChangeExpandedTree(FunctionRowItemModel pObj) {
            if (!pObj.IsHasExpend || pObj.SubTreeList == null || pObj.SubTreeList.Count() == 0) {
                return;
            }
            pObj.IsExpandedTree = !pObj.IsExpandedTree;
            int _sort = GetFitlerFunctionSort(pObj);
            foreach (var item in pObj.SubTreeList) {
                //add
                if (pObj.IsExpandedTree) {
                    var _isFind = FilterFunctionItemList.Where(s => s.wParentCd == item.wParentCd && s.wFunctionCd == item.wFunctionCd).FirstOrDefault();
                    if (_isFind == null) {
                        FilterFunctionItemList.Insert(_sort, item);
                        _sort++;
                    }
                } else {
                    //Remove
                    FilterFunctionItemList.Remove(item);
                }
            }
        }

        private int GetFitlerFunctionSort(FunctionRowItemModel pData) {
            for (int i = 0; i < _FilterFunctionItemList.Count(); i++) {
                if (_FilterFunctionItemList[i].wListSort > pData.wListSort) {
                    return i;
                }
            }
            return _FilterFunctionItemList.Count();
        }

        private void UpdateRoleFunctionList(string pFunctionCd, string pParentCd, string pActionType, bool pIsSeleted) {
            if (_RoleFunctionList == null || _RoleFunctionList.Count() == 0) {
                return;
            }

            var _itemList = from t in _RoleFunctionList where t.wFunctionCd == pFunctionCd && t.wParentCd == pParentCd && t.wActionType == pActionType select t;
            if (_itemList != null) {
                foreach (var _item in _itemList) {
                    _item.wRoleStatus = (pIsSeleted) ? 'A' : 'T';
                    if (pFunctionCd == "AGENTREMARKHISLST") {
                        string _str = string.Empty;
                    }
                }
            }
        }

        private bool IsHasExpend(FunctionRowItemModel pItem, ObservableCollection<FunctionRowItemModel> pList) {
            if (pItem.wParentCd == "ROOT") {
                foreach (var _item in pList) {
                    if (_item.wParentCd == pItem.wFunctionCd) {
                        return true;
                    }
                }
            }
            return false;
        }

        private void OnCheckEnData(object obj) {
            TextBox _txtBox = obj as TextBox;
            string _labelName = string.Empty;
            if (_txtBox.Name == "txtRoleCd")
                _labelName = Lang.wRoleCd;
            if (!String.IsNullOrEmpty(_txtBox.Text)) {
                Regex _reg = new Regex("[\u4e00-\u9fa5]");
                if (_reg.IsMatch(_txtBox.Text)) {
                    ShowMessage(DialogType.Caution, String.Format("{0}{1}", _labelName, Lang.txtMsgInvalidLangInput));
                    _txtBox.Text = string.Empty;
                }
            }
        }

        #endregion private Function

    }
}
