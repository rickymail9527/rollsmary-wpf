using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model.Messages;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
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

namespace RollsMary.Settlement.ViewModel {
    public class BFTranTransferLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BFTranTransferLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository __repository;
        #endregion

        #region Constructor
        public BFTranTransferLstViewModel(ISettlementRepository repository) {
            __repository = repository;

        }

        #endregion

        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => LoadEditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _LoadBFTranRtnCommand;
        public ICommand LoadBFTranRtnCommand {
            get {
                if (_LoadBFTranRtnCommand == null) {
                    _LoadBFTranRtnCommand = new RelayCommand<object>((param) => LoadRtnDtlData(param));
                }
                return _LoadBFTranRtnCommand;
            }
        }
        #endregion

        #region getters and setters
        private GetBFTranTransferLstRt _InquiryModel = new GetBFTranTransferLstRt();
        public GetBFTranTransferLstRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        private ObservableCollection<GetBFTranTransferLstResult> _DrinkBFTransferResult;
        public ObservableCollection<GetBFTranTransferLstResult> DrinkBFTransferResult { get { return _DrinkBFTransferResult; } set { Set(() => DrinkBFTransferResult, ref _DrinkBFTransferResult, value); } }

        private ObservableCollection<GetBFTran_ByGuidResult> _BFTranRtnDtlResult;
        public ObservableCollection<GetBFTran_ByGuidResult> BFTranRtnDtlResult { get { return _BFTranRtnDtlResult; } set { Set(() => BFTranRtnDtlResult, ref _BFTranRtnDtlResult, value); } }

        private GetBFTranTransfer_ByRowIDResult _BFTranDtlResult;
        public GetBFTranTransfer_ByRowIDResult BFTranDtlResult {
            get { return _BFTranDtlResult; }
            set {
                Set(() => BFTranDtlResult, ref _BFTranDtlResult, value);

                //if(BFTranDtlResult != null) {
                //    BFTranDtlResult.PropertyChanged -= BFTranDtlData_PropertyChanged;
                //    BFTranDtlResult.PropertyChanged += BFTranDtlData_PropertyChanged;
                //}
            }
        }

        private bool __IsRtnDtlBusy;
        public bool IsRtnDtlBusy { get { return __IsRtnDtlBusy; } set { Set(() => IsRtnDtlBusy, ref __IsRtnDtlBusy, value); } }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    List<Option> opLst = new List<Option>();
                    opLst.Add(new Option() { Key = "ALL", Title = Lang.txtAll });
                    opLst.Add(new Option() { Key = "MTHINT_POINT", Title = Lang.wMthInterest });
                    opLst.Add(new Option() { Key = "NORMAL", Title = Lang.global_txtNormal });

