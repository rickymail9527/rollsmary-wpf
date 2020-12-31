using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using RollsMary.Store.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Store.ViewModel {
    public class CapitalTranBLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CapitalTranBLstViewModel>(TypeKey);
        }

        private StoreRepository __repository = new StoreRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CAPITALTRAN_F_LST;
            ModuleTitle = Lang.txtCapitalTranFLst;
            TitleName = Lang.txtCapitalTranFLst;
            base.Set_ViewModel();
        }
        public override void Preload() {
            //ShowCapitalFWidth = "0";
            HideColumns = "1,11";
            if (ParamIn != null) {
                if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_F_LST) {

                    TitleName = Lang.txtCapitalTranFLst;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_F_LST;
                    ModuleTitle = Lang.txtCapitalTranFLst;
                    this.capitalType = 'F';
                    //ShowCapitalFWidth = "Auto";
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FF_LST) {

                    TitleName = Lang.txtCapitalTranFFLst;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_FF_LST;
                    ModuleTitle = Lang.txtCapitalTranFFLst;
                    this.capitalType = 'F';
                    HideColumns = "";
                    //ShowCapitalFWidth = "Auto";
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FY_LST) {

                    TitleName = Lang.txtCapitalTranFYLst;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_FY_LST;
                    ModuleTitle = Lang.txtCapitalTranFYLst;
                    this.capitalType = 'F';
                    HideColumns = "";
                    //ShowCapitalFWidth = "Auto";
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_S_LST) {
                    TitleName = Lang.txtCapitalTranSLst;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_S_LST;
                    ModuleTitle = Lang.txtCapitalTranSLst;
                    this.capitalType = 'S';
                    HideColumns = "1,11,12,13";
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_C_LST) {
                    TitleName = Lang.txtCapitalTranCLst;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_C_LST;
                    ModuleTitle = Lang.txtCapitalTranCLst;
                    this.capitalType = 'C';
                    HideColumns = "1,11,12,13";
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_Y_LST) {
                    TitleName = Lang.txtCapitalTranYLst;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_Y_LST;
                    ModuleTitle = Lang.txtCapitalTranYLst;
                    this.capitalType = 'Y';
                    HideColumns = "1,11,12,13";
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_O_LST) {
                    TitleName = Lang.txtCapitalTranOLst;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_O_LST;
                    ModuleTitle = Lang.txtCapitalTranOLst;
                    this.capitalType = 'O';
                    HideColumns = "1,11,12,13";
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_G_LST) {
                    TitleName = Lang.txtCapitalTranGLst;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_G_LST;
                    ModuleTitle = Lang.txtCapitalTranGLst;
                    this.capitalType = 'G';
                    HideColumns = "1,11,12,13";
                }
            }
            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }

            __spvm = null;
            RaisePropertyChanged("SearchPanelVM");

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();

            if (pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        private ObservableCollection<GetCapitalTran_StoreResult> _CapitalTranResult;
        public ObservableCollection<GetCapitalTran_StoreResult> CapitalTranResult { get { return _CapitalTranResult; } set { Set(() => CapitalTranResult, ref _CapitalTranResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 1,
                        pVisibility = true,
                        pControl = SearchControl.AgentCode,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company
                        ,
                        pSeq = 2,
                        pVisibility = true
                        ,
                        pParentPanel = ParentPanel.NormalPanel
                        ,
                        pCompIsShowAllLocation = false
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod
                        ,
                        pSeq = 3,
                        pVisibility = true
                        ,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    if (this.capitalType == 'F') {
                        __spvm.SearchPanelModel.Add(new SearchPanelModel {
                            pSeq = 4,
                            pControl = SearchControl.UcList1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RollsMary.Share.Global.OptionLst.CapitalTranMTypeLst.Options,
                            pUcList_ShowType = Base.Model.UcListShowType.ComboBox,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ItemListName = Lang.txtCapitalMType
                        });

                        __spvm.SearchPanelModel.Add(new SearchPanelModel {
                            pSeq = 6,
                            pControl = SearchControl.UcList2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RollsMary.Share.Global.OptionLst.wStatusLst.Options,
                            pUcList_ShowType = Base.Model.UcListShowType.ComboBox,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ItemListName = Lang.wStatus
                        });
                        __spvm.SearchPanelModel.Add(new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 7,
                            pText_Text = Lang.wRefNo,
                            pVisibility = true,
                            pParentPanel = ParentPanel.AdvPanel
                        });
                    }
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 5,
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.global_txtName
                    });

                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 7,
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.txtIOURefNo
                    });

                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pSeq = 7,
                    //    pControl = SearchControl.CheckBox1,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.AdvPanel,
                    //    pCheckBox_Text = Lang.txtShowStoreOutstanding
                    //});
                }
                return __spvm;
            }
        }

        private char __capitalType;
        public char capitalType {
            get { return __capitalType; }
            set {
                Set(() => capitalType, ref __capitalType, value);
            }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            __spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //Set_Transfer(new Share.Models.TransferModel(), true);
            //LoadData();
            SearchStr_Org = __spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        public override void Run_AddCommand() {
            //        CreatePopup(typeof(CapitalTranBDtlView), typeof(CapitalTranBDtlView).Name, new ModelBase() {
            //            bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_F_LST ? ViewModelCode.CAPITALTRAN_F_DTL :
            //            FunctionCd == ViewModelCode.CAPITALTRAN_FF_LST ? ViewModelCode.CAPITALTRAN_FF_DTL :
            //            FunctionCd == ViewModelCode.CAPITALTRAN_FY_LST ? ViewModelCode.CAPITALTRAN_FY_DTL :
            //            FunctionCd == ViewModelCode.CAPITALTRAN_S_LST ? ViewModelCode.CAPITALTRAN_S_DTL :
            //            FunctionCd == ViewModelCode.CAPITALTRAN_C_LST ? ViewModelCode.CAPITALTRAN_C_DTL :
            //            FunctionCd == ViewModelCode.CAPITALTRAN_Y_LST ? ViewModelCode.CAPITALTRAN_Y_DTL : ViewModelCode.CAPITALTRAN_O_DTL,
            //            bActionType = ActionType.INSERT
            //        }
            //, true, ActionType.INSERT);

            var _tmpType = FinancialDisplayType.CAPITAL_DEPOSIT;

            switch (capitalType) {
                case 'F':
                    _tmpType = FinancialDisplayType.FREEZE;
                    break;
                case 'G':
                    _tmpType = FinancialDisplayType.GROUPM_DEPOSIT;
                    break;
                default:
                    _tmpType = FinancialDisplayType.CAPITAL_DEPOSIT;
                    break;
            }

            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                pDisplayType = _tmpType /*capitalType == 'F' ? FinancialDisplayType.FREEZE : FinancialDisplayType.CAPITAL_DEPOSIT*/
            }, true, ActionType.INSERT, false);

            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCapitalTran_StoreResult>(pListView);
        //}

        //Grid Command
        private ICommand __editGrid;
        public ICommand editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return __editGrid;
            }
        }

        private ICommand _PopDetail;
        public ICommand PopDetail {
            get {
                if (_PopDetail == null) {
                    _PopDetail = new RelayCommand<object>((param) => OnPopDetail(param));
                }
                return _PopDetail;
            }
        }

        private ICommand __withdrawGrid;
        public ICommand withdrawGrid {
            get {
                if (__withdrawGrid == null) {
                    __withdrawGrid = new RelayCommand<object>((param) => WithdrawData(param));
                }
                return __withdrawGrid;
            }
        }

        //private string __ShowCapitalFWidth;
        //public string ShowCapitalFWidth {
        //    get { return __ShowCapitalFWidth; }
        //    set { Set(() => ShowCapitalFWidth, ref __ShowCapitalFWidth, value); }
        //}

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                int _dayIssueInterest = 0;
                Int32.TryParse(__spvm.wText3, out _dayIssueInterest);
                GetCapitalTran_StoreRp _u = await __repository.GetCapitalTran_StoreAsync(new GetCapitalTran_StoreRt() {
                    pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pAgentCName = __spvm.wText1,
                    pLineGrp = LoginInfo.wLineGrp,
                    pType = capitalType,
                    pStatus = capitalType == 'F' ? __spvm.UcList2VM.SelectedItem.Key == "" ? new char() : __spvm.UcList2VM.SelectedItem.Key.First() : 'O',
                    pTranType = "",
                    //pRefNo = __spvm.wText2,
                    pLocation = __spvm.UcCompanyVM.wLocation,
                    pLocationGrp = "",
                    pCompNo = __spvm.UcCompanyVM.wCompNo,
                    bCageCodeIn = __spvm.UcCompanyVM.wCageCodeIn,
                    pCurrCode = __spvm.UcCompanyVM.wCurrCode,
                    pFmDate = __spvm.UcDateTimePeriodVM.wFmDateTime,
                    pToDate = __spvm.UcDateTimePeriodVM.wToDateTime,
                    pShowStoreOutstanding = 'N',
                    pDayIssueInterest = 0,
                    pIOUTType = __spvm.UcList1VM == null ? "" : __spvm.UcList1VM.SelectedValue,

                    bSort = _UcPagerVM.SortParam,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    pIOURefNo = __spvm.wText2
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        CapitalTranResult = new ObservableCollection<GetCapitalTran_StoreResult>(_u.wLst);
                        _UcPagerVM.RecordCount = CapitalTranResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (CapitalTranResult != null)
                            CapitalTranResult.Clear();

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
            GetCapitalTran_StoreResult selectedItem = (GetCapitalTran_StoreResult)pRecord;
            CreatePopup(typeof(CapitalTranBDtlView), typeof(CapitalTranBDtlView).Name, new ModelBase() {
                bRowID = selectedItem.RowID,
                bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_F_LST ? ViewModelCode.CAPITALTRAN_F_DTL :
                FunctionCd == ViewModelCode.CAPITALTRAN_FF_LST ? ViewModelCode.CAPITALTRAN_FF_DTL :
                FunctionCd == ViewModelCode.CAPITALTRAN_FY_LST ? ViewModelCode.CAPITALTRAN_FY_DTL :
                FunctionCd == ViewModelCode.CAPITALTRAN_S_LST ? ViewModelCode.CAPITALTRAN_S_DTL :
                FunctionCd == ViewModelCode.CAPITALTRAN_G_LST ? ViewModelCode.CAPITALTRAN_G_DTL :
                FunctionCd == ViewModelCode.CAPITALTRAN_C_LST ? ViewModelCode.CAPITALTRAN_C_DTL :
                FunctionCd == ViewModelCode.CAPITALTRAN_Y_LST ? ViewModelCode.CAPITALTRAN_Y_DTL : ViewModelCode.CAPITALTRAN_O_DTL,
                bActionType = ActionType.EDIT
            }
                , true, ActionType.EDIT);
            //Check_ActionCodeProcess("EDIT", new RowIdModel() { RowId = ((GetCapitalTran_StoreResult)pRecord).RowID,ActionType = ActionType.EDIT });
        }

        private void OnPopDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetCapitalTran_StoreResult)pRecord).wGuid);
        }

        private void WithdrawData(object pRecord) {
            GetCapitalTran_StoreResult selectItem = (GetCapitalTran_StoreResult)pRecord;
            //CreatePopup(typeof(CapitalTranDtlWithdrawView), typeof(CapitalTranDtlWithdrawView).Name, new ModelBase() {
            //    bRowID = selectItem.RowID,
            //    bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_F_LST ? ViewModelCode.CAPITALTRAN_F_DTL_WD :
            //    FunctionCd == ViewModelCode.CAPITALTRAN_FF_LST ? ViewModelCode.CAPITALTRAN_FF_DTL_WD : ViewModelCode.CAPITALTRAN_FY_DTL_WD,
            //    bActionType = ActionType.INSERT
            //}, true, ActionType.INSERT);
            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                pDisplayType = capitalType == 'F' ? FinancialDisplayType.FREEZE : FinancialDisplayType.CAPITAL_WITHDRAWAL,
                bRowID = ((GetCapitalTran_StoreResult)pRecord).RowID,
                bAgentCodeIn = ((GetCapitalTran_StoreResult)pRecord).wAgentCodeIn,
                wCurrCode = ((GetCapitalTran_StoreResult)pRecord).wCurrCode
            }, true, ActionType.UPDATE, false);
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
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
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