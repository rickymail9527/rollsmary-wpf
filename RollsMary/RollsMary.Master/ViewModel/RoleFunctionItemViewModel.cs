using GalaSoft.MvvmLight.Command;
using RollsMary.Master.Helpers;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Master.ViewModel {
    public class RoleFunctionItemViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoleFunctionItemViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        //所有角色
        private ObservableCollection<GetRoleList_ByCompNoResult> __AllRoleList;
        //去掉已選角色後的角色
        private ObservableCollection<GetRoleList_ByCompNoResult> __FilterRoleList;
        //RoleFunction，用於初始化FunctionItemList
        private ObservableCollection<GetRoleFunctionList_ByFunctionCdResult> __RoleFunctionList;

        private ObservableCollection<FunctionColumnActionTypeModel> __origActionTypeList;
        private GetRole_ByRowIDResult __RoleResult;

        //從頁面過來的,當增加一個角色時，從這裏複製
        private FunctionRowItemModel __OrigFunctionRowItem;
        //所有角色，包括刪除後的，用於更新數據庫
        private ObservableCollection<FunctionRowItemExtModel> __FunctionItemList;
        //已選擇角色
        private ObservableCollection<FunctionRowItemExtModel> __FilterFunctionItemList;
        //已選角色列
        private ObservableCollection<FunctionRowItemExtModel> _FunctionTitle;

        #endregion

        #region Constructor
        public RoleFunctionItemViewModel(IMasterRepository repository) {
            _repository = repository;
            ItemAddCommand = new RelayCommand<GetRoleList_ByCompNoResult>(OnItemAddCommand);
            ItemRemoveCommand = new RelayCommand<FunctionRowItemExtModel>(OnItemRemoveCommand);
        }
        #endregion

        #region getters and setters
        public ObservableCollection<FunctionRowItemExtModel> FunctionTitle {
            get { return _FunctionTitle; }
            set { Set(() => FunctionTitle, ref _FunctionTitle, value); }
        }

        public ObservableCollection<GetRoleList_ByCompNoResult> AllRoleList {
            get { return __AllRoleList; }
            set { Set(() => AllRoleList, ref __AllRoleList, value); }

        }

        public ObservableCollection<GetRoleList_ByCompNoResult> FilterRoleList {
            get { return __FilterRoleList; }
            set { Set(() => FilterRoleList, ref __FilterRoleList, value); }
        }

        public ObservableCollection<FunctionRowItemExtModel> FilterFunctionItemList {
            get { return __FilterFunctionItemList; }
            set { Set(() => FilterFunctionItemList, ref __FilterFunctionItemList, value); }
        }

        public FunctionRowItemModel OrigFunctionRowItem {
            get { return __OrigFunctionRowItem; }
        }
        #endregion getters and setters

        #region "Command"
        public RelayCommand<GetRoleList_ByCompNoResult> ItemAddCommand { get; set; }

        public RelayCommand<FunctionRowItemExtModel> ItemRemoveCommand { get; set; }

        #endregion "Command"

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLEFUNCTIONITEM;
            SetDtlTitleName(Lang.typeROLEFUNCTIONITEM_Core);
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion public function

        #region private Function
        private async void LoadData() {
            __OrigFunctionRowItem = (FunctionRowItemModel)ParamIn.bData;
            if (__OrigFunctionRowItem == null) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
            RaisePropertyChanged("OrigFunctionRowItem");

            IsBusy = true;
            try {
                GetRole_ByRowIDRp _u = await _repository.GetRole_ByRowId((ParamIn == null) ? -1 : ParamIn.bRowID);
                if (_u.msg == "OK") {
                    __RoleResult = _u.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    IsBusy = false;
                    return;
                }
                __RoleResult = _u.wLst;

                //FunctionTitle
                List<string> _actionTypeList = null;
                GetFunction_ByFunctionCdRp _rp = await _repository.GetFunction_ByFunctionCd(new GetFunction_ByFunctionCdRt() { pFunctionCd = __OrigFunctionRowItem.wFunctionCd });
                if (_rp.msg == "OK") {
                    _actionTypeList = RoleUtil.GetActionTypeListByFunctionCd(new List<GetFunction_ByFunctionCdResult>(_rp.wLst));
                    FunctionTitle = new ObservableCollection<FunctionRowItemExtModel>();
                    ObservableCollection<FunctionColumnActionTypeModel> _titleColumns = new ObservableCollection<FunctionColumnActionTypeModel>();
                    foreach (var item in _actionTypeList) {
                        _titleColumns.Add(new FunctionColumnActionTypeModel() { wActionType = item });
                    }
                    FunctionTitle.Add(new FunctionRowItemExtModel() { wFunctionCd = "", ActionTypeList = _titleColumns });
                    __origActionTypeList = RoleUtil.GetOrigActionTypeList(_titleColumns, __OrigFunctionRowItem);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    IsBusy = false;
                    return;
                }

                //RoleList_ByCompNo
                GetRoleList_ByCompNoRp _rpRole = await _repository.GetRoleList_ByCompNo(
                        new GetRoleList_ByCompNoRt() { pCompNo = LoginInfo.wCompNo, pLineGrp = LoginInfo.wLineGrp, bCageCodeIn = LoginInfo.wCageCodeIn });

                if (_rpRole.msg == "OK") {
                    AllRoleList = new ObservableCollection<GetRoleList_ByCompNoResult>(_rpRole.wLst.OrderBy(s => s.wTitle));
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpRole.msg);
                    IsBusy = false;
                    return;
                }

                //RoleFunctionList
                GetRoleFunctionList_ByFunctionCdRp _rpRf = await _repository.GetRoleFunctionList_ByFunctionCd(
                        new GetRoleFunctionList_ByFunctionCdRt() { pCompNo = LoginInfo.wCompNo, pLineGrp = LoginInfo.wLineGrp, bCageCodeIn = LoginInfo.wCageCodeIn, pFunctionCd = __OrigFunctionRowItem.wFunctionCd });
                if (_rpRf.msg == "OK") {
                    __RoleFunctionList = new ObservableCollection<GetRoleFunctionList_ByFunctionCdResult>(_rpRf.wLst);
                    __FunctionItemList = new ObservableCollection<FunctionRowItemExtModel>(
                                 RoleUtil.GetFunctionItemByFunctionCd(__RoleFunctionList.ToList(), _actionTypeList, __OrigFunctionRowItem.wFunctionCd)
                                );

                    FilterFunctionItemList = new ObservableCollection<FunctionRowItemExtModel>();
                    foreach (var item in __FunctionItemList) {
                        FilterFunctionItemList.Add(item);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpRf.msg);
                    IsBusy = false;
                    return;
                }

                //FilterRoleList
                FilterRoleList = new ObservableCollection<GetRoleList_ByCompNoResult>();
                foreach (var itemRole in AllRoleList) {
                    var _result = from t in FilterFunctionItemList where t.wRoleRid == itemRole.wRoleRid select new { t.wRoleRid };
                    if (_result.Count() == 0) {
                        FilterRoleList.Add(itemRole);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            IsBusy = true;
            try {
                List<SetRoleFunctionModel> _list = new List<SetRoleFunctionModel>();
                List<FunctionRowItemExtModel> _saveFunctionItemList = new List<FunctionRowItemExtModel>(__FilterFunctionItemList);
                _saveFunctionItemList.AddRange(__FunctionItemList.Where(c => c.IsDelete == true && c.IsFromDb == true));
                foreach (var item in _saveFunctionItemList) {
                    if (item.IsDelete && !item.IsFromDb) {
                        continue;
                    }
                    foreach (var _action in item.ActionTypeList) {
                        _list.Add(new SetRoleFunctionModel() {
                            wRoleRid = item.wRoleRid,
                            wCompNo = item.wCompNo,
                            wCageCodeIn = item.wCageCodeIn,
                            wRoleCd = item.wRoleCd,
                            wFunctionCd = __OrigFunctionRowItem.wFunctionCd,
                            wActionType = _action.wActionType,
                            wRoleStatus = (item.IsDelete) ? 'T' : ((_action.wIsChecked) ? 'A' : 'T'),
                            wCrtBy = UpdateUserRid ?? -1
                        });
                    }
                }
                SetRoleFunction_ByListModelRt _rt = new SetRoleFunction_ByListModelRt() { pRoleFunctionListData = _list.ToArray() };
                SetBaseRp _rp = await _repository.SetRoleFunction_ByListModel(_rt);

                if (_rp.msg == "OK") {
                    ParamOut = new FunctionRowRefModel() { FunctionRowRefData = __FunctionItemList.Where(s => s.wRoleRid == __RoleResult.RowID).FirstOrDefault() };
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    PopupClose(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnItemAddCommand(GetRoleList_ByCompNoResult pObj) {
            FunctionRowItemExtModel _item = __FunctionItemList.Where(c => c.wRoleRid == pObj.wRoleRid).FirstOrDefault();
            if (_item == null) {
                _item = new FunctionRowItemExtModel() {
                    IsFromDb = false,
                    wRoleRid = pObj.wRoleRid,
                    wCompNo = pObj.wCompNo,
                    wCageCodeIn = pObj.wCageCodeIn,
                    wRoleCd = pObj.wRoleCd,
                    wFunctionCd = __OrigFunctionRowItem.wFunctionCd,
                    wTitle = pObj.wTitle,
                    wFullTitle = string.Format("{0}({1})", pObj.wTitle, pObj.wRoleCd),
                    ActionTypeList = RoleUtil.CopyActionTypeList(__origActionTypeList)
                };
            }
            _item.IsDelete = false;
            FilterFunctionItemList.Insert(0, _item);

            FilterRoleList.Remove(pObj);
        }

        private void OnItemRemoveCommand(FunctionRowItemExtModel pObj) {
            pObj.IsDelete = true;
            FilterFunctionItemList.Remove(pObj);
            var _role = __AllRoleList.Where(c => c.wRoleRid == pObj.wRoleRid).FirstOrDefault();
            FilterRoleList.Add(_role);
        }
        #endregion private Function
    }
}
