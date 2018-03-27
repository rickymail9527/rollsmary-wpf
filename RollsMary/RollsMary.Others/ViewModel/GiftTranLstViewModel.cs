using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Others.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    /// <summary>
    /// 卡消費管理
    /// </summary>
    public class GiftTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {


        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GiftTranLstViewModel>(TypeKey);
        }

        private OthersRepository _repository = new OthersRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.GIFTTRANLST;
            ModuleTitle = Lang.typeGIFTTRANLST_Core;

            TitleName = Lang.typeGIFTTRANLST_Core;

            base.Set_ViewModel();
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtEventName });
                    var _statusList = new List<Option>();
                    _statusList.Add(new Option() { Title = Lang.global_txtAll, Key = "" });
                    _statusList.Add(new Option() { Title = Lang.typeStatus_T, Key = "T" });
                    _statusList.Add(new Option() { Title = Lang.typeStatus_A, Key = "A" });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = _statusList });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    var _giftType = new List<Option>();
                    _giftType.Add(new Option() { Title = Lang.global_txtAll, Key = "" });
                    _giftType.Add(new Option() { Title = Lang.txtGift, Key = "GIFT" });
                    _giftType.Add(new Option() { Title = Lang.txtPoint, Key = "POINTS" });

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = _giftType });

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

        private ObservableCollection<GetGiftTranRedemptionLstResult> __GiftTranRedemptionLstResult;
        public ObservableCollection<GetGiftTranRedemptionLstResult> GiftTranRedemptionLstResult { get { return __GiftTranRedemptionLstResult; } set { Set(() => GiftTranRedemptionLstResult, ref __GiftTranRedemptionLstResult, value); } }

        //Command Function
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
        }


        //public override void Run_AddCommand() {
        //    ModelBase _param = new EditAgentCardMessage() { RowIdqaz = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
        //    base.Run_AddCommand();
        //}

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            CreatePage(typeof(GiftTranRedemView).Module.Name, typeof(GiftTranRedemView).FullName, ViewModelCode.GIFTTRANREDEM, null, ActionType.INSERT);
            //CreateBTMVisaCardDtl(_param);
            base.Run_AddCommand();
        }

        //public override void Run_ExportCommand() {
        //    OnExcelReport();
        //    base.Run_ExportCommand();
        //}


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentCardResult>(pListView);
        //}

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

        #region Function
        private async void LoadData() {

            try {
                IsBusy = true;
                string _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? string.Empty : _spvm.UcAgentCodeVM.wAgentCodeIn;
                GetGiftTranRedemptionLstRt _rt = new GetGiftTranRedemptionLstRt() {
                    pAgentCodeIn = _agentCodeIn,
                    pEventStatus = _spvm.UcList1VM.SelectedItem.Key,
                    pEventName = _spvm.wText1,
                    pFormDate = _spvm.UcDateTimePeriodVM.wFmDateTime,
                    pToDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pLineGrp = LoginInfo.wLineGrp,//2017-05-17 R#30577 加上wLineGrp處理
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetGiftTranRedemptionLstRp _u = await _repository.GetGiftTranRedemptionLstAsync(_rt);

                if (_u.wLst.Count() > 0) {
                    GiftTranRedemptionLstResult = new ObservableCollection<GetGiftTranRedemptionLstResult>(_u.wLst);
                    _UcPagerVM.RecordCount = GiftTranRedemptionLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (GiftTranRedemptionLstResult != null)
                        GiftTranRedemptionLstResult.Clear();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            //Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT, bRowID = ((GetGiftTranResult)pRecord).RowID, bFunctionCd = ViewModelCode.GIFTTRANREDEM });

            GetGiftTranRedemptionLstResult _RedemResult = (GetGiftTranRedemptionLstResult)pRecord;
            CreatePage(typeof(GiftTranRedemView).Module.Name, typeof(GiftTranRedemView).FullName, ViewModelCode.GIFTTRANREDEM,
                new GiftTranRedemModel {
                    wAgentCodeIn = _RedemResult.wAgentCodeIn,
                    wEventDtlRid = _RedemResult.wEventDtlRid,
                    wEventRid = _RedemResult.wEventRid
                }, ActionType.EDIT);
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            switch (pParam.bFunctionCd) {
                //case ViewModelCode.AGENTCARDDTL:
                //    CreatePageAgentCardDtl(pParam);
                //    break;

                case ViewModelCode.GIFTTRANREDEM:
                    CreatePageGiftTranRedem(pParam);
                    break;

                    //case ViewModelCode.AGENTCARDCREDITTRAN:
                    //    CreatePopupAgentCardCreditTran(pParam);
                    //    break;

                    //case ViewModelCode.AGENTCARDCASHTRAN:
                    //    CreatePopupAgentCardCashTran(pParam);
                    //    break;
            }

        }

        private void CreatePageGiftTranRedem(ModelBase pParam) {

            CreatePage(typeof(GiftTranRedemView).Module.Name, typeof(GiftTranRedemView).FullName, ViewModelCode.GIFTTRANREDEM, pParam, pParam.bActionType);

        }


        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
        }
    }
}
