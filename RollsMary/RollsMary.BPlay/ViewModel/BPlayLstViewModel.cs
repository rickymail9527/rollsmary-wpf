using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.BPlay.BPlayService;
using RollsMary.BPlay.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.BPlay.ViewModel {
    public class BPlayLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BPlayLstViewModel>(TypeKey);
            /************************************************/

        }

        private IBPlayRepository __repository;
        private Base.Service.IBaseRepository _baserepository = new Base.Service.BaseRepository();

        public BPlayLstViewModel(IBPlayRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BPLAY_LST;
            ModuleTitle = Lang.typeBPLAY_LST_Core;
            TitleName = Lang.typeBPLAY_LST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetBPlayTranAgentResult":
        //            base.Base_ListViewExport<GetBPlayTranAgentResult>(pListView);
        //            break;
        //        case "GetBPlayTranDtlResult":
        //            base.Base_ListViewExport<GetBPlayTranDtlResult>(pListView);
        //            break;
        //    }
        //}

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_HasAllCompShift = true });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Company,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCompIsShowCurrCode = false,
                            pCompIsShowLocation = false,
                            pCompIsShowAllCompany = true,
                            pCompIsShowBPlayCompany = false
                        });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wRefNo });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ShowType = UcListShowType.ComboBox, pUcList_ItemList = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options_All, pUcList_ItemListName = Lang.txtBPlayStatus });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDate_DateText = Lang.txtSettlementDate, pDateIsShowDate = true });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtRollTranYearMth });

                    __spvm.UcCompanyVM.IsBPlayCompany = true;
                    __spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    __spvm.UcCompanyVM.wCompanyText = Lang.txtSite;
                    __spvm.UcCompanyVM.IsShowComp = false;
                }
                return __spvm;
            }
        }


        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }

                return __UcPagerVM;
            }
        }

        #endregion

        #region Command

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            __spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override bool Before_AddCommand() {
            if (!new List<int>(Share.Global.Func.Get_ValueSource("BPLAYCOMPANY", false).Select(s => int.Parse(s.Key))).Contains(LoginInfo.wCompNo)) {
                ShowMessage(DialogType.Caution, Lang.txtNonBPlayGameSite);
                return false;
            }
            return base.Before_AddCommand();
        }
        public override void Run_AddCommand() {

            CreateFlowPopup(typeof(View.BPlayDtlView).Module.Name, typeof(View.BPlayDtlView).FullName, ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT }, new BPlayModel() { }, ActionType.INSERT);
            //CreatePage(typeof(View.BPlayDtlView).Module.Name, typeof(View.BPlayDtlView).FullName, ViewModelCode.BPLAY_DTL, new Model.BPlayModel() { }, ActionType.INSERT);

            base.Run_AddCommand();
        }

        private ICommand __EditCommand;
        public ICommand EditCommand {
            get {
                if (__EditCommand == null) {
                    __EditCommand = new RelayCommand<object>((param) => Edit_Data((GetBPlayTranDtlResult)param));
                }
                return __EditCommand;
            }
        }

        private ICommand __ContinueCommand;
        public ICommand ContinueCommand {
            get {
                if (__ContinueCommand == null) {
                    __ContinueCommand = new RelayCommand<object>((param) => Continue_Data((GetBPlayTranDtlResult)param));
                }
                return __ContinueCommand;
            }
        }

        private ICommand __ViewRelatedOutstandingCommand;
        public ICommand ViewRelatedOutstandingCommand {
            get {
                if (__ViewRelatedOutstandingCommand == null) {
                    __ViewRelatedOutstandingCommand = new RelayCommand<object>((param) => View_RelatedOutstanding((GetBPlayTranDtlResult)param));
                }
                return __ViewRelatedOutstandingCommand;
            }
        }
        #endregion

        #region Data Binding

        private ObservableCollection<GetBPlayTranDtlResult> __BPlayTranDtlData;
        public ObservableCollection<GetBPlayTranDtlResult> BPlayTranDtlData { get { return __BPlayTranDtlData; } set { Set(() => BPlayTranDtlData, ref __BPlayTranDtlData, value); } }

        private GetBPlayTranDtlResult __BPlayTranDtlItem;
        public GetBPlayTranDtlResult BPlayTranDtlItem { get { return __BPlayTranDtlItem; } set { Set(() => BPlayTranDtlItem, ref __BPlayTranDtlItem, value); Load_Ratio_Data(value); } }


        private ObservableCollection<GetBPlayTranAgentResult> __BPlayTranRatioData;
        public ObservableCollection<GetBPlayTranAgentResult> BPlayTranRatioData { get { return __BPlayTranRatioData; } set { Set(() => BPlayTranRatioData, ref __BPlayTranRatioData, value); } }


        #endregion

        #region Function

        private async void Load_Data() {
            int _num = 0;
            if (!String.IsNullOrEmpty(__spvm.wText2) && (__spvm.wText2.Length != 6 || !int.TryParse(__spvm.wText2, out _num))) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoYearMthWrong);
                return;
            }

            IsBusy = true;
            try {

                int _wCompNo = __spvm.UcCompanyVM.CompanyResult.Select(q => q.wCompNo == LoginInfo.wCompNo).Count() > 0 ? __spvm.UcCompanyVM.wCompNo : 0;
                string _wCageCodeIn = __spvm.UcCompanyVM.CompanyResult.Select(q => q.wCompNo == LoginInfo.wCompNo).Count() > 0 ? __spvm.UcCompanyVM.wCageCodeIn : "";

                GetBPlayTranDtlRp _u = await __repository.GetBPlayTranDtlAsync(new GetBPlayTranDtlRt() {
                    pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn,
                    pStartDate = __spvm.UcDateTimePeriodVM.wFmDateTime,
                    pEndDate = __spvm.UcDateTimePeriodVM.wToDateTime,
                    pGameSite = _wCompNo,
                    pBPlayTranRefNo = __spvm.wText1,
                    pSettleDate = __spvm.UcDateVM.wDate,
                    pStatusBPlay = __spvm.UcList1VM.Key,
                    pRollTranYearMth = __spvm.wText2,
                    pLineGrp = LoginInfo.wLineGrp,
                    pCageCodeIn = _wCageCodeIn,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize
                });

                if (_u.wRecordCount > 0) {

                    BPlayTranDtlData = new ObservableCollection<GetBPlayTranDtlResult>(_u.wLst);
                    __UcPagerVM.RecordCount = BPlayTranDtlData.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                    if (__spvm != null) {
                        __spvm.ShowShortSearchPanel();
                    }
                } else {
                    __UcPagerVM.RecordCount = 0;
                    BPlayTranDtlData = new ObservableCollection<GetBPlayTranDtlResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void Load_Ratio_Data(GetBPlayTranDtlResult pItem) {
            BPlayTranRatioData = null;

            if (pItem != null) {
                GetBPlayTranAgentRp _u = await __repository.GetBPlayTranAgentAsync(new GetBPlayRt() { pBPlayTranRID = pItem.wBPlayTranRID });
                if (_u.wRecordCount > 0) {
                    BPlayTranRatioData = new ObservableCollection<GetBPlayTranAgentResult>(_u.wLst);


                } else {
                    BPlayTranRatioData = new ObservableCollection<GetBPlayTranAgentResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
        }

        private void Edit_Data(GetBPlayTranDtlResult pRecord) {
            CreateFlowPopup(typeof(View.BPlayDtlView).Module.Name, typeof(View.BPlayDtlView).FullName, ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = pRecord.wRefNo, pCapitalType = pRecord.wCapitalType, pCapLimit = pRecord.wCapLimit ?? 'N', pBPlayRollSource = pRecord.wRollSource, bActionType = ActionType.EDIT, pRateType = pRecord.wRateType }, new BPlayModel() { bRowID = pRecord.RowID, bRefNo = pRecord.wRefNo, pBPlayTranRID = pRecord.wBPlayTranRID }, ActionType.EDIT);
            //CreatePage(typeof(View.BPlayDtlView).Module.Name, typeof(View.BPlayDtlView).FullName, ViewModelCode.BPLAY_DTL, new Model.BPlayModel() { bRowID = pRecord.RowID, bRefNo = pRecord.wRefNo, pBPlayTranRID = pRecord.wBPlayTranRID }, ActionType.EDIT);
        }
        private void Continue_Data(GetBPlayTranDtlResult pRecord) {
            CreateFlowPopup(typeof(View.BPlayDtlView).Module.Name, typeof(View.BPlayDtlView).FullName, ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = pRecord.wRefNo, pCapitalType = pRecord.wCapitalType, pCapLimit = pRecord.wCapLimit ?? 'N', pBPlayRollSource = pRecord.wRollSource, bActionType = ActionType.EDIT, pRateType = pRecord.wRateType }, new BPlayModel() { bRowID = pRecord.RowID, bRefNo = pRecord.wRefNo, pBPlayTranRID = pRecord.wBPlayTranRID }, ActionType.CONTINUE);
            //CreatePage(typeof(View.BPlayDtlView).Module.Name, typeof(View.BPlayDtlView).FullName, ViewModelCode.BPLAY_DTL, new Model.BPlayModel() { bRowID = pRecord.RowID, bRefNo = pRecord.wRefNo, pBPlayTranRID = pRecord.wBPlayTranRID }, ActionType.CONTINUE);
        }

        private void View_RelatedOutstanding(GetBPlayTranDtlResult pRecord) {
            string _isSkip = "N";
            _isSkip = _baserepository.GetIsSkipAgentRelatedOutstandingAuthRight(LoginInfo.wUserRid ?? 0, this.FunctionCd);
            Set_FunctionEvent("SKIP_AUTH", _isSkip ?? "N", typeof(string));

            Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase() { bFunctionCd = ViewModelCode.AGENTRELATEDOUTSTANDING, bRefNo = pRecord.wRefNo, bEnquiryAgentCodeIn = pRecord.wAgentCodeIn }, ViewModelCode.AGENTRELATEDOUTSTANDING);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
            
            if (pFunctionCd == ViewModelCode.AGENTRELATEDOUTSTANDING) {
                CreatePopup(typeof(Base.View.Popup.PopupAgentRelatedOutstandingView), ViewModelCode.AGENTRELATEDOUTSTANDING, new ModelBase() { bRefNo = pParam.bRefNo }, true);
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        Load_Data();
                    }
                    break;
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            switch (pFunctionCd) {
                case ViewModelCode.BPLAY_DTL:
                    Run_Base_Command(CommandLst.SearchCommand);
                    break;
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        #endregion




    }

}