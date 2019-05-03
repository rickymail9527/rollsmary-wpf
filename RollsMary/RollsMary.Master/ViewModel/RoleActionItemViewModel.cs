using GalaSoft.MvvmLight.Command;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Linq;

namespace RollsMary.Master.ViewModel {
    public class RoleActionItemViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoleActionItemViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;

        //Current Action，從RoleDtl傳過來
        private FunctionColumnActionTypeModel __ActionData;

        //Current Function
        private GetFunction_ByFunctionCdResult __FunctionResult;

        //FunctionRow，從RoleDtl傳過來
        private FunctionRowItemModel __FunctionRowData;

        //所有角色
        private ObservableCollection<GetRoleList_ByCompNoResult> __AllRoleList;
        //去掉已選角色後的角色
        private ObservableCollection<GetRoleList_ByCompNoResult> __FilterRoleList;

        //RoleFunction，用於初始化FunctionItemList，以及刪除的(即wActionStatus="A")
        private ObservableCollection<GetRoleFunctionList_ByFunctionCdResult> __AllRoleFunctionList;

        //增加權限，或去掉刪除的
        private ObservableCollection<GetRoleFunctionList_ByFunctionCdResult> __FilterRoleFunctionList;

        #endregion

        #region Constructor
        public RoleActionItemViewModel(IMasterRepository repository) {
            _repository = repository;
            ItemAddCommand = new RelayCommand<GetRoleList_ByCompNoResult>(OnItemAddCommand);
            ItemRemoveCommand = new RelayCommand<GetRoleFunctionList_ByFunctionCdResult>(OnItemRemoveCommand);
        }
        #endregion

        #region getters and setters
        public GetFunction_ByFunctionCdResult FunctionResult {
            get { return __FunctionResult; }
            set {
                Set(() => FunctionResult, ref __FunctionResult, value);
            }
        }

        public FunctionColumnActionTypeModel ActionData {
            get { return __ActionData; }
            set { Set(() => ActionData, ref __ActionData, value); }
        }

        public FunctionRowItemModel FunctionRowData {
            get { return __FunctionRowData; }
            set { Set(() => FunctionRowData, ref __FunctionRowData, value); }
        }

        public ObservableCollection<GetRoleList_ByCompNoResult> FilterRoleList {
            get { return __FilterRoleList; }
            set { Set(() => FilterRoleList, ref __FilterRoleList, value); }
        }

        public ObservableCollection<GetRoleFunctionList_ByFunctionCdResult> FilterRoleFunctionList {
            get { return __FilterRoleFunctionList; }
            set { Set(() => FilterRoleFunctionList, ref __FilterRoleFunctionList, value); }
        }

        #endregion getters and setters

        #region "Command"
        public RelayCommand<GetRoleList_ByCompNoResult> ItemAddCommand { get; set; }

        public RelayCommand<GetRoleFunctionList_ByFunctionCdResult> ItemRemoveCommand { get; set; }

        #endregion "Command"

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLEACTIONITEM;
            SetDtlTitleName(Lang.typeROLEACTIONITEM_Core);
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
            //取得從RoleDtl傳過來的參數
            ActionItemParamModel _paramModel = (ActionItemParamModel)ParamIn.bData;
            if (_paramModel == null || _paramModel.pActionTypeData == null || _paramModel.pFunctionRowData == null) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
            //Action動作
            ActionData = _paramModel.pActionTypeData;
            //權限
            FunctionRowData = _paramModel.pFunctionRowData;

            GetFunction_ByFunctionCdRp _rp = await _repository.GetFunction_ByFunctionCd(
                    new GetFunction_ByFunctionCdRt() { pFunctionCd = FunctionRowData.wFunctionCd, pActionType = ActionData.wActionType });

            if (_rp.msg == "OK") {
                FunctionResult = _rp.wLst.FirstOrDefault();
                if (FunctionResult == null) {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                    IsBusy = false;
                    return;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                IsBusy = false;
                return;
            }

            //所有角色
            GetRoleList_ByCompNoRp _rpRole = await _repository.GetRoleList_ByCompNo(
                    new GetRoleList_ByCompNoRt() { pCompNo = LoginInfo.wCompNo, pLineGrp = LoginInfo.wLineGrp, bCageCodeIn = LoginInfo.wCageCodeIn });

            if (_rpRole.msg == "OK") {
                __AllRoleList = new ObservableCollection<GetRoleList_ByCompNoResult>(_rpRole.wLst.OrderBy(s => s.wTitle));

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpRole.msg);
                IsBusy = false;
                return;
            }

