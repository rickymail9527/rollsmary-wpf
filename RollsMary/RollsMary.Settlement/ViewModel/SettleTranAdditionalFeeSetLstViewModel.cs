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

        /* @20200125 - SUNERP-6508 OP#42456,月結加入額外支出 */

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

                   
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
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

                    ////貨幣
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { 
                    //    pControl = SearchControl.CurrCode, 
                    //    pSeq = 3, 
                    //    pVisibility = true, 
                    //    pCompIsShowCurrCode = false,
                    //    pParentPanel = ParentPanel.NormalPanel 
                    //});;

                    //貨幣
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 3,
                        pUcList_ItemListName = Lang.wCurrCode,
                        pUcList_ItemList = Share.Global.OptionLst.CurrCodeLst.OptionsAll,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel,
                    });


                }
                return _spvm;
            }
        }

   

        private ObservableCollection<GeteSettleTranAdditionalFeeResult> _AdditionalFeeLstResult;
        public ObservableCollection<GeteSettleTranAdditionalFeeResult> AdditionalFeeLstResult {
            get { return _AdditionalFeeLstResult; }
            set { Set(() => AdditionalFeeLstResult, ref _AdditionalFeeLstResult, value); }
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
            FunctionCd = ViewModelCode.SETTLEADDFEESETLST;
            TitleName = Lang.typeSETTLEADDFEESETLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT};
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

                GeteSettleTranAdditionalFeeRt _rt = new GeteSettleTranAdditionalFeeRt();
                _rt.pRowID = 0;
                _rt.pYearMth = string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth) ?  "": _spvm.UcDateVM.wYearMth;
                _rt.pCurrCode = SearchPanelVM.UcList2VM.SelectedItem == null ? "" : SearchPanelVM.UcList2VM.SelectedItem.Key;
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? "" :  _spvm.UcAgentCodeVM.wAgentCodeIn;
                _rt.pTop =  long.MaxValue;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GeteSettleTranAdditionalFeeRp _c = await _repository.GeteSettleTranAdditionalFee(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        AdditionalFeeLstResult = new ObservableCollection<GeteSettleTranAdditionalFeeResult>(_c.wLst);
                        //_UcPagerVM.RecordCount = AgentCategoryLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        AdditionalFeeLstResult = new ObservableCollection<GeteSettleTranAdditionalFeeResult>();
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

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT, bRowID = (long)((GeteSettleTranAdditionalFeeResult)pRecord).RowID}, ViewModelCode.SETTLEADDFEESETLST);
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
