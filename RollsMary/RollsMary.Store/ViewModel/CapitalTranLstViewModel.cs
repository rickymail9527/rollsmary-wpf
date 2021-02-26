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
    public class CapitalTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            if (__spvm != null)
            {
                __spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                __spvm.Cleanup();
            }


            // __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CapitalTranLstViewModel>(TypeKey);
        }

        private StoreRepository __repository = new StoreRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "ALLPASS_INCODE"; //ViewModelCode.CAPITALTRAN_M_LST;
            ModuleTitle = Lang.txtCapitalTranM;
            base.TitleName = Lang.txtCapitalTranM;
            base.Set_ViewModel();
        }
        public override void Preload() {

            if (ParamIn != null) {
                if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_M_LST) {

                    TitleName = Lang.txtCapitalTranM;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_M_LST;
                    ModuleTitle = Lang.txtCapitalTranM;
                    this.capitalType = 'M';
                    EstUnHoldDateWidth = "0";
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 9,
                        pControl = SearchControl.Text3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.txtIssueInterestDate
                    });
                } else {
                    TitleName = Lang.txtCapitalTranH;
                    base.FunctionCd = ViewModelCode.CAPITALTRAN_H_LST;
                    ModuleTitle = "CapitalTran H Lst";
                    this.capitalType = 'H';
                    EstUnHoldDateWidth = "0";
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsAll,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemListName = Lang.txtCRMDept,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING)
                    {
                        EstUnHoldDateWidth = "auto";
                        __spvm.UcList1VM.SelectedItem = __spvm.UcList1VM.ItemList.FirstOrDefault(m => m.Key == "ROOM");
                        __spvm.SearchPanelModel.Add(new SearchPanelModel
                        {
                            pSeq = 4,
                            pControl = SearchControl.CheckBox2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCheckBox_Text = Lang.txtShowStoreOutstanding,
                            pName = "StoreOutstandingNorm"
                        });
                        __spvm.SearchPanelModel.Add(new SearchPanelModel
                        {
                            pSeq = 5,
                            pControl = SearchControl.Date,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.wEstUnHoldDate,
                            pDateIsShowYear = false,
                            pDateIsShowYearMth = false,
                            pDateIsShowDate = true,
                            pName = "wEstUnHoldDate"
                        });

                        // 
                        __spvm.SearchPanelModel[__spvm.SearchPanelModel.FindIndex(p=>p.pName == "StoreOutstandingAdv")].pVisibility = false;
                        __spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
                    }
                    else
                        __spvm.UcList1VM.SelectedItem = __spvm.UcList1VM.ItemList.FirstOrDefault(m => m.Key == LoginInfo.wDept);
                        
                        
                }
            }
            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }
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
                        pSeq = 6,
                        pVisibility = true
                        ,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 7,
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.global_txtName
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 8,
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.global_txtRefNo
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 10,
                        pControl = SearchControl.CheckBox1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtShowStoreOutstanding,
                        pName = "StoreOutstandingAdv"
                    });
                }
                

                return __spvm;
            }
        }



        void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e)
        {
            if (__spvm.UcList1VM?.SelectedItem?.Key == "ROOM")
            {
                __spvm.SearchPanelModel[__spvm.SearchPanelModel.FindIndex(p => p.pName == "StoreOutstandingNorm")].pVisibility = true;
                __spvm.SearchPanelModel[__spvm.SearchPanelModel.FindIndex(p => p.pName == "StoreOutstandingAdv")].pVisibility = false;
                __spvm.SearchPanelModel[__spvm.SearchPanelModel.FindIndex(p => p.pName == "wEstUnHoldDate")].pVisibility = true;
            }
            else
            {
                __spvm.SearchPanelModel[__spvm.SearchPanelModel.FindIndex(p => p.pName == "StoreOutstandingNorm")].pVisibility = false;
                __spvm.SearchPanelModel[__spvm.SearchPanelModel.FindIndex(p => p.pName == "StoreOutstandingAdv")].pVisibility = true;
                __spvm.SearchPanelModel[__spvm.SearchPanelModel.FindIndex(p => p.pName == "wEstUnHoldDate")].pVisibility = false;
            }

            __spvm.RefreshLayout();
        }




        private char __capitalType;
        public char capitalType {
            get { return __capitalType; }
            set {
                Set(() => capitalType, ref __capitalType, value);
            }
        }

        private string __EstUnHoldDateWidth;
        public string EstUnHoldDateWidth
        {
            get { return __EstUnHoldDateWidth; }
            set
            {
                Set(() => EstUnHoldDateWidth, ref __EstUnHoldDateWidth, value);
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
            //        CreatePopup(typeof(CapitalTranDtlView), typeof(CapitalTranDtlView).Name, new ModelBase() {
            //            bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_M_LST ? ViewModelCode.CAPITALTRAN_M_DTL : ViewModelCode.CAPITALTRAN_H_DTL,
            //            bActionType = ActionType.INSERT
            //        }
            //, true, ActionType.INSERT);
            CreatePopup(typeof(FinancialCentreView_Inactive), "FINANCIALCENTRE_RTN",
                new FinancialCentreModel { pDisplayType = capitalType == 'M' ? FinancialDisplayType.MTHINTEREST_DEPOSIT : FinancialDisplayType.HOLD_DEPOSIT
                , wCRMSkipAuth = ((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING
                , wCRMSkipIVR = ((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING
                , wIsShowDollar = ((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING }
                , true, ActionType.INSERT, false);

            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCapitalTran_StoreResult>(pListView);
        //}

        public override void Run_ExportCommand() {
            OnExportExcel();
            base.Run_ExportCommand();
        }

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

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                int _dayIssueInterest = 0;
                Int32.TryParse(__spvm.wText3, out _dayIssueInterest);
                GetCapitalTran_StoreRp _u = await __repository.GetCapitalTran_StoreAsync(new GetCapitalTran_StoreRt() {
                    pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn,
                    pAgentCName = __spvm.wText1,
                    pLineGrp = LoginInfo.wLineGrp,
                    pType = capitalType,
                    pTranType = "",
                    pRefNo = __spvm.wText2,
                    pLocation = __spvm.UcCompanyVM.wLocation,
                    pLocationGrp = "",
                    pCompNo = __spvm.UcCompanyVM.wCompNo,
                    bCageCodeIn = __spvm.UcCompanyVM.wCageCodeIn,
                    pCurrCode = __spvm.UcCompanyVM.wCurrCode,
                    pFmDate = __spvm.UcDateTimePeriodVM.wFmDateTime,
                    pToDate = __spvm.UcDateTimePeriodVM.wToDateTime,
                    pShowStoreOutstanding = (__spvm.UcList1VM?.SelectedItem?.Key == "ROOM" ) ? (__spvm.wCheckBox2 ?? "").FirstOrDefault() : (__spvm.wCheckBox1 ?? "").FirstOrDefault(),
                    pDayIssueInterest = _dayIssueInterest,
                    pDept = __spvm.UcList1VM?.SelectedItem?.Key ?? "",
                    pEstUnHoldDate = (__spvm.UcList1VM?.SelectedItem?.Key == "ROOM") ?  __spvm.UcDateVM?.wDate ?? null : null,
                    bSort = _UcPagerVM.SortParam,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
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
            CreatePopup(typeof(CapitalTranDtlView), typeof(CapitalTranDtlView).Name, new ModelBase() {
                bRowID = selectedItem.RowID,
                bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_M_LST ? ViewModelCode.CAPITALTRAN_M_DTL : ((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING ? ViewModelCode.CAPITALTRAN_H_LST_BOOKING : ViewModelCode.CAPITALTRAN_H_DTL,
                bActionType = ActionType.EDIT
            }
                , true, ActionType.EDIT);
            //Check_ActionCodeProcess("EDIT", new RowIdModel() { RowId = ((GetCapitalTran_StoreResult)pRecord).RowID,ActionType = ActionType.EDIT });
        }

        private void WithdrawData(object pRecord) {
            GetCapitalTran_StoreResult selectItem = (GetCapitalTran_StoreResult)pRecord;
            //CreatePopup(typeof(CapitalTranDtlWithdrawView), typeof(CapitalTranDtlView).Name, new ModelBase() {
            //    bRowID = selectItem.RowID,
            //    bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_M_LST ? ViewModelCode.CAPITALTRAN_M_DTL_WD : ViewModelCode.CAPITALTRAN_H_DTL_WD,
            //    bActionType = ActionType.INSERT
            //}, true, ActionType.INSERT);
            CreatePopup(typeof(FinancialCentreView_Inactive), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                pDisplayType = capitalType == 'M' ? FinancialDisplayType.MTHINTEREST_WITHDRAWAL : FinancialDisplayType.HOLD_WITHDRAWAL,
                bRowID = ((GetCapitalTran_StoreResult)pRecord).RowID,
                bRefNo = ((GetCapitalTran_StoreResult)pRecord).wRefNo,
                bAgentCodeIn = ((GetCapitalTran_StoreResult)pRecord).wAgentCodeIn,
                wCurrCode = ((GetCapitalTran_StoreResult)pRecord).wCurrCode,
                wCRMSkipAuth = ((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING,
                wCRMSkipIVR = ((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING,
                wIsShowDollar = ((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_H_LST_BOOKING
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

        private void OnExportExcel() {
            String strExtend = string.Format("pReport={0}&pAgentCName={1}&pCompNo={2}&pAgentCodeIn={3}"
                                                + "&pFDate={4}&pTDate={5}"
                                                + "&pType={6}&pTranType={7}&pLineGrp={8}&pStatus={9}&pIssueInterestDay={10}&pRefNo={11}&pDept={12}"
                                                , "rCapitalTranReport", __spvm.wText1, __spvm.UcCompanyVM.wCompNo, __spvm.UcAgentCodeVM.wAgentCodeIn
                                                , (SearchPanelVM.UcDateTimePeriodVM.wFmTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wFmTime).ToString(ConstantString.STR_DATETIME), (SearchPanelVM.UcDateTimePeriodVM.wToTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wToTime).ToString(ConstantString.STR_DATETIME)
                                                , this.capitalType, (__spvm.wCheckBox1 == "Y") ? "CS" : "", LoginInfo.wLineGrp,
                                                (__spvm.wCheckBox1 == "Y") ? "O" : "",
                                                __spvm.wText3, __spvm.wText2, __spvm.UcList1VM?.SelectedItem?.Key ?? "");
            Call_ExcelExport(strExtend, "rCapitalTranReport");
        }

        private void OnPopDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetCapitalTran_StoreResult)pRecord).wGuid);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (Share.Helper.CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        #endregion


    }
}