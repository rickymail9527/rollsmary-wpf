using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.Store.ViewModel {
    //OP#30681 20190707 股東下線設定RollsMark版(凍結)) 凍結下線存款
    public class AgentProfileHoldChipTranLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            _spvm = null;

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentProfileHoldChipTranLstViewModel>(TypeKey);

        }
        private StoreRepository __repository = new StoreRepository();

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AGENTPROFILEHOLDCHIPTRANLST;
            TitleName = Lang.typeAGENTPROFILEHOLDCHIPTRANLST_Core;
            ModuleTitle = Lang.typeAGENTPROFILEHOLDCHIPTRANLST_Core;
            base.Set_ViewModel();
        }

        #region getters and setters
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowCurrCode = false,
                        pCompIsShowLocation = false,
                        pCompIsShowAllCompany = false,
                        pCompIsShowBPlayCompany = false
                    });
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.AgentCode,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //凍結編號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 3,
                        pText_Text = Lang.txtFundInHoldRefNo,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 4,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 5,
                        pUcList_ItemListName = Lang.global_txtStatus,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.HoldStatusLst.Options,
                    });
                    //_spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowCurrCode = false;
                    //_spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowDropDownComp = _spvm.UcCompanyVM.IsShowCurrCode = false;
                    _spvm.UcDateTimePeriodVM.IsShowDateShift = _spvm.UcDateTimePeriodVM.IsShowTime = false;
                    _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
                    _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(x => x.Key == "O").FirstOrDefault();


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

        private ObservableCollection<GetAgentProfileHoldChipTranListResult> _agentProfileHoldChipTranList;
        public ObservableCollection<GetAgentProfileHoldChipTranListResult> AgentProfileHoldChipTranList {

            get { return _agentProfileHoldChipTranList; }
            set { Set(() => AgentProfileHoldChipTranList, ref _agentProfileHoldChipTranList, value); }

        }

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
        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(x => x.Key == "O").FirstOrDefault();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }
        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }
        public override void Run_AddCommand() {
            base.Run_AddCommand();
        }


        #endregion

        #region private function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetAgentProfileHoldChipTranListRt _rt = new GetAgentProfileHoldChipTranListRt() {
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pRefNo = _spvm.wText1,
                    pStartDate = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pEndDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pHoldStatus = _spvm.UcList1VM.Key
                };
                GetAgentProfileHoldChipTranListRp _c = await __repository.GetAgentProfileHoldChipTranListAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        AgentProfileHoldChipTranList = new ObservableCollection<GetAgentProfileHoldChipTranListResult>(_c.wLst);
                        _UcPagerVM.RecordCount = AgentProfileHoldChipTranList.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (AgentProfileHoldChipTranList != null) {
                            AgentProfileHoldChipTranList.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

            } catch (Exception) {
                throw;
            } finally {
                IsBusy = false;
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

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bFunctionCd = "Edit" }, ViewModelCode.AGENTPROFILEHOLDCHIPTRANLST);
        }

        public override async void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam.bFunctionCd == "Edit") {
                GetAgentProfileHoldChipTranListResult _result = (GetAgentProfileHoldChipTranListResult)pParam.bData;
                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "",
                    new FinancialCentreModel() {
                        bFunctionCd = ViewModelCode.AGENTPROFILEHOLDCHIPTRANLST,
                        bActionType = ActionType.INSERT,
                        pDisplayType = FinancialDisplayType.HOLD_WITHDRAWAL,
                        bAgentCodeIn = _result.AgentCodeIn,
                        wCurrCode = _result.CurrCode,
                        wAmount = _result.HoldChipAmt,
                        wFinancialServiceType = "WITHDRAWAL",
                        //bMsg = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCName,
                        bRefNo = _result.FreezeRefNo,
                        //bData = new ModelBase { bRowID = _result.RowID, }
                    }, true, ActionType.INSERT);
                LoadData();
            }

        }

        #endregion
    }
}
