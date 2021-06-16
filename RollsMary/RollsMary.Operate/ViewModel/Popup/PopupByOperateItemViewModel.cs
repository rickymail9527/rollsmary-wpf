using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Operate.ViewModel.Popup {
    /// <summary>
    /// 詳情
    /// </summary>
    public class PopupByOperateItemViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupByOperateItemViewModel>(TypeKey);
        }

        #region
        OperateDbRepository __repositoryDb;
        private string __showOutsideComp = "N";
        ObservableCollection<GetOperateTranCompLstResult> __preLoadOperateTranComp;
        #endregion private properties

        #region Constructor
        public PopupByOperateItemViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPBYOPERATEITEM;
            ModuleTitle = Lang.global_txtDetails;
            this.TitleName = Lang.global_txtDetails;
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
        #endregion

        #region properties
        private ObservableCollection<GetOperateCompLstResult> _OperateCompLstResult;
        public ObservableCollection<GetOperateCompLstResult> OperateCompLstResult {
            get { return _OperateCompLstResult; }
            set { Set(() => OperateCompLstResult, ref _OperateCompLstResult, value); }
        }
        #endregion

        #region function
        private async void LoadData() {
            if (ParamIn != null && !string.IsNullOrEmpty(ParamIn.bRefNo)) {
                __showOutsideComp = ParamIn.bRefNo;
            }
            if (ParamIn != null && ParamIn.bData != null && ParamIn.bData is ObservableCollection<GetOperateTranCompLstResult>) {
                __preLoadOperateTranComp = ParamIn.bData as ObservableCollection<GetOperateTranCompLstResult>;
            }
            var _rt = new GetOperateCompLstRt() {
                bPageNum = 0,
                bPageSize = int.MaxValue,
                pRowID = -1,
                pCompName = "",
                pIsSys = "N",
                pStatus = "O",
                pIsOutSide = __showOutsideComp == "N" ? "N" : null,
                pIsOperateComp = "Y"
            };
            var _rp = await __repositoryDb.GetOperateCompLst(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    ObservableCollection<GetOperateCompLstResult> _list = new ObservableCollection<GetOperateCompLstResult>(_rp.wLst);
                    if (__preLoadOperateTranComp != null) {
                        foreach (GetOperateCompLstResult _result in _list) {
                            if (__preLoadOperateTranComp.Where(q => q.wOperateCompRID == _result.RowID).Count() > 0) {
                                _result.wIsSelected = "Y";
                            }
                        }
                    }
                    OperateCompLstResult = _list;
                } else {
                    if (OperateCompLstResult != null) {
                        OperateCompLstResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private void SaveData() {
            if (ParamIn != null && ParamIn is EditOperateTranCompMessage) {
                ObservableCollection<GetOperateCompLstResult> _selectedOperateCompLstResult = ((EditOperateTranCompMessage)ParamIn).RtnOperateCompLstResult;
                foreach (GetOperateCompLstResult _rec in OperateCompLstResult) {
                    if (_rec.wIsSelected == "Y") {
                        _selectedOperateCompLstResult.Add(_rec);
                    }
                }
            }
            Run_CloseCommand(true);

        }
        #endregion
    }
}