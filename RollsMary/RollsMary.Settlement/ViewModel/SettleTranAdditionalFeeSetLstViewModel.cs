using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SettleTranAdditionalFeeSetLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleTranAdditionalFeeSetLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion private properties

        #region Constructor
        public SettleTranAdditionalFeeSetLstViewModel(ISettlementRepository pRepository) {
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
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.AgentCagegoryOptLst.OptionsAll, pUcList_ItemListName = Lang.wUsageType });
                    // _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });

                    // _spvm.UcDateVM.wYearMthText = Lang.txtInputPeriod;
                    // _spvm.UcDateVM.HasAllYearMthLst = true;


                    //公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Company,
                        //pCompIsShowAllCompany = false,
                        //pCompIsShowComp = false,
                        pCompIsShowAllLocation = false,
                        pCompIsShowCurrCode = false,
                        pCompIsShowAllCompany = false,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //週期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pVisibility = true,
                        pSeq = 2,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.global_txtYearMth,
                        pParentPanel = ParentPanel.NormalPanel,
                    });
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel
                    });


                }
                return _spvm;
            }
        }

        private ObservableCollection<GeteSettleTranAdditionalFeeResult> _AgentCategoryLstResult;
        public ObservableCollection<GeteSettleTranAdditionalFeeResult> AgentCategoryLstResult {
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
            FunctionCd = ViewModelCode.SETTLEADDFEESETLST;
            TitleName = Lang.typeSETTLEADDFEESETLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
          // ModelBase _param = new EditAgentCategoryMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            //CreatePageAgentCategoryDtl(_param);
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

                GeteSettleTranAdditionalFeeRt _rt = new GeteSettleTranAdditionalFeeRt();
                _rt.pRowID = 0;
               // _rt.pYearMth = _spvm.UcDateVM.wYearMth;
                _rt.pYearMth = string.Empty;
                _rt.pCurrCode = string.Empty;
                _rt.pAgentCodeIn = string.Empty;
                //_rt.pAgentCodeIn = _spvm.UcAgentCodeVM.AgentCodeResult;
                _rt.pTop =  long.MaxValue;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GeteSettleTranAdditionalFeeRp _c = await _repository.GeteSettleTranAdditionalFee(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        AgentCategoryLstResult = new ObservableCollection<GeteSettleTranAdditionalFeeResult>(_c.wLst);
                        //_UcPagerVM.RecordCount = AgentCategoryLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        AgentCategoryLstResult = new ObservableCollection<GeteSettleTranAdditionalFeeResult>();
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
            //Check_ActionCodeProcess("DELETE", new EditAgentCategoryMessage() { bData = pRecord, bActionType = ActionType.DELETE, RowId = ((GetAgentCategoryLstResult)pRecord).RowID, pActionType = 'D' });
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
            CreatePage(typeof(SettleTranAdditionalFeeSetDtlView).Module.Name, typeof(SettleTranAdditionalFeeSetDtlView).FullName, ViewModelCode.SETTLEADDFEESETDTLT, pParam, pParam.bActionType);
        }

        private async void DeleteDevice(ModelBase pParam) {
            //if (pParam is EditAgentCategoryMessage) {
            //    GetAgentCategoryLstResult _AgentCategoryResult = pParam.bData as GetAgentCategoryLstResult;
            //    SetBaseRp _rtn = await _repository.SetAgentCategory(new List<GetAgentCategoryLstResult>() { new GetAgentCategoryLstResult { RowID = _AgentCategoryResult.RowID } }, 'D');//由於這裡用類結構轉換的話不是很好，直接傳RowID就好
            //    if (_rtn.msg == "OK") {
            //        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //        base.Run_CloseCommand();
            //    } else {
            //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            //    }
            //    LoadData();
            //}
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
        #endregion

    }
}