            //已經選擇的角色
            //RoleFunctionList
            GetRoleFunctionList_ByFunctionCdRp _rpRf = await _repository.GetRoleFunctionList_ByFunctionCd(
                    new GetRoleFunctionList_ByFunctionCdRt() { pCompNo = LoginInfo.wCompNo, bCageCodeIn = LoginInfo.wCageCodeIn, pLineGrp = LoginInfo.wLineGrp, pFunctionCd = FunctionRowData.wFunctionCd, pActionType = ActionData.wActionType });
            if (_rpRf.msg == "OK") {
                __AllRoleFunctionList = new ObservableCollection<GetRoleFunctionList_ByFunctionCdResult>(_rpRf.wLst.OrderBy(s => s.wRoleTitle));
                FilterRoleFunctionList = new ObservableCollection<GetRoleFunctionList_ByFunctionCdResult>();
                foreach (var item in __AllRoleFunctionList) {
                    item.IsFromDb = true;
                    FilterRoleFunctionList.Add(item);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpRf.msg);
                IsBusy = false;
                return;
            }

            //FilterRoleList
            FilterRoleList = new ObservableCollection<GetRoleList_ByCompNoResult>();
            foreach (var itemRole in __AllRoleList) {
                var _result = from t in FilterRoleFunctionList where t.wRoleRid == itemRole.wRoleRid select new { t.wRoleRid };
                if (_result.Count() == 0) {
                    FilterRoleList.Add(itemRole);
                }
            }

            IsBusy = false;

        }

        private async void SaveData() {
            List<GetFunction_ByFunctionCdResult> _list = new List<GetFunction_ByFunctionCdResult>();
            _list.Add(__FunctionResult);
            SetBaseRp _rp = await _repository.SetFunction(new SetFunctionRt() { pFunctionData = _list.ToArray(), bActionType = 'U' });
            if (_rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _rp.msg);
                return;
            }

            List<GetRoleFunctionList_ByFunctionCdResult> _saveFunctionItemList = new List<GetRoleFunctionList_ByFunctionCdResult>();
            _saveFunctionItemList.AddRange(this.__AllRoleFunctionList.Where(c => c.wRoleStatus == 'T' && c.IsFromDb == true));
            _saveFunctionItemList.AddRange(__FilterRoleFunctionList);

            List<SetRoleFunctionModel> _convertList = new List<SetRoleFunctionModel>();

            _saveFunctionItemList.ForEach(e => _convertList.Add(e.CastWithPropertyNames<SetRoleFunctionModel>()));
            SetRoleFunction_ByListModelRt _rt = new SetRoleFunction_ByListModelRt() { pRoleFunctionListData = _convertList.ToArray() };
            SetBaseRp _rpRole = await _repository.SetRoleFunction_ByListModel(_rt);
            IsBusy = false;
            if (_rpRole.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                PopupClose(true);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _rpRole.msg);
            }
        }

        private void OnItemAddCommand(GetRoleList_ByCompNoResult pObj) {
            GetRoleFunctionList_ByFunctionCdResult _item = __AllRoleFunctionList.Where(c => c.wRoleRid == pObj.wRoleRid).FirstOrDefault();
            if (_item == null) {
                _item = new GetRoleFunctionList_ByFunctionCdResult() {
                    IsFromDb = false,
                    wRoleRid = pObj.wRoleRid,
                    wCompNo = pObj.wCompNo,
                    wCageCodeIn = pObj.wCageCodeIn,
                    wRoleCd = pObj.wRoleCd,
                    wFunctionCd = FunctionResult.wFunctionCd,
                    wActionType = ActionData.wActionType,
                    wRoleTitle = pObj.wTitle,
                    wRoleStatus = 'A'

                };
            }
            _item.wRoleStatus = 'A';
            FilterRoleFunctionList.Insert(0, _item);

            FilterRoleList.Remove(pObj);
        }

        private void OnItemRemoveCommand(GetRoleFunctionList_ByFunctionCdResult pObj) {
            pObj.wRoleStatus = 'T';
            FilterRoleFunctionList.Remove(pObj);
            var _role = __AllRoleList.Where(c => c.wRoleRid == pObj.wRoleRid).FirstOrDefault();
            if (_role != null) {
                FilterRoleList.Add(_role);
            }

        }
        #endregion private Function
    }
}
