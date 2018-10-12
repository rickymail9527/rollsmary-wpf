using GalaSoft.MvvmLight.Command;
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
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運場地組別記錄
    /// </summary>
    public class OperateLocationGrpDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateLocationGrpDtlViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateLocationGrpDtlViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATELOCATIONGRPDTL;
            ModuleTitle = Lang.typeOPERATELOCATIONGRPDTL_Core;
            SetDtlTitleName(Lang.typeOPERATELOCATIONGRPDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn.bActionType == ActionType.EDIT) {
                Set_CommandEnable(CommandLst.AddCommand, true);


            } else {
                Set_CommandEnable(CommandLst.AddCommand, false);

            }
            LoadLocationGrp();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_AddCommand() {
            base.Run_AddCommand();
            var obj = new OP_GetValue_GetOperateLocationGrpDtlResult() {
                // w = LocationGrpEntry.rowIDField,
                rowIDField = -1,
                wLocationGrpRid = LocationGrpEntry.rowIDField,
                wLocation = LocationGrpEntry.wCodeField
            };
            ModelBase _param = new ModelBase() { bRowID = -1, bData = obj, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.OPERATEGAMESITEDTL };
            NavigaPage(_param);
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        public override bool Before_DelCommand() {

            bool _rtnCode = false;
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                if (LocationGrpDtlLst != null && LocationGrpDtlLst.Count > 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoOpLocationGrpDel);
                    _rtnCode = false;
                } else {
                    _rtnCode = true;

                }
            }
            return _rtnCode;
        }

        #endregion

        #region ICommands

        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<OP_GetValue_GetOperateLocationGrpDtlResult>(OnEditGrid);
                }
                return _EditGrid;
            }
        }

        private ICommand _DelGrid;
        public ICommand DelGrid {
            get {
                if (_DelGrid == null) {
                    _DelGrid = new RelayCommand<OP_GetValue_GetOperateLocationGrpDtlResult>(OnDelGrid);
                }
                return _DelGrid;
            }
        }


        #endregion

        #region properties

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


        private ObservableCollection<OP_GetValue_GetOperateLocationGrpDtlResult> _LocationGrpDtlLst;
        public ObservableCollection<OP_GetValue_GetOperateLocationGrpDtlResult> LocationGrpDtlLst {
            get { return _LocationGrpDtlLst; }
            set { Set(() => LocationGrpDtlLst, ref _LocationGrpDtlLst, value); }
        }


        private UcPagerViewModel _UcPagerOperateLocationGrpDtlVM;
        public UcPagerViewModel UcPagerOperateLocationGrpDtlVM {
            get {
                if (_UcPagerOperateLocationGrpDtlVM == null) {
                    _UcPagerOperateLocationGrpDtlVM = new UcPagerViewModel();
                    _UcPagerOperateLocationGrpDtlVM.PropertyChanged += UcPagerOperateLocationGrpDtlVM_PropertyChanged;
                }
                return _UcPagerOperateLocationGrpDtlVM;
            }
        }

        #endregion

        #region functions

        private async void LoadLocationGrpDtlLst() {
            IsBusy = true;
            try {
                if (ParamIn.bRowID > 0 && ParamIn.bActionType == ActionType.EDIT) {
                    GetOperateLocationMappingRt _rt = new GetOperateLocationMappingRt() {
                        pLoacationGrpRid = ParamIn.bRowID,
                        bPageNum = UcPagerOperateLocationGrpDtlVM.PageNum,
                        bPageSize = UcPagerOperateLocationGrpDtlVM.PageSize
                    };

                    var _rp = await __repositoryDb.GetOperateLoacationGrpDtl(_rt);
                    if (_rp.msg == "OK") {
                        if (_rp.wRecordCount > 0) {
                            //RollsMary_Operate  Db OP_GetValue_GetOperateLocationGrpDtlResult
                            List<OP_GetValue_GetOperateLocationGrpDtlResult> _LocationGrpDtlLst = new List<OP_GetValue_GetOperateLocationGrpDtlResult>(_rp.wLst);

                            LocationGrpDtlLst = new ObservableCollection<OP_GetValue_GetOperateLocationGrpDtlResult>(_LocationGrpDtlLst);
                            foreach (var item in LocationGrpDtlLst) {
                                item.wLocationGrpRid = LocationGrpEntry.rowIDField;
                                item.wLocation = LocationGrpEntry.wCodeField;
                            }
                            UcPagerOperateLocationGrpDtlVM.RecordCount = _rp.wLst.Select(q => q.wRecordCountField).FirstOrDefault() ?? 0;
                        } else {
                            UcPagerOperateLocationGrpDtlVM.RecordCount = 0;
                            if (LocationGrpDtlLst != null) {
                                LocationGrpDtlLst.Clear();
                            }
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void UcPagerOperateLocationGrpDtlVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadLocationGrpDtlLst();
                    break;
            }
        }

        private async void LoadLocationGrp() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            bool isNeedNew = ParamIn.bActionType != ActionType.EDIT;
            if (ParamIn.bActionType == ActionType.EDIT) {
                var _rt = new OP_GetValue_GetOperateLocationGrpLstRt() {
                    pRowIDField = ParamIn.bRowID,
                    pActiveField = ' ',
                    pTypeField = "OPERATELOCATION"

                };
                var _rp = await __repositoryDb.OP_GetValue_GetOperateLoacationGrpLst(_rt);
                if (SysInfo.IsOK(_rp.msg)) {
                    if (_rp.wLst.Count() > 0) {
                        LocationGrpEntry = _rp.wLst.FirstOrDefault();
                        UcListVM.SelectedItem = UcListVM.ItemList.FirstOrDefault(q => q.Key == LocationGrpEntry.wActiveField.ToString());
                        if (LocationGrpEntry.wActiveField == 'T') {
                            Set_CommandEnable(CommandLst.AddCommand, false);

                        } else {

                            Set_CommandEnable(CommandLst.AddCommand, true);
                        }
                        LoadLocationGrpDtlLst();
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
            LocationGrpEntry.wActiveField = 'Y';//Convert.ToChar(UcListVM.Key);
            LocationGrpEntry.wCanEditField = LocationGrpEntry.wCanEditField == 0 ? 'Y' : LocationGrpEntry.wCanEditField;
            LocationGrpEntry.wCanSelectField = LocationGrpEntry.wCanSelectField == 0 ? 'Y' : LocationGrpEntry.wCanSelectField;
            LocationGrpEntry.wTypeField = string.IsNullOrEmpty(LocationGrpEntry.wTypeField) ? "OPERATELOCATION" : LocationGrpEntry.wTypeField;
            LocationGrpEntry.wDescrField = string.IsNullOrEmpty(LocationGrpEntry.wDescrField) ? "營運場地組別" : LocationGrpEntry.wDescrField;
            List<OP_GetValue_GetOperateLocationGrpLstResult> lst = new List<OP_GetValue_GetOperateLocationGrpLstResult>();
            lst.Add(LocationGrpEntry);

            var _rt = new OP_SetOperateLocationGrpRt() {
                pLstField = lst.ToArray(),
                bActionTypeField = ParamIn.bActionType == ActionType.EDIT ? 'U' : 'I',
                bMainCompNoField = LoginInfo.wCompMainNo,
                bNonceTokenField = null
            };
            var _rp = await __repositoryDb.OP_SetOperateLocationGrp(_rt);
            if (SysInfo.IsOK(_rp.msg)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private void NavigaPage(ModelBase pParam) {
            CreatePopup(typeof(OperateGameSiteDtlView).Module.Name, typeof(OperateGameSiteDtlView).FullName, "", pParam, true, pParam.bActionType, false);
            LoadLocationGrpDtlLst();
        }

        private void OnEditGrid(OP_GetValue_GetOperateLocationGrpDtlResult item) {
            ModelBase _param = new ModelBase() { bRowID = item.rowIDField, bData = item, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.OPERATEGAMESITEDTL };
            NavigaPage(_param);
        }

        private async void OnDelGrid(OP_GetValue_GetOperateLocationGrpDtlResult item) {

            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                return;
            }
            List<GetOperateLocationMappingResult> _lst = new List<GetOperateLocationMappingResult>() {
                new GetOperateLocationMappingResult() {
                    RowID =item.wLocationMappingRowIdField??0,
                    wLocationGrpRid =item.wLocationGrpRid,
                    wPlaceCode =item.wCodeField }
            };
            SetOperateLocationMappingRt _rt = new SetOperateLocationMappingRt() {
                pLst = _lst.ToArray(),
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo,
                bNonceToken = null
            };

            OnlyMsgRp _rp = await __repositoryDb.SetOperateLocationMapping(_rt);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                LoadLocationGrpDtlLst();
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
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, _rp.msg);
            }


        }
        #endregion
    }
}