                    //（地区，货币），由戶口，至戶口，輸入期，是否共用，積分類
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.DrinkBFTransferShareOptLst.Options, pUcList_ItemListName = Lang.txtWhetherShareExpOnly });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = opLst, pUcList_ItemListName = Lang.txtPointType });

                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.txtAgentCodeFrom;
                    _spvm.UcAgentCodeVM2.wAgentCodeText = Lang.txtAgentCodeTo;

                    // 輸入期
                    _spvm.UcDateVM.wYearMthText = Lang.txtInputPeriod;
                    _spvm.UcDateVM.HasAllYearMthLst = true;

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _DrinkBFTransferUcPagerVM;
        public UcPagerViewModel DrinkBFTransferUcPagerVM {
            get {
                if (_DrinkBFTransferUcPagerVM == null) {
                    _DrinkBFTransferUcPagerVM = new UcPagerViewModel();
                    _DrinkBFTransferUcPagerVM.PropertyChanged += _DrinkBFTransferUcPagerVM_PropertyChanged;
                }
                return _DrinkBFTransferUcPagerVM;
            }
        }
        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BFTRANTRANSFERLST;
            TitleName = Lang.typeBFTRANTRANSFERLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        //Command Function
        public override void Run_AddCommand() {

            ModelBase _param = new EditDrinkBFTransferMessage() { RowId = -1, bActionType = ActionType.INSERT };
            CreatePage(typeof(BFTranTransferDtlView).Module.Name, typeof(BFTranTransferDtlView).FullName, "BFTRANTRANSFERDTL", _param, _param.bActionType);
            //AddNewBFDrinkData();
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
            //LoadData(); 
            SearchStr_Org = _spvm.GetSearchStr();
            DrinkBFTransferUcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        #endregion

        #region private function

        private async void LoadEditData(object pRecord) {
            GetBFTranTransfer_ByRowIDRp _u = await __repository.GetBFTranTransfer_ByRowID(((GetBFTranTransferLstResult)pRecord).RowID);
            BFTranDtlResult = _u.wResult;

            ModelBase _param = new EditDrinkBFTransferMessage() { RowId = -1, bActionType = ActionType.EDIT, pData = _u.wResult };
            CreatePage(typeof(BFTranTransferDtlView).Module.Name, typeof(BFTranTransferDtlView).FullName, "BFTRANTRANSFERDTL", _param, _param.bActionType);
        }

        private async void LoadRtnDtlData(object pRecord) {
            if (pRecord != null) {
                IsRtnDtlBusy = true;
                GetBFTran_ByGuidRp _u = await __repository.GetBFTran_ByGuid(((GetBFTranTransferLstResult)pRecord).wGuid);
                BFTranRtnDtlResult = new ObservableCollection<GetBFTran_ByGuidResult>(_u.wLst);
                IsRtnDtlBusy = false;
            }
        }

        private void SetInitSearchPanel() {
            // 地區, 貨幣
            _spvm.UcCompanyVM.VisCurrCode = Visibility.Visible;
            _spvm.UcCompanyVM.IsShowAllCompany = false;
            _spvm.UcCompanyVM.IsShowDropDownComp = false;
            _spvm.UcCompanyVM.IsShowCurrCode = true;
            _spvm.UcCompanyVM.IsShowAllCurrency = true;
            _spvm.UcCompanyVM.IsShowCage = false;
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                InquiryModel.pCompLocation = _spvm.UcCompanyVM.wLocation != null ? _spvm.UcCompanyVM.wLocation : LoginInfo.wLocation;
                InquiryModel.pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp;
                InquiryModel.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                //InquiryModel.pCompNo = _spvm.UcCompanyVM.wCompNo;
                InquiryModel.pFrAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
                InquiryModel.pToAgentCodeIn = _spvm.UcAgentCodeVM2.wAgentCodeIn ?? "";

                //A,S,N(全部，共用，不共用)
                if (SearchPanelVM.UcList1VM.SelectedItem.Key == "A") {
                    InquiryModel.pIsShare = null;
                } else {
                    InquiryModel.pIsShare = SearchPanelVM.UcList1VM.SelectedItem.Key == "True" ? true : false;
                }
                InquiryModel.pPointType = SearchPanelVM.UcList2VM.SelectedItem.Key == "ALL" ? "" : SearchPanelVM.UcList2VM.SelectedItem.Key;
                InquiryModel.pYearMth = _spvm.UcDateVM.wYearMth;

                InquiryModel.bUsrId = LoginInfo.wUserId;
                InquiryModel.pLineGrp = LoginInfo.wLineGrp;//2017-05-16 R#30577 加上wLineGrp處理
                InquiryModel.bPageNum = _DrinkBFTransferUcPagerVM.PageNum;
                InquiryModel.bPageSize = _DrinkBFTransferUcPagerVM.PageSize;
                //InquiryModel
                GetBFTranTransferLstRp _u = await __repository.GetBFTranTransferLst(InquiryModel);

                if (_u.wRecordCount > 0) {
                    DrinkBFTransferResult = new ObservableCollection<GetBFTranTransferLstResult>(_u.wLst);
                    _DrinkBFTransferUcPagerVM.RecordCount = DrinkBFTransferResult.FirstOrDefault().wRecordCount ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _DrinkBFTransferUcPagerVM.RecordCount = 0;
                    if (DrinkBFTransferResult != null) {
                        DrinkBFTransferResult.Clear();
                    }

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception) {

                throw;
            } finally {
                if (BFTranRtnDtlResult != null) {
                    BFTranRtnDtlResult.Clear();
                }
                IsBusy = false;
            }


        }

        void _DrinkBFTransferUcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
