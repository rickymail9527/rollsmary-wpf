

using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Rolling.ViewModel {
    public class RollingCenterListViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingCenterListViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private Base.Service.IBaseRepository _baserepository = new Base.Service.BaseRepository();


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLCENTERLST;

            this.TitleName = Lang.typeROLLCENTERLST_Core;
            base.Set_ViewModel();

            //Messenger.Default.Register<PopupReturnMessage>(this, (msg) => {
            //    if (msg.pResultModel != null && msg.pResultModel.bData != null && RollTranDtl != null) {
            //        RollTranDtl.wRefNoForeign = msg.pResultModel.bData as string;
            //    }
            //});
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel()
                    {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel()
                    {
                        pControl = SearchControl.DateTimePeriod,
                        pDatePeriod_txtDatePeriod = Lang.wDateTime,
                        pVisibility = true,
                        pSeq = 2,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel
                    {
                        pControl = SearchControl.Company,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllLocation = false,
                    });

                    //編號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pText_Text = Lang.txtNumber, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });


                    //相關編號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pText_Text = Lang.txtRefTranNo, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //出碼人
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcCustomer, pText_Text = Lang.txtRollBy, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl., pText_Text = Lang.txtRollBy, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });


                    //狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel()
                    {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 7,
                        pUcList_ItemList = Share.Global.OptionLst.RollStatusOptLst.Options_Roll_ATA_Hdr_All,
                        pUcList_ItemListName = Lang.wStatus,
                        pUcList_ShowType = UcListShowType.ListBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.UcCompanyVM.IsShowAllCurrency = true;
                    _spvm.UcCompanyVM.wCurrCode = "";
                }
                if (_spvm != null) {

                    _spvm.UcList1VM.SelectedValue = "";

                }
                return _spvm;
            }

        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private List<GetRollingCenterLstResult> _GetRollingCenterLstRst;

        public List<GetRollingCenterLstResult> GetRollingCenterLstRst {
            get {
                if (_GetRollingCenterLstRst == null) {
                    _GetRollingCenterLstRst = new List<GetRollingCenterLstResult>();

                }
                return _GetRollingCenterLstRst;
            }

            set { Set(() => GetRollingCenterLstRst, ref _GetRollingCenterLstRst, value); }
        }

        private GetRollingCenterDetailsLstResult _GetRollingCenterDetailsRst;


        private Visibility __VisNameColumn = Visibility.Collapsed;

        public Visibility VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        #region ICommand
        //private ICommand __ChangeSetTypeCommand;
        //public ICommand ChangeSetTypeCommand {
        //    get {
        //        if (__ChangeSetTypeCommand == null) {
        //            //   __ChangeSetTypeCommand = new RelayCommand<string>((param) => ChangeSetType(param));
        //        }
        //        return __ChangeSetTypeCommand;
        //    }
        //}

        private ICommand _EditCommand;
        public ICommand EditCommand {
            get {
                if (_EditCommand == null) {
                    _EditCommand = new RelayCommand<object>((param) => EditData(param));
                }
                return _EditCommand;
            }
        }

        private RelayCommand<object> __ShowSubCardCommand;
        public RelayCommand<object> ShowSubCardCommand {
            get {
                if (__ShowSubCardCommand == null) {
                    __ShowSubCardCommand = new RelayCommand<object>((param) => OnShowSubCard(param));
                }
                return __ShowSubCardCommand;
            }
        }
        private RelayCommand<object> __ShowPitCommand;
        public RelayCommand<object> ShowPitCommand {
            get {
                if (__ShowPitCommand == null) {
                    __ShowPitCommand = new RelayCommand<object>((param) => OnShowPit(param));
                }
                return __ShowPitCommand;
            }
        }

        private LastDataGridSortingModel __lastSorting = new LastDataGridSortingModel();
        private ICommand _DataGridSortingCommand;
        public ICommand DataGridSortingCommand {
            get {
                if (_DataGridSortingCommand == null) {
                    _DataGridSortingCommand = new RelayCommand<DataGridSortingEventArgs>((param) => OnDataGridSortingCommand(param));
                }
                return _DataGridSortingCommand;
            }
        }

        private ICommand __ViewRelatedOutstandingCommand;
        public ICommand ViewRelatedOutstandingCommand {
            get {
                if (__ViewRelatedOutstandingCommand == null) {
                    __ViewRelatedOutstandingCommand = new RelayCommand<object>((param) => View_RelatedOutstanding((GetRollingCenterLstResult)param));
                }
                return __ViewRelatedOutstandingCommand;
            }
        }


        private void OnDataGridSortingCommand(DataGridSortingEventArgs e) {
            e.Handled = true;
            List<string> _checkColumn = new List<string> { "OnShowName" };

            if (e != null) {
                if (_checkColumn.Contains(e.Column.SortMemberPath)) {
                    if (VisNameColumn == Visibility.Collapsed) {

                        Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.ROLLCENTERLST, bType = "VisNameColumn" }, ViewModelCode.ROLLCENTERLST);
                    }
                    //VisNameColumn = Visibility.Visible;
                } else if (Func.OnDataGridSorting(e, __lastSorting, FunctionCd, "GetRollingCenterLst")) {
                    LoadData();
                }
            }
        }


        #endregion


        #region Public Function

        public override void Preload() {


            base.Preload();

        }

        public override void Run_AddCommand() {
            CreatePage(typeof(RollingCenterDtlView).Module.Name, typeof(RollingCenterDtlView).FullName, ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0, bFunctionCd = FunctionCd }, ActionType.INSERT);
            base.Run_AddCommand();
        }

        private void EditData(object pObject) {

            GetRollingCenterLstResult rst = (GetRollingCenterLstResult)pObject;

            CreatePage(typeof(RollingCenterDtlView).Module.Name, typeof(RollingCenterDtlView).FullName, ViewModelCode.ROLLCENTERDTL,
            new ModelBase()
            {
                bActionType = ActionType.EDIT,
                bAgentCodeIn = rst.wAgentCodeIn,
                bGuid = rst.wBatchGuid,
                bRefNo = rst.wRefNo
            }, ActionType.EDIT);

        }

        public override void Run_ExportCommand() {
            OnExcelReport();
            base.Run_ExportCommand();
        }

        public override void Run_SearchCommand() {

            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "ROLLCENTERDTL" && pRtnType == PopupResultType.Success) {
                GetRollingCenterLstRst = null;
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            _UcPagerVM.PageNum = 1;
            base.Run_ResetCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.ROLLCENTERLST) {
                if (pParam.bType == "VisNameColumn") {
                    VisNameColumn = Visibility.Visible;
                    return;
                }
            } else {
                base.px_ProcessAction(pFunctionCd, pActionType, pParam);

                if (pFunctionCd == ViewModelCode.AGENTRELATEDOUTSTANDING) {
                    CreatePopup(typeof(Base.View.Popup.PopupAgentRelatedOutstandingView), ViewModelCode.AGENTRELATEDOUTSTANDING, new ModelBase() { bRefNo = pParam.bRefNo }, true);
                }
            }
        }
        #endregion


        #region Private function

        private void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    _spvm.UcCustomerVM.wAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                    break;
                default:
                    break;
            }

        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }

        private async void LoadData() {
            IsBusy = true;
            try {

                GetRollingCenterLstRt _rt = new GetRollingCenterLstRt()
                {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                    pLocation = _spvm.UcCompanyVM.wLocation,
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pRefNo = _spvm.wText1,
                    pRefTranNo = _spvm.wText2,
                    pStartDate = _spvm.UcDateTimePeriodVM.wFmDate,
                    pEndDate = _spvm.UcDateTimePeriodVM.wToDate,
                    pStatus = _spvm.UcList1VM.SelectedValue == "" ? ' ' : Convert.ToChar(_spvm.UcList1VM.SelectedValue),
                    pShowOutStanding = 'N',
                    pCurrCode = _spvm.UcCompanyVM.wCurrCode,
                    pPageNum = UcPagerVM.PageNum,
                    pPageSize = UcPagerVM.PageSize,
                    bSort = __lastSorting.SortingParam,
                    pCustomerRID = _spvm.UcCustomerVM.wCustomerRID ?? 0,
                    pDepositor = _spvm.UcCustomerVM.wCustCName
                };



                GetRollingCenterLstRp _a = await _repository.GetRollingCenterLstAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    this.GetRollingCenterLstRst = _a.wLst.ToList();
                    //LoadDetailsData(this.GetRollingCenterLstRst.Select(x => x.wBatchGuid).ToList());
                    UcPagerVM.RecordCount = GetRollingCenterLstRst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    GetRollingCenterLstRst = null;
                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadPitData(string jsonString) {
            try {
                IsBusy2 = true;
                List<GetRollingCenterPitLstRp> pitList = new List<GetRollingCenterPitLstRp>();
                List<GetRollingCenterPitLstResult> pitListRst = new List<GetRollingCenterPitLstResult>();
                GetRollingCenterPitLstRt _rt = new GetRollingCenterPitLstRt()
                {
                    pJson = jsonString,

                };
                GetRollingCenterPitLstRp _tmp = await _repository.GetRollingCenterPitLstAsync(_rt);
                pitListRst = _tmp.wLst.ToList();
                _GetRollingCenterDetailsRst.wPitTranSubList = pitListRst;
            } finally {
                IsBusy2 = false;
            }
        }

        private void OnShowPit(object pData) {
            _GetRollingCenterDetailsRst = ((GetRollingCenterDetailsLstResult)pData);
            _GetRollingCenterDetailsRst.wIsSelected = !((GetRollingCenterDetailsLstResult)pData).wIsSelected;

            if (_GetRollingCenterDetailsRst.wIsSelected && _GetRollingCenterDetailsRst.wPitTranSubList == null) {
                string pJson = "{\"sRollTranNo\":\"" + ((GetRollingCenterDetailsLstResult)pData).wTranNo + "\"}";
                LoadPitData(pJson);
            }
        }
        private async void LoadDetailsData(List<String> pGuidBatchString) {
            try {
                IsBusy2 = true;
                List<RollingCentreGuidModel> _pGuidBatch = new List<RollingCentreGuidModel>();
                foreach (var guidBatch in pGuidBatchString) {
                    _pGuidBatch.Add(new RollingCentreGuidModel()
                    {
                        wGuid = guidBatch
                    });
                }

                GetRollingCenterDetailsLstRt _rt = new GetRollingCenterDetailsLstRt()
                {
                    pGuidBatch = _pGuidBatch.ToArray()
                };


                List<GetRollingCenterDetailsLstResult> _getRollingCenterDetailsLstRst = new List<GetRollingCenterDetailsLstResult>();
                GetRollingCenterDetailsLstRp _a = await _repository.GetRollingCenterDetailsLstAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    _getRollingCenterDetailsLstRst = _a.wLst.ToList();
                    if (pGuidBatchString.Count > 1) {
                        foreach (var item in this.GetRollingCenterLstRst) {
                            List<GetRollingCenterDetailsLstResult> correspondRollingCardList = _getRollingCenterDetailsLstRst.Where(x => x.wBatchGuid == item.wBatchGuid).ToList();
                            if (item.wRollingCardSubList == null) {
                                item.wRollingCardSubList = correspondRollingCardList;
                            }
                        }
                    } else {
                        foreach (var item in this.GetRollingCenterLstRst) {
                            if (item.wBatchGuid == _getRollingCenterDetailsLstRst.FirstOrDefault().wBatchGuid) {
                                item.wRollingCardSubList = _getRollingCenterDetailsLstRst;
                                break;
                            }
                        }
                    }
                }
            } finally {
                IsBusy2 = false;
            }
        }
        private void OnShowSubCard(object pData) {
            var selectedItem = ((GetRollingCenterLstResult)pData);
            selectedItem.wIsSelected = !((GetRollingCenterLstResult)pData).wIsSelected;

            if (selectedItem.wIsSelected && selectedItem.wRollingCardSubList == null) {
                List<String> pGuidBatchString = new List<String>();
                pGuidBatchString.Add(selectedItem.wBatchGuid);
                LoadDetailsData(pGuidBatchString);
            }
        }

        private void OnExcelReport() {
            string strExtend = string.Empty;
            strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pLocation={2}&pCompNo={3}&pRefNo={4}"
                                    + "&pRefTranNo={5}&pStartDate={6}&pEndDate={7}"
                                    + "&pStatus={8}&pShowOutStanding={9}&pCurrCode={10}&pSort={11}"
                                    , "rRollingCenterListReport",
                                    _spvm.UcAgentCodeVM.wAgentCodeIn,
                                    _spvm.UcCompanyVM.wLocation,
                                    _spvm.UcCompanyVM.wCompNo,
                                    _spvm.wText1,
                                    _spvm.wText2,
                                    _spvm.UcDateTimePeriodVM.wFmDate?.ToString(ConstantString.STR_DATETIME_LONG),
                                    _spvm.UcDateTimePeriodVM.wToDate?.ToString(ConstantString.STR_DATETIME_LONG),
                                    _spvm.UcList1VM.SelectedValue == "" ? ' ' : Convert.ToChar(_spvm.UcList1VM.SelectedValue),
                                    'N',
                                    _spvm.UcCompanyVM.wCurrCode,
                                    __lastSorting.SortingParam);

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private void View_RelatedOutstanding(GetRollingCenterLstResult pRecord) {
            string _isSkip = "N";
            _isSkip = _baserepository.GetIsSkipAgentRelatedOutstandingAuthRight(LoginInfo.wUserRid ?? 0, this.FunctionCd);
            Set_FunctionEvent("SKIP_AUTH", _isSkip ?? "N", typeof(string));

            Check_ActionCodeProcess(ActionType.SEARCH.ToString(),
                new ModelBase() { bFunctionCd = ViewModelCode.AGENTRELATEDOUTSTANDING, bRefNo = pRecord.wRefNo, bEnquiryAgentCodeIn = pRecord.wAgentCodeIn },
                ViewModelCode.AGENTRELATEDOUTSTANDING);
        } 

        #endregion


    }
}
