using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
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

    public class ChipTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChipTranLstViewModel>(TypeKey);
        }

        private StoreRepository _repository = new StoreRepository();
        private BottomSearchMessage _searchMessage;
        private bool _isSearch = false;

        public ChipTranLstViewModel(IStoreRepository pRepository) {
            //_repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "ALLPASS_INCODE"; //ViewModelCode.CHIPTRAN_I_LST;

            //TitleName = Lang.txtChipTranI;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                if (ParamIn is BottomSearchMessage) {
                    _searchMessage = ParamIn as BottomSearchMessage;
                    this.wType = 'I';
                    FunctionCd = ViewModelCode.CHIPTRAN_I_LST;
                    TitleName = Lang.txtChipTranI;
                    _isSearch = true;
                } else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CHIPTRAN_I_LST) {
                    this.wType = 'I';
                    FunctionCd = ViewModelCode.CHIPTRAN_I_LST;
                    TitleName = Lang.txtChipTranI;

                    TitleName = Lang.txtChipTranI;
                    _spvm.SearchPanelModel[4].pVisibility = true;
                    _spvm.RefreshLayout();
                } else {
                    FunctionCd = ViewModelCode.CHIPTRAN_B_LST;
                    TitleName = Lang.txtChipTranB;
                    this.wType = 'B';
                    TitleName = Lang.txtChipTranB;

                    if (_spvm != null) {
                        _spvm.SearchPanelModel.Add(new SearchPanelModel {
                            pSeq = 7,
                            pControl = SearchControl.CheckBox2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCheckBox_Text = Lang.txtShowInternal
                        });

                        _spvm.SearchPanelModel.Add(new SearchPanelModel {
                            pSeq = 8,
                            pControl = SearchControl.CheckBox3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCheckBox_Text = Lang.txtIsForeignGrp
                        });


                        _spvm.UcCompanyVM.IsShowHideCurrCode = true;
                        //
                        _spvm.UcCompanyVM.IsShowAllCurrency = true;
                    }
                }
            }

            foreach (CommandLst command in Enum.GetValues(typeof(CommandLst))) {
                Set_CommandEnable(command, true, false);
            }

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<GetChipTranResult> _ChipTranResult;
        public ObservableCollection<GetChipTranResult> ChipTranResult { get { return _ChipTranResult; } set { Set(() => ChipTranResult, ref _ChipTranResult, value); } }

        private char _wType;

        public char wType {
            get { return _wType; }
            set {
                Set(() => wType, ref _wType, value);
            }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 1,
                        pVisibility = true,
                        pControl = SearchControl.AgentCode,
                        pParentPanel = ParentPanel.NormalPanel,
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 2,
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Text = Lang.global_txtName
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllLocation = false
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 5,
                        pControl = SearchControl.CheckBox1,
                        pVisibility = false,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCheckBox_Text = Lang.txtShowStoreOutstanding
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 6,
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.global_txtDepositor
                    });

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pSeq = 9,
                    //    pControl = SearchControl.CheckBox4,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel,
                    //    pCheckBox_Text = Lang.global_txtIsSystemProcess
                    //});

                    _spvm.UcDateTimePeriodVM.IsShowSecond = true;
                }
                return _spvm;
            }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            _spvm.Reset();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _isSearch = false;
            UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel { pDisplayType = wType == 'B' ? FinancialDisplayType.CHIP_B : FinancialDisplayType.CHIP_I_DEPOSIT }, true, ActionType.INSERT, false);
            base.Run_AddCommand();
        }

        public override void Run_ExportCommand() {
            OnExcelReport();
            base.Run_ExportCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetChipTranResult>(pListView);
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }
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

        private ICommand __EditRollingCentreCommand;
        public ICommand EditRollingCentreCommand {
            get {
                if (__EditRollingCentreCommand == null) {
                    __EditRollingCentreCommand = new RelayCommand<object>((param) => OnEditRollingCentre(param));
                }
                return __EditRollingCentreCommand;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }


        #region Function

        private async void LoadData() {
            try {
                IsBusy = true;
                if (!_isSearch) {
                    GetChipTranRp _u = await _repository.GetChipTranAsync(new GetChipTranRt() {
                        pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                        pAgentCName = _spvm.wText1,
                        pLineGrp = LoginInfo.wLineGrp,
                        pLocation = _spvm.UcCompanyVM.wLocation,
                        pLocationGrp = "",
                        pCompNo = _spvm.UcCompanyVM.wCompNo,
                        bCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                        pCurrCode = _spvm.UcCompanyVM.wCurrCode,
                        pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime,
                        pToDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                        pType = wType,
                        pStatus = wType == 'B' ? 'O' : _spvm.wCheckBox1 == "Y" ? 'O' : ' ',
                        pTranType = (wType == 'I' && _spvm.wCheckBox1 == "Y") ? "CS" : "",
                        pDepositor = _spvm.wText2,
                        pIsInternal = _spvm.wCheckBox2,
                        pIsForeignGrp = _spvm.wCheckBox3,
                        pIsSysTran = "Y",
                        pIsShowBPlay_B = "A",
                        bPageNum = _UcPagerVM.PageNum,
                        bPageSize = _UcPagerVM.PageSize,
                        bSort = _UcPagerVM.SortParam
                    });
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            ChipTranResult = new ObservableCollection<GetChipTranResult>(_u.wLst);
                            _UcPagerVM.RecordCount = ChipTranResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                            if (_spvm != null) {
                                _spvm.ShowShortSearchPanel();
                            }
                        } else {
                            if (ChipTranResult != null)
                                ChipTranResult.Clear();

                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                } else {
                    GetChipTran_BySearchRt _rt = new GetChipTran_BySearchRt() {
                        pRefNo = _searchMessage.bRefNo,
                        pAgentCode = _searchMessage.pAgentCode,
                        pAgentCName = _searchMessage.pAgentCName,
                        pAgentEName = _searchMessage.pAgentEName,
                        pLineGrp = LoginInfo.wLineGrp,
                        bPageNum = _UcPagerVM.PageNum,
                        bPageSize = _UcPagerVM.PageSize
                    };
                    GetChipTran_BySearchRp _u = await _repository.GetChipTran_BySearch(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            List<GetChipTran_BySearchResult> _temp = _u.wLst.ToList();
                            ChipTranResult = new ObservableCollection<GetChipTranResult>();
                            _temp.ForEach(e => ChipTranResult.Add(e.CastWithPropertyNames<GetChipTranResult>()));
                            _UcPagerVM.RecordCount = ChipTranResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        } else {
                            if (ChipTranResult != null)
                                ChipTranResult.Clear();

                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            CreatePopup(typeof(ChipTranDtlView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                pDisplayType = wType == 'B' ? FinancialDisplayType.CHIP_B : FinancialDisplayType.CHIP_I_DEPOSIT,
                bRowID = ((GetChipTranResult)pRecord).RowID,
                bAgentCodeIn = ((GetChipTranResult)pRecord).wAgentCodeIn
            }, true, ActionType.EDIT, false);
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.CHIPTRAN_B_LST) {
                if (pParam.bType == "ShowNameColumn") { VisNameColumn = true; return; }
            }
        }

        

        private void OnPopDetail(object pRecord) {
            CreatePopup_TransferAllTran(((GetChipTranResult)pRecord).wGuid);
        }

        private void WithdrawData(object pRecord) {
            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                pDisplayType = wType == 'B' ? FinancialDisplayType.CHIP_B : FinancialDisplayType.CHIP_I_WITHDRAWAL,
                bRowID = ((GetChipTranResult)pRecord).RowID,
                bAgentCodeIn = ((GetChipTranResult)pRecord).wAgentCodeIn,
                wCurrCode = ((GetChipTranResult)pRecord).wCurrCode
            }, true, ActionType.UPDATE, false);
        }

        private void OnEditRollingCentre(Object pRecord) {
            //Call Edit Rolling Centre Model 
            if (pRecord == null || !(pRecord is GetChipTranResult)) {
                return;
            }

            if (String.IsNullOrEmpty((pRecord as GetChipTranResult).wRelatedRefNo)) {
                return;
            } else if ((pRecord as GetChipTranResult).wPlayType.ToUpper() == "A") {

                if (string.IsNullOrEmpty(pRecord.GetType().GetProperty("wBatchGuid").GetValue(pRecord, null).ToString())) {
                    return;
                }

                //-------------For edit unit "A' Record---
                CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView", ViewModelCode.ROLLCENTERDTL, new ModelBase() {
                    bActionType = ActionType.EDIT
                                        , bAgentCodeIn = (pRecord as GetChipTranResult).wAgentCodeIn
                                        , bGuid = (pRecord as GetChipTranResult).wBatchGuid
                                        , bRefNo = (pRecord as GetChipTranResult).wRelatedRefNo
                }, ActionType.EDIT);
            } else if ((pRecord as GetChipTranResult).wPlayType.ToUpper() == "B") {
                //---------------For edit unit "B" Record---
                CallBPlayPopup(pRecord);
            }
        }

        private async void CallBPlayPopup(Object pRecord) {
            try {
                IsBusy = true;
                GetChipTranResult objResult = (GetChipTranResult)pRecord;

                if (!string.IsNullOrEmpty(objResult.wRelatedRefNo)) {
                    GetBPlayTranDtl_StoreRp _u = await _repository.GetBPlayTranDtl_StoreAsync(new GetBPlayTranDtl_StoreRt() {
                        pAgentCodeIn = objResult.wAgentCodeIn, //"1000049270"
                        pStartDate = null,
                        pEndDate = null,
                        pGameSite = 0,
                        pBPlayTranRefNo = objResult.wRelatedRefNo, //"BTA00885"
                        pSettleDate = null,
                        pStatusBPlay = null,
                        pRollTranYearMth = null,
                        pLineGrp = LoginInfo.wLineGrp,
                        pCageCodeIn = "",
                        bPageNum = 1,
                        bPageSize = 20
                    });

                    if (_u.wRecordCount > 0) {
                        GetBPlayTranDtl_StoreResult _bRst = new GetBPlayTranDtl_StoreResult();
                        _bRst = _u.wLst.FirstOrDefault();
                        CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL,
                            new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = _bRst.wRefNo, pCapitalType = _bRst.wCapitalType, pCapLimit = _bRst.wCapLimit ?? 'N', pBPlayRollSource = _bRst.wRollSource, bActionType = ActionType.EDIT, pRateType = _bRst.wRateType },
                            new BPlayModel() { bRowID = _bRst.RowID, bRefNo = _bRst.wRefNo, pBPlayTranRID = _bRst.wBPlayTranRID }, ActionType.EDIT);
                    }
                }
            } catch (Exception) {
            } finally {
                IsBusy = false;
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

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "PageNum"
                || e.PropertyName == "PageSize"
                || e.PropertyName == "SortParam") {

                if (SearchStr_Org != _spvm.GetSearchStr()) {
                    Run_Base_Command(CommandLst.SearchCommand);
                } else {
                    LoadData();
                }

            }
        }

        private void OnExcelReport() {
            string strExtend = string.Empty;
            if (FunctionCd == ViewModelCode.CHIPTRAN_B_LST) {
                strExtend = string.Format("pReport={0}&pAgentCName={1}&pCompNo={2}&pAgentCodeIn={3}"
                                                    + "&pFDate={4}&pTDate={5}"
                                                    + "&pType={6}&pTranType={7}&pLineGrp={8}&pCustCName={9}&pCurrCode={10}&pLocationGrp={11}&pDepositor={12}&pIsSysTran={13}"
                                                    , "rChipTranBReport", (SearchPanelVM.wText1 != "") ? SearchPanelVM.wText1 : ((SearchPanelVM.UcAgentCodeVM != null) ? SearchPanelVM.UcAgentCodeVM.wAgentCName : ""), SearchPanelVM.UcCompanyVM.wCompNo, SearchPanelVM.UcAgentCodeVM.wAgentCodeIn
                                                    , (SearchPanelVM.UcDateTimePeriodVM.wFmTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wFmTime).ToString(ConstantString.STR_DATETIME), (SearchPanelVM.UcDateTimePeriodVM.wToTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wToTime).ToString(ConstantString.STR_DATETIME)
                                                    , "B", "", LoginInfo.wLineGrp, "", (SearchPanelVM.UcCompanyVM.wCurrCode == null) ? "HKD" : SearchPanelVM.UcCompanyVM.wCurrCode, "", SearchPanelVM.wText2, "Y");
            } else if (FunctionCd == ViewModelCode.CHIPTRAN_I_LST) {
                strExtend = string.Format("pReport={0}&pAgentCName={1}&pCompNo={2}&pAgentCodeIn={3}"
                                            + "&pFDate={4}&pTDate={5}"
                                            + "&pType={6}&pTranType={7}&pLineGrp={8}&pStatus={9}&pDepositor={10}&pIsSysTran={11}"
                                            , "rChipTranReport", _spvm.wText1, _spvm.UcCompanyVM.wCompNo, _spvm.UcAgentCodeVM.wAgentCodeIn
                                            , (SearchPanelVM.UcDateTimePeriodVM.wFmTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wFmTime).ToString(ConstantString.STR_DATETIME), (SearchPanelVM.UcDateTimePeriodVM.wToTime == null) ? "" : ((DateTime)SearchPanelVM.UcDateTimePeriodVM.wToTime).ToString(ConstantString.STR_DATETIME)
                                            , "I", _spvm.wCheckBox1 == "Y" ? "CS" : "", LoginInfo.wLineGrp,
                                             _spvm.wCheckBox1 == "Y" ? "O" : "", SearchPanelVM.wText2, "Y");
            }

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

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {
                //AuthorizedModel _Authorized = __Authorized;
                //__Authorized = null;

                SearchStr = "存卡管理 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.CHIPTRAN_B_LST, bType = "ShowNameColumn" }, ViewModelCode.CHIPTRAN_B_LST);

                SearchStr = "";

            }
        }

        #endregion Function

    }
}
