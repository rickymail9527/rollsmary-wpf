using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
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
    public class SpecialAgentCategoryLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpecialAgentCategoryLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        #region Constructor
        public SpecialAgentCategoryLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;

        }
        #endregion

        #region getters and setters
        //   Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SpecialAgentCagegoryOptLst.Options, pUcList_ItemListName = Lang.wUsageType });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.AgentCode,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                }
                return _spvm;
            }
        }

        private ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> _AgentCategoryLstResult;
        public ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> AgentCategoryLstResult {
            get { return _AgentCategoryLstResult; }
            set { Set(() => AgentCategoryLstResult, ref _AgentCategoryLstResult, value); }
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

        #endregion

        #region Command
        //Grid Command

        private ICommand _delGrid;
        public ICommand delGrid {
            get {
                if (_delGrid == null) {
                    _delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return _delGrid;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SPECIALAGENTCATEGORYLST;
            TitleName = Lang.typeSPECIALAGENTCATEGORYLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new EditAgentCategoryMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageAgentCategoryDtl(_param);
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
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }



        #endregion

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;

                GetAgentCategoryLst_ByAgentCodeInRt _rt = new GetAgentCategoryLst_ByAgentCodeInRt();
                _rt.pType = _spvm.UcList1VM.Key;
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetAgentCategoryLst_ByAgentCodeInRp _c = await _repository.GetAgentCategoryLst_ByAgentCodeInAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        AgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult>(_c.wLst);
                        _UcPagerVM.RecordCount = AgentCategoryLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        AgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult>();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
                IsBusy = false;
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void DelData(object pRecord) {
            Check_ActionCodeProcess("DELETE", new EditAgentCategoryMessage() { bData = pRecord, bActionType = ActionType.DELETE, RowId = ((GetAgentCategoryLst_ByAgentCodeInResult)pRecord).RowID, pActionType = 'D' });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pParam.bActionType == ActionType.DELETE) {
                if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                }
                DeleteDevice(pParam);
            } else {
                CreatePageAgentCategoryDtl(pParam);
            }
        }

        private void CreatePageAgentCategoryDtl(ModelBase pParam) {
            CreatePage(typeof(SpecialAgentCategoryDtlView).Module.Name, typeof(SpecialAgentCategoryDtlView).FullName, ViewModelCode.SPECIALAGENTCATEGORYDTL, pParam, pParam.bActionType);
        }

        private async void DeleteDevice(ModelBase pParam) {
            if (pParam is EditAgentCategoryMessage) {
                GetAgentCategoryLst_ByAgentCodeInResult _AgentCategoryResult = pParam.bData as GetAgentCategoryLst_ByAgentCodeInResult;

                SetBaseRp _rtn = await _repository.SetAgentCategory(new List<GetAgentCategoryLstResult>() { new GetAgentCategoryLstResult { RowID = _AgentCategoryResult.RowID } }, 'D');//由於這裡用類結構轉換的話不是很好，直接傳RowID就好
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    ProcessSMS(_AgentCategoryResult, 'D');
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
                LoadData();
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        private void ProcessSMS(GetAgentCategoryLst_ByAgentCodeInResult pAgentCagegoryData, char pActionType) {
            try {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();

                _smsModel.SMSType = SMSTemplateType.SMS_SPECIAL_AGENT_CATEGORY;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;

                _smsModel.pSMSSpecialAgentCategoryModel = new Share.Models.SMS.SMSSpecialAgentCategoryModel();
                _smsModel.pSMSSpecialAgentCategoryModel.wActionType = pActionType;
                _smsModel.pSMSSpecialAgentCategoryModel.wUpdDtStr = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);
                _smsModel.pSMSSpecialAgentCategoryModel.wAgentListStr = string.Format("{0} {1}(rollsmary://{2})", pAgentCagegoryData.wValue_Display, pAgentCagegoryData.wValue_CName, pAgentCagegoryData.wValue);

                smsModelList.Add(_smsModel);

                BaseSetSMS(smsModelList);
            } finally {

            }
        }
        #endregion

    }
}
