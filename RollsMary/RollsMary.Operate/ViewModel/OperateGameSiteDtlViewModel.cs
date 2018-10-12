using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運場地記錄
    /// </summary>
    public class OperateGameSiteDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateGameSiteDtlViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateGameSiteDtlViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATEGAMESITEDTL;
            ModuleTitle = Lang.typeOPERATEGAMESITEDTL_Core;
            SetDtlTitleName(Lang.typeOPERATEGAMESITEDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadLocationGrp();
            LoadGameSiteLst();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        public override bool Before_DelCommand() {

            _IsDelData = false;
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                CheckBeforeDelData();
            }

            return _IsDelData;
        }

        #endregion

        #region properties
        private ObservableCollection<OP_GetOperateGameSiteLstResult> _GameSiteLst;
        public ObservableCollection<OP_GetOperateGameSiteLstResult> GameSiteLst {
            get {
                return _GameSiteLst;
            }
            set {
                Set(() => GameSiteLst, ref _GameSiteLst, value);
            }
        }

        private OP_GetValue_GetOperateLocationGrpLstResult _LocationGrpEntry;
        public OP_GetValue_GetOperateLocationGrpLstResult LocationGrpEntry {
            get { return _LocationGrpEntry; }
            set { Set(() => LocationGrpEntry, ref _LocationGrpEntry, value); }
        }

        private UcListViewModel _UcListVM;
        public UcListViewModel UcListVM {
            get {
                if (_UcListVM == null) {
                    _UcListVM = new UcListViewModel() { ItemList = Share.Global.OptionLst.LocationGrpStatusLst.Options, ItemListName = Lang.txtStatus };
                }
                return _UcListVM;
            }
        }

        private bool _IsEnableNewSite = true;
        public bool IsEnableNewSite {
            get {
                return _IsEnableNewSite;
            }
            set {
                Set(() => IsEnableNewSite, ref _IsEnableNewSite, value);
            }
        }

        private bool _IsDelData = false;
        #endregion


        #region ICommands
        private ICommand _CompSiteSelectionChangedCommand;
        public ICommand CompSiteSelectionChangedCommand {
            get {
                if (_CompSiteSelectionChangedCommand == null) {
                    _CompSiteSelectionChangedCommand = new RelayCommand<object>((param) => OnCompSiteSelectionChangedData(param));
                }
                return _CompSiteSelectionChangedCommand;
            }
        }
        #endregion 

        #region functions
        private void OnCompSiteSelectionChangedData(object param) {
            if (param != null && param is OP_GetOperateGameSiteLstResult) {
                OP_GetOperateGameSiteLstResult _result = param as OP_GetOperateGameSiteLstResult;
                IsEnableNewSite = string.IsNullOrEmpty(_result.wCodeField);
                if (!IsEnableNewSite) {
                    LocationGrpEntry.wTitleField = _result.wTitleField;
                } else {
                    ParamIn.bActionType = ActionType.INSERT;
                    LocationGrpEntry.rowIDField = 0;
                    LocationGrpEntry.wTitleField = "";
                }
            }
        }

        private async void LoadGameSiteLst() {
            var currentPlaceCode = "";
            if (ParamIn.bData != null && ParamIn.bData is OP_GetValue_GetOperateLocationGrpDtlResult) {
                var obj = ParamIn.bData as OP_GetValue_GetOperateLocationGrpDtlResult;
                currentPlaceCode = obj.wCodeField ?? "";
            }
            var rp = await __repositoryDb.OP_GetOperateAvailableGameSiteLst(new GetOperateAvailableGameSiteLstRt() {
                pCurrentPlaceCode = currentPlaceCode
            });

            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    GameSiteLst = new ObservableCollection<OP_GetOperateGameSiteLstResult>(rp.wLst);
                } else {
                    if (GameSiteLst != null) {
                        GameSiteLst.Clear();
                    } else {
                        GameSiteLst = new ObservableCollection<OP_GetOperateGameSiteLstResult>();
                    }
                }
                GameSiteLst.Insert(0, new OP_GetOperateGameSiteLstResult() { wCodeField = string.Empty, wHaveStaffField = 0, wTitleField = Lang.txtAddNewSite });
                if (LocationGrpEntry != null) {
                    RaisePropertyChanged("LocationGrpEntry");//有可能先load完LocationGrpEntry
                }
            }
        }

        private async void LoadLocationGrp() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            bool isNeedNew = ParamIn.bActionType != ActionType.EDIT;
            if (ParamIn.bActionType == ActionType.EDIT) {
                var _rt = new OP_GetValue_GetOperateLocationGrpLstRt() {
                    pRowIDField = ParamIn.bRowID,
                    pActiveField = ' ',
                    pTypeField = "OPERATESITE"
                };
                var _rp = await __repositoryDb.OP_GetValue_GetOperateLoacationGrpLst(_rt);
                if (SysInfo.IsOK(_rp.msg)) {
                    if (_rp.wLst.Count() > 0) {
                        LocationGrpEntry = _rp.wLst.FirstOrDefault();
                        UcListVM.SelectedItem = UcListVM.ItemList.FirstOrDefault(q => q.Key == LocationGrpEntry.wActiveField.ToString());
                    } else {
                        isNeedNew = false;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            }
            if (isNeedNew) {
                LocationGrpEntry = new OP_GetValue_GetOperateLocationGrpLstResult() {
                    wTitleField = "",
                    wActiveField = 'Y',
                };

                UcListVM.SelectedItem = UcListVM.ItemList.FirstOrDefault(q => q.Key == "Y");
            }
            Set_CommandEnable(CommandLst.SaveCommand, true);
        }

        private async void SaveData() {

            LocationGrpEntry.wUpdByField = base.UpdateUserRid ?? 0;
            LocationGrpEntry.wUpdDtField = DateTime.UtcNow.AddHours(8);
            LocationGrpEntry.wActiveField = 'Y';// Convert.ToChar(UcListVM.Key);
            LocationGrpEntry.wCanEditField = LocationGrpEntry.wCanEditField == 0 ? 'Y' : LocationGrpEntry.wCanEditField;
            LocationGrpEntry.wCanSelectField = LocationGrpEntry.wCanSelectField == 0 ? 'Y' : LocationGrpEntry.wCanSelectField;
            LocationGrpEntry.wTypeField = string.IsNullOrEmpty(LocationGrpEntry.wTypeField) ? "OPERATESITE" : LocationGrpEntry.wTypeField;
            LocationGrpEntry.wDescrField = string.IsNullOrEmpty(LocationGrpEntry.wDescrField) ? "營運地點" : LocationGrpEntry.wDescrField;
            List<OP_GetValue_GetOperateLocationGrpLstResult> lst = new List<OP_GetValue_GetOperateLocationGrpLstResult>();
            lst.Add(LocationGrpEntry);

            var _rt = new OP_SetOperateLocationGrpRt() {
                pLstField = lst.ToArray(),
                bActionTypeField = LocationGrpEntry.wCodeField != string.Empty ? 'U' : 'I',
                bMainCompNoField = LoginInfo.wCompMainNo,
                bNonceTokenField = null
            };

            SetOperateLocationMappingRt _mappingRt = null;
            long _wLocationGrpRid = 0;
            string _wLocation = string.Empty;
            if (ParamIn.bData != null && ParamIn.bData is OP_GetValue_GetOperateLocationGrpDtlResult) {
                OP_GetValue_GetOperateLocationGrpDtlResult _paramIn = ParamIn.bData as OP_GetValue_GetOperateLocationGrpDtlResult;

                if (_paramIn != null) {
                    _wLocationGrpRid = _paramIn.wLocationGrpRid;
                    _wLocation = _paramIn.wLocation;
                    List<GetOperateLocationMappingResult> _mappingLst = new List<GetOperateLocationMappingResult>() { new GetOperateLocationMappingResult() {
                        RowID = _paramIn.wLocationMappingRowIdField ?? 0,
                        wLocationGrpRid = _wLocationGrpRid,
                        wLocation = _wLocation,
                        wPlaceCode = LocationGrpEntry.wCodeField
                    } };
                    _mappingRt = new SetOperateLocationMappingRt() {
                        pLst = _mappingLst.ToArray(),
                        bActionType = ParamIn.bActionType == ActionType.EDIT ? 'U' : 'I',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bNonceToken = null
                    };
                }
            }

            var _rp = await __repositoryDb.SetOperateGameSite(_rt, _mappingRt);
            if (SysInfo.IsOK(_rp.msg)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void CheckBeforeDelData() {

            CheckOperateGameSiteRt _rt = new CheckOperateGameSiteRt() { pGameSite = LocationGrpEntry.wCodeField };
            CheckOperateGameSiteRp _rp = await __repositoryDb.CheckOperateGameSite(_rt);
            if (_rp.msg == "OK") {
                _IsDelData = !_rp.wReturn;
                if (_rp.wReturn) {
                    ShowMessage(DialogType.Error, Lang.global_msgInfoOpLocationGrpDel);
                }

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

            }
        }

        private async void DeleteData() {

            List<OP_GetValue_GetOperateLocationGrpLstResult> lst = new List<OP_GetValue_GetOperateLocationGrpLstResult>();
            lst.Add(LocationGrpEntry);

            var _rt = new OP_SetOperateLocationGrpRt() {
                pLstField = lst.ToArray(),
                bActionTypeField = 'D',
                bMainCompNoField = LoginInfo.wCompMainNo,
                bNonceTokenField = null
            };

            var _rp = await __repositoryDb.OP_SetOperateLocationGrp(_rt);
            if (SysInfo.IsOK(_rp.msg)) {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        #endregion
    }
}
