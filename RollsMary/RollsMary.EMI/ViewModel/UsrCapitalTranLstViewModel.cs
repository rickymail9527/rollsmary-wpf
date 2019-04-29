using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.EMI.EMIService;
using RollsMary.EMI.Service;
using RollsMary.EMI.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.EMI.ViewModel {
    public class UsrCapitalTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrCapitalTranLstViewModel>(TypeKey);
        }

        private EMIRepository __repository = new EMIRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.USRCAPITALTRANLST;
            ModuleTitle = Lang.txtUsrCapitalTran;
            base.TitleName = Lang.txtUsrCapitalTran;
            base.Set_ViewModel();
        }
        public override void Preload() {

            this.capitalType = 'M';
            __spvm.SearchPanelModel.Add(new SearchPanelModel {
                pSeq = 6,
                pControl = SearchControl.Text3,
                pVisibility = true,
                pParentPanel = ParentPanel.AdvPanel,
                pText_Text = Lang.txtIssueInterestDate
            });

            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }
            Set_CommandEnable(CommandLst.AddCommand, false);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_Base_Command(CommandLst.SearchCommand);
        }

        private ObservableCollection<GetUsrCapitalTranResult> _CapitalTranResult;
        public ObservableCollection<GetUsrCapitalTranResult> CapitalTranResult { get { return _CapitalTranResult; } set { Set(() => CapitalTranResult, ref _CapitalTranResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pSeq = 1,
                    //    pVisibility = true,
                    //    pControl = SearchControl.AgentCode,
                    //    pParentPanel = ParentPanel.NormalPanel
                    //});
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pSeq = 1,
                    //    pVisibility = true,
                    //    pControl = SearchControl.Text1,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pText_Text = Lang.txtStaffName
                    //});
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 1,
                        pControl = SearchControl.UsrId,
                        pVisibility = true,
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
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pSeq = 4,
                    //    pControl = SearchControl.Text1,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.AdvPanel,
                    //    pText_Text = Lang.global_txtName
                    //});
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 5,
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.global_txtRefNo
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 7,
                        pControl = SearchControl.CheckBox1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = Lang.txtShowStoreOutstanding
                    });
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
            __PageAgentCodeIn = SysInfo.mSysTable.Where(m => m.wItemCode == "AGENTFORUSR").FirstOrDefault().wValue;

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
            CreatePopup(typeof(UsrCapitalTranDtlView), typeof(UsrCapitalTranDtlView).Name, new ModelBase() {
                bFunctionCd = ViewModelCode.USRCAPITALTRANDTL,
                bActionType = ActionType.INSERT
            }, true, ActionType.INSERT);
            //CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN",
            //    new FinancialCentreModel { pDisplayType = capitalType == 'M' ? FinancialDisplayType.MTHINTEREST_DEPOSIT : FinancialDisplayType.HOLD_DEPOSIT }, true, ActionType.INSERT, false);

            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCapitalTran_EMIResult>(pListView);
        //}

        //public override void Run_ExportCommand() {
        //    OnExportExcel();
        //    base.Run_ExportCommand();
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

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                int _dayIssueInterest = 0;
                Int32.TryParse(__spvm.wText3, out _dayIssueInterest);
                GetUsrCapitalTranRp _u = await __repository.GetUsrCapitalTranAsync(new GetUsrCapitalTranRt() {
                    pAgentCodeIn = SysInfo.mSysTable.Where(m => m.wItemCode == "AGENTFORUSR").FirstOrDefault().wValue,
                    pAgentCName = __spvm.wText1,
                    pUsrRid = __spvm.UcStaffVM.wRowId,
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
                    pShowStoreOutstanding = (__spvm.wCheckBox1 ?? "").FirstOrDefault(),
                    pDayIssueInterest = _dayIssueInterest,
                    bSort = _UcPagerVM.SortParam,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        CapitalTranResult = new ObservableCollection<GetUsrCapitalTranResult>(_u.wLst);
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
            GetUsrCapitalTranResult selectedItem = (GetUsrCapitalTranResult)pRecord;
            CreatePopup(typeof(UsrCapitalTranDtlView), typeof(UsrCapitalTranDtlView).Name, new ModelBase() {
                bRowID = selectedItem.RowID,
                bFunctionCd = ViewModelCode.USRCAPITALTRANDTL,
                bActionType = ActionType.EDIT
            }, true, ActionType.EDIT);
            //CreatePopup(typeof(CapitalTranDtlView), typeof(CapitalTranDtlView).Name, new ModelBase() {
            //    bRowID = selectedItem.RowID,
            //    bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_M_LST ? ViewModelCode.CAPITALTRAN_M_DTL : ViewModelCode.CAPITALTRAN_H_DTL,
            //    bActionType = ActionType.EDIT
            //}
            //    , true, ActionType.EDIT);
            //Check_ActionCodeProcess("EDIT", new RowIdModel() { RowId = ((GetCapitalTran_EMIResult)pRecord).RowID,ActionType = ActionType.EDIT });
        }

        private void WithdrawData(object pRecord) {
            GetUsrCapitalTranResult selectedItem = (GetUsrCapitalTranResult)pRecord;
            CreatePopup(typeof(UsrCapitalTranDtlView), typeof(UsrCapitalTranDtlView).Name, new ModelBase() {
                bRowID = selectedItem.RowID,
                bFunctionCd = ViewModelCode.USRCAPITALTRANDTL,
                bActionType = ActionType.UPDATE
            }, true, ActionType.UPDATE);
            //CreatePopup(typeof(CapitalTranDtlWithdrawView), typeof(CapitalTranDtlView).Name, new ModelBase() {
            //    bRowID = selectItem.RowID,
            //    bFunctionCd = FunctionCd == ViewModelCode.CAPITALTRAN_M_LST ? ViewModelCode.CAPITALTRAN_M_DTL_WD : ViewModelCode.CAPITALTRAN_H_DTL_WD,
            //    bActionType = ActionType.INSERT
            //}, true, ActionType.INSERT);
            //CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
            //    pDisplayType = capitalType == 'M' ? FinancialDisplayType.MTHINTEREST_WITHDRAWAL : FinancialDisplayType.HOLD_WITHDRAWAL,
            //    bRowID = ((GetCapitalTran_EMIResult)pRecord).RowID,
            //    bRefNo = ((GetCapitalTran_EMIResult)pRecord).wRefNo,
            //    bAgentCodeIn = ((GetCapitalTran_EMIResult)pRecord).wAgentCodeIn
            //}, true, ActionType.UPDATE, false);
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

        //private void OnExportExcel() {
        //    String strExtend = string.Format("pReport={0}&pAgentCName={1}&pCompNo={2}&pAgentCodeIn={3}"
        //                                        + "&pFDate={4}&pTDate={5}"
        //                                        + "&pType={6}&pTranType={7}&pLineGrp={8}&pStatus={9}&pIssueInterestDay={10}&pRefNo={11}"
        //                                        , "rCapitalTranReport", __spvm.wText1, __spvm.UcCompanyVM.wCompNo, __spvm.UcAgentCodeVM.wAgentCodeIn
        //                                        , (SearchPanelVM.UcDateTimePeriodVM.wFmTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wFmTime).ToString(ConstantString.STR_DATETIME), (SearchPanelVM.UcDateTimePeriodVM.wToTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wToTime).ToString(ConstantString.STR_DATETIME)
        //                                        , this.capitalType, (__spvm.wCheckBox1 == "Y") ? "CS" : "", LoginInfo.wLineGrp,
        //                                        (__spvm.wCheckBox1 == "Y") ? "O" : "",
        //                                        __spvm.wText3, __spvm.wText2);
        //    Call_ExcelExport(strExtend, "rCapitalTranReport");
        //}

        private void OnPopDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetUsrCapitalTranResult)pRecord).wGuid, "EMI");
        }

        //private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
        //    IsBusy = true;
        //    try {
        //        GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
        //        if (_rp == null) return;
        //        if (_rp.msg == ConstantString.STR_OK) {
        //            GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
        //            if (_grp.msg == "OK") {
        //                if (_grp.pData == null || _grp.pData.Length == 0)
        //                    throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
        //                Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
        //            } else {
        //                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
        //            }
        //        } else {
        //            //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
        //        }
        //    } catch (Share.Helper.CustomException _ce) {
        //        ShowMessage(_ce.dialogType, _ce.Message);
        //    } catch (Exception ex) {
        //        throw ex;
        //    } finally {
        //        IsBusy = false;
        //    }
        //}

        #endregion

    }
}