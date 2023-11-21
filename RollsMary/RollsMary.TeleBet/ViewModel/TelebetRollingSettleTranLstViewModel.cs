using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using RollsMary.TeleBet.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    /// <summary>
    /// 
    /// </summary>
    public class TelebetRollingSettleTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            if (_UcPagerVM != null) {
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelebetRollingSettleTranLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        #region Constructor
        public TelebetRollingSettleTranLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetTelebetRollingSettleTranResult> __TelebetRollingSettleTran;
        public ObservableCollection<GetTelebetRollingSettleTranResult> TelebetRollingSettleTran { get { return __TelebetRollingSettleTran; } set { Set(() => TelebetRollingSettleTran, ref __TelebetRollingSettleTran, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //上線， 中文姓名，登入戶口，狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TelbRollingSettleStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcDateTimePeriodVM.IsShowTime = false;
                    _spvm.UcDateTimePeriodVM.IsShowDateShift = false;
                    _spvm.UcDateTimePeriodVM.wFmDate = DateTime.Now.Date.AddDays(-1);
                    _spvm.UcDateTimePeriodVM.wToDate = DateTime.Now.Date;

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = false, pDateIsShowDate = true, pDate_DateText = Lang.wDate });
                    //_spvm.UcDateVM.wDate = System.DateTime.UtcNow.Date;

                    List<Option> _lstAll = new List<Option>();
                    _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                    foreach (var item in (Share.Global.OptionLst.CurrCodeLst.OptionsAllForMTB)) {
                        _lstAll.Add(item);
                    }

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = _lstAll,
                        pUcList_ItemListName = Lang.global_txtCurrCode
                    });

                    SetInitSearchPanel();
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

        private int _AgentCodeWidth;
        public int AgentCodeWidth {
            get { return _AgentCodeWidth; }
            set {
                Set(() => AgentCodeWidth, ref _AgentCodeWidth, value);
            }
        }

        #endregion

        #region ICommand
        private ICommand __SettleCommand;
        public ICommand SettleCommand {
            get {
                if (__SettleCommand == null) {
                    __SettleCommand = new RelayCommand(() => SettleHBetCommission());
                }
                return __SettleCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELEBETROLLINGSETTLETRANLST;
            ModuleTitle = Lang.typeTELEBETROLLINGSETTLETRANLST_Core;
            TitleName = Lang.typeTELEBETROLLINGSETTLETRANLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            Set_CommandEnable(CommandLst.AddCommand, false);


            try {

                GetTelebetCompanySiteListRp _u = _repository.GetTelebetCompanySiteList(new OnlyBaseRt() { });

                if (_u.wRecordCount > 0) {

                    if (_u.wLst.Where(a => a.wCompNo == LoginInfo.wCompNo).Any()) {


                        Set_CommandEnable(CommandLst.AddCommand, true);
                    } else {
                        Set_CommandEnable(CommandLst.AddCommand, false);
                    }
                    //     SearchPanelVM.UcList1VM.ItemList = _CompanyOptionLst;
                } else {

                    Set_CommandEnable(CommandLst.AddCommand, false);
                }
            } finally {
            }


            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        public override void Run_AddCommand() {
            CreateTelbAgentWalletPage(-1, string.Empty, ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            base.Run_ResetCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == ActionType.EDIT.ToString()) {
                CreateTelbAgentWalletPage(pParam.bRowID, pParam.bAgentCodeIn, ActionType.EDIT, pParam.bData is GetTelebetWalletTranListResult ? (pParam.bData as GetTelebetWalletTranListResult).TelebetTranDtlRID ?? 0 : 0);
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region private function
        private async void LoadData() {
            GetTelebetRollingSettleTranRt _rt = new GetTelebetRollingSettleTranRt() {
                pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                pCurrCode = _spvm.UcList2VM.SelectedItem.Key,
                pSysStatus = _spvm.UcList1VM.SelectedItem.Key,
                pBeginDt = _spvm.UcDateTimePeriodVM.wFmDateTime,
                pEndDt = _spvm.UcDateTimePeriodVM.wToDateTime,
                bPageNum = UcPagerVM.PageNum,
                bPageSize = UcPagerVM.PageSize
            };

            try {
                IsBusy = true;
                GetTelebetRollingSettleTranRp _rp = await _repository.GetTelebetRollingSettleTranAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetRollingSettleTran = new ObservableCollection<GetTelebetRollingSettleTranResult>(_rp.wLst);

                        UcPagerVM.RecordCount = _rp.wLst.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                    } else {
                        UcPagerVM.RecordCount = 0;
                        if (TelebetRollingSettleTran != null) {
                            TelebetRollingSettleTran.Clear();
                        }

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                }
            } finally {
                IsBusy = false;
            }

        }

        private void SetInitSearchPanel() {
            // _spvm.Cleanup();
        }

        private void CreateTelbAgentWalletPage(long rowID, string pAgentCodeIn, ActionType actionType, long pTelebetTranDtlRID = 0) {
            CreateFlowPopup(
              typeof(TelebetWalletTranDtlView).Module.Name,
              typeof(TelebetWalletTranDtlView).FullName,
              ViewModelCode.TELEBETWALLETTRANDTL,
              new FlowModel() {
                  //bFlowCd = "EasyBetWallet_V3", //2018-11-14 R#52752  SCM V3 
                  bFlowCd = "MTBWalletCashIn", // MTB Version
                  pTelebetWalletRowID = rowID,
                  pAgentCodeIn = pAgentCodeIn,
                  bCompNo = LoginInfo.wCompNo,
                  bCageCodeIn = LoginInfo.wCageCodeIn,
                  bActionType = actionType,
                  pTelebetTranDtlRowID = pTelebetTranDtlRID //用於判斷是否已經被聯盟E城出碼確認綁定了
              },
              new Model.EasyBetWalletModel() { wTelebetWalletRowID = rowID, bActionType = actionType, bRowID = rowID }, actionType
          );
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

        private void SettleHBetCommission() {
            CreatePopup(typeof(TelebetRollingSettleProcessView), "SettleTranAdminMode", null, true, ActionType.UPDATE);
        }

        #endregion
    }
}
