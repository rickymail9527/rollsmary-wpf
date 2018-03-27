using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class SysSMSLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SysSMSLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        #region Constructor
        public SysSMSLstViewModel(IMasterRepository pRepository) {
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
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = false, pCompIsShowAllCompany = true, pCompIsShowLocation = false, pCompIsShowCurrCode = false, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = false, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SysTableTypeOptLst.Options, pUcList_ItemListName = Lang.global_GroupBy });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 3, pText_Text = Lang.wDesc, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 4, pText_Text = Lang.wCurrCName_AgentSummary, pVisibility = true, pParentPanel = ParentPanel.AdvPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 5, pText_Text = Lang.global_txtValue, pVisibility = true, pParentPanel = ParentPanel.AdvPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 6, pVisibility = false, pParentPanel = ParentPanel.AdvPanel, pUcList_ItemList = Share.Global.OptionLst.IsEditByUserOptLst.OptionsAll, pUcList_ItemListName = Lang.txtIsEditByUser });
                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = _spvm.UcCompanyVM.IsShowAllCompany = _spvm.UcCompanyVM.IsCompanyAllGrp = true;
                    _spvm.UcList1VM.ShowType = UcListShowType.ComboBox;
                    SetInitSearchPanel();
                }
                return _spvm;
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

        private ObservableCollection<GetSysTableLstResult> _SysTableLstResult;
        public ObservableCollection<GetSysTableLstResult> SysTableLstResult { get { return _SysTableLstResult; } set { Set(() => SysTableLstResult, ref _SysTableLstResult, value); } }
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

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SYSSMSLST;
            TitleName = Lang.typeSYSSMSLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetDeviceListResult>(pListView);
        //}
        #endregion

        #region private function
        private async void LoadData() {
            IsBusy = true;
            try {
                GetSysTableLstRt _rt = new GetSysTableLstRt() {
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pType = "SYS_SMS",
                    pDesc = _spvm.wText1,
                    pItemCode = _spvm.wText2,
                    pValue = _spvm.wText3,
                    pIsEditByUser = _spvm.UcList2VM.SelectedItem == null ? Convert.ToInt16(-1) : Convert.ToInt16(_spvm.UcList2VM.SelectedItem.Key),
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetSysTableLstRp _u = await _repository.GetSysTableLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SysTableLstResult = new ObservableCollection<GetSysTableLstResult>(_u.wLst);
                        _UcPagerVM.RecordCount = SysTableLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (SysTableLstResult != null)
                            SysTableLstResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT });
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //SaveData(pParam);

            // Core View
            CreatePage(typeof(SysSMSEditView).Module.Name, typeof(SysSMSEditView).FullName, ViewModelCode.SYSSMSEDIT, pParam, pParam.bActionType);

            // Popup View
            //CreatePopup(typeof(SysSMSEditView), typeof(SysSMSEditView).FullName, pParam,true);
        }

        private async void SaveData(ModelBase pParam) {
            if (pParam is EditDeviceMessage) {
                GetSysTableLstResult _SysTableResult = pParam.bData as GetSysTableLstResult;
                List<GetSysTableLstResult> _SetData = new List<GetSysTableLstResult>();
                _SetData.Add(_SysTableResult);
                SetBaseRp _rtn = await _repository.SetSysTable(_SetData, 'U');//由於這裡用類結構轉換的話不是很好，直接傳RowID就好
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
                LoadData();
            }
        }

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.wCompNo = -1;
            _spvm.UcList1VM.SelectedItem = null;
            _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(x => x.Key == "1").FirstOrDefault();
        }
        #endregion
    }
}
