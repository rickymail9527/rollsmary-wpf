using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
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
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class DeviceLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DeviceLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        #region Constructor
        public DeviceLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;

        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pCompIsShowAllCompany = true, pCompIsShowLocation = false, pCompIsShowCurrCode = false, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.UsageTypeOptLst.OptionsAll, pUcList_ItemListName = Lang.wUsageType });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcCompanyVM.IsShowAllCompany = true;
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetDeviceListResult> _DeviceLstResult;
        public ObservableCollection<GetDeviceListResult> DeviceLstResult {
            get { return _DeviceLstResult; }
            set { Set(() => DeviceLstResult, ref _DeviceLstResult, value); }
        }

        private int _wRecordCount;
        public int wRecordCount { get { return _wRecordCount; } set { Set(() => wRecordCount, ref _wRecordCount, value); } }

        #endregion

        #region Command
        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        //private ICommand _delGrid;
        //public ICommand delGrid {
        //    get {
        //        if (_delGrid == null) {
        //            _delGrid = new RelayCommand<object>((param) => DelData(param));
        //        }
        //        return _delGrid;
        //    }
        //}
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.DEVICELST;
            TitleName = Lang.txtDeviceLst;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_AddCommand() {
            ModelBase _param = new EditDeviceMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageDeviceDtl(_param);
            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override bool Before_DelCommand() {
            if (!DeviceLstResult.Any(d => d.wIsSelected)) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.typeDEVICEDTL_Core));

                return false;
            }

            //Message Box 句子不同因此不執行base.Before_DelCommand()
            if (MessageBox.Show(Lang.global_MsgAskConfirmTerminate, Lang.global_MsgAskConfirmTerminate, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                return false;
            }
            return true;
        }

        public override void Run_DelCommand() {
            TerminateDevice();
            base.Run_DelCommand();
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetDeviceListResult>(pListView);
        //}

        #endregion

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;
                //不用分頁，舊版沒有分頁
                GetDeviceListRt _rt = new GetDeviceListRt() { };
                //_rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                //_rt.pAgentCode = _spvm.UcAgentCodeVM.wAgentCode;
                //_rt.pCName = _spvm.wText2;
                //_rt.pUsageType=_spvm.uc
                _rt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn ?? "";
                _rt.pUsageType = _spvm.UcList1VM.Key ?? "";
                _rt.pStatus = string.IsNullOrEmpty(_spvm.UcList2VM.Key) ? (char?)null : Convert.ToChar(_spvm.UcList2VM.Key);
                GetDeviceListRp _c = await _repository.GetDeviceList(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        DeviceLstResult = new ObservableCollection<GetDeviceListResult>(_c.wLst);
                        wRecordCount = DeviceLstResult.Count;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (DeviceLstResult != null) {
                            DeviceLstResult.Clear();
                        }
                        wRecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    wRecordCount = 0;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
                IsBusy = false;
            } catch (System.Exception) {
                wRecordCount = 0;
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditDeviceMessage() { bData = pRecord, bActionType = ActionType.EDIT, RowId = ((GetDeviceListResult)pRecord).RowID, pActionType = 'U' });
            //Check_ActionCodeProcess("EDIT", new EditAgentMessage() { RowId = ((GetAgentRoveListResult)pRecord).RowID }); 

        }

        //private void DelData(object pRecord) {
        //    Check_ActionCodeProcess("DELETE", new EditDeviceMessage() { bData = pRecord, bActionType = ActionType.DELETE, RowId = ((GetDeviceListResult)pRecord).RowID, pActionType = 'D' });
        //}

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            //if (pParam.bActionType == ActionType.DELETE) {
            //    if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
            //        return;
            //    }
            //    DeleteDevice(pParam);
            //} else {
            CreatePageDeviceDtl(pParam);
            //}
        }

        private void CreatePageDeviceDtl(ModelBase pParam) {

            CreatePage(typeof(DeviceDtlView).Module.Name, typeof(DeviceDtlView).FullName, ViewModelCode.DEVICEDTL, pParam, pParam.bActionType);

        }

        private async void TerminateDevice() {
            List<GetDevice_ByRowIDResult> _terminateList = new List<GetDevice_ByRowIDResult>();
            foreach (var d in DeviceLstResult.Where(x => x.wIsSelected).ToList()) {
                _terminateList.Add(new GetDevice_ByRowIDResult() {
                    RowID = d.RowID, wUpdBy = LoginInfo.wUserRid ?? 0, wUpdDt = DateTime.UtcNow.AddHours(8), wStatus = 'T', wCageCodeIn = d.wCageCodeIn,
                    wCompNo = d.wCompNo, wCurDateTime = d.wCurDateTime, wDeviceID = d.wDeviceID, wDeviceType = d.wDeviceType, wRemarks = d.wRemarks,
                    wUsageType = d.wUsageType
                });
            }


            SetBaseRp _rtn = await _repository.SetDevice(_terminateList, 'U');
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
            LoadData();

        }

        //void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "PageNum":
        //        case "PageSize":
        //            LoadData();
        //            break;
        //    }
        //}
        #endregion

    }
}
