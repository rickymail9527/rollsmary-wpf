using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share;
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
    public class GroupMarkerSettleLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GroupMarkerSettleLstViewModel>(TypeKey);
        }

        private ISettlementRepository __repository;
        public GroupMarkerSettleLstViewModel(ISettlementRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.CAPITALTRANG_SETTLE;
            ModuleTitle = Lang.typeCAPITALTRANG_SETTLE_Core;
            TitleName = Lang.typeCAPITALTRANG_SETTLE_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, false);

            //Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 2,
                        pVisibility = true,
                        pDateIsShowDate = false,
                        pDateIsShowYear = false,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wYearMth

                    });
                    //貨幣
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 3,
                        pUcList_ItemListName = Lang.wCurrCode,
                        pUcList_ItemList = Share.Global.OptionLst.CurrCodeLst.OptionsAll,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel,


                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.GroupMarkerStatusList.OptionsAll, pUcList_ItemListName = Lang.wStatus
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3, pSeq = 5, pText_Text = Lang.wLocationGrp, pVisibility = true, pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.LocationGrpLst.OptionsAll, pUcList_ItemListName = Lang.wLocationGrp
                    });

                    _spvm.UcDateVM.HasAllYearMthLst = true;
                }

                return _spvm;
            }
        }

        private UcPagerViewModel __ucPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        #region Command


        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            __ucPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();

        }

        public override bool Before_SaveCommand() {

            if (GetGroupMarkerSettleData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {

            Save_Data();

            base.Run_SaveCommand();
        }

        private ICommand _TradeCommand;
        public ICommand TradeCommand {
            get {
                if (_TradeCommand == null) {
                    _TradeCommand = new RelayCommand<GetGroupMarkerSettleResult>((param) => OnTradeCommand(param));
                }
                return _TradeCommand;
            }
        }

        private ICommand _ReGenerateCommand;
        public ICommand ReGenerateCommand {
            get {
                if (_ReGenerateCommand == null) {
                    _ReGenerateCommand = new RelayCommand(() => this.OnReGenerateCommand());
                }
                return _ReGenerateCommand;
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

        #endregion Command

        private DataList<GetGroupMarkerSettleResult> __GetGroupMarkerSettleData = null;
        public DataList<GetGroupMarkerSettleResult> GetGroupMarkerSettleData { get { return __GetGroupMarkerSettleData; } set { Set(() => GetGroupMarkerSettleData, ref __GetGroupMarkerSettleData, value); } }

        private GetGroupMarkerSettleResult __SelectedGroupMarkerSettleData;
        public GetGroupMarkerSettleResult SelectedGroupMarkerSettleData {
            get { return __SelectedGroupMarkerSettleData; }
            set {
                Set(() => SelectedGroupMarkerSettleData, ref __SelectedGroupMarkerSettleData, value);
                if (value != null) {
                    SelectedGroupMarkerSettleDtlData = new DataList<GetGroupMarkerSettleDtlResult>(GetGroupMarkerSettleDtlData.Where(x => x.wRefRID.Equals(value.RowID)));
                }
            }
        }

        private DataList<GetGroupMarkerSettleDtlResult> __GetGroupMarkerSettleDtlData = null;
        public DataList<GetGroupMarkerSettleDtlResult> GetGroupMarkerSettleDtlData { get { return __GetGroupMarkerSettleDtlData; } set { Set(() => GetGroupMarkerSettleDtlData, ref __GetGroupMarkerSettleDtlData, value); } }

        private DataList<GetGroupMarkerSettleDtlResult> __SelectedGroupMarkerSettleDtlData = null;
        public DataList<GetGroupMarkerSettleDtlResult> SelectedGroupMarkerSettleDtlData { get { return __SelectedGroupMarkerSettleDtlData; } set { Set(() => SelectedGroupMarkerSettleDtlData, ref __SelectedGroupMarkerSettleDtlData, value); } }

        #region Function
        private async void Load_Data() {
            try {
                IsBusy = true;

                GetGroupMarkerSettleRt _rt = new GetGroupMarkerSettleRt() {
                    pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                    pCurrCode = SearchPanelVM.UcList2VM.SelectedValue,
                    pYearMth = SearchPanelVM.UcDateVM.wYearMth,
                    pStatus = Convert.ToChar(SearchPanelVM.UcList1VM.SelectedValue),
                    pLocationGrp = SearchPanelVM.UcList3VM.SelectedValue,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };

                GetGroupMarkerSettleRp _u = await __repository.GetGroupMarkerSettle(_rt);

                if (_u.wLst.Length > 0) {
                    GetGroupMarkerSettleData = new DataList<GetGroupMarkerSettleResult>(_u.wLst
                        .OrderByDescending(o => o.wCurDateTime)
                        .ThenBy(o => o.wStatus)
                        .ThenBy(o => o.wAgentCode)
                        );

                    UcPagerVM.RecordCount = _u.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    //Get Detail
                    GetGroupMarkerSettleDtlRp _Dtlu = await __repository.GetGroupMarkerSettleDtl(_rt);

                    if (_u.wLst.Length > 0) {
                        GetGroupMarkerSettleDtlData = new DataList<GetGroupMarkerSettleDtlResult>(_Dtlu.wLst);
                        SelectedGroupMarkerSettleDtlData = new DataList<GetGroupMarkerSettleDtlResult>(_Dtlu.wLst.Where(x => x.wRefRID.Equals(GetGroupMarkerSettleData.FirstOrDefault().RowID)));
                    } else {
                        GetGroupMarkerSettleData = new DataList<GetGroupMarkerSettleResult>();
                    }


                    if (SearchPanelVM != null)
                        SearchPanelVM.ShowShortSearchPanel();
                } else {
                    GetGroupMarkerSettleData = new DataList<GetGroupMarkerSettleResult>();

                    UcPagerVM.RecordCount = 0;
                }







                //Set_CommandEnable(CommandLst.AddCommand, true, false);
                //Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } finally {
                IsBusy = false;
            }
        }



        private async void Save_Data() {// not us

            try {

                IsBusy = true;

                List<GetGroupMarkerSettleResult> UpdateList = new List<GetGroupMarkerSettleResult>();

                UpdateList.AddRange(GetGroupMarkerSettleData.GetChange().ToList());

                if (UpdateList.Count > 0) {
                    foreach (var item in UpdateList) {
                        //item.wSettleAmount = item.wRealWinLoss + item.wRealTips;
                        //item.wCompSettleAmt = (item.wRealWinLoss + item.wRealTips) * (100 - item.wExtGrpProfitRate) / 100;
                        //item.wGrpSettleAmt = (item.wRealWinLoss + item.wRealTips) * item.wExtGrpProfitRate / 100;
                        item.wUpdBy = base.UpdateUserRid ?? 0;
                    }

                    SetGroupMarkerSettleRt _rt = new SettlementService.SetGroupMarkerSettleRt() { pData = UpdateList.ToArray(), pRtnTable = "N" };

                    string _msg = await __repository.SetGroupMarkerSettle(_rt);

                    if (_msg == "OK") {
                        //Load_Data();
                        Run_SearchCommand();
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _msg);
                    }
                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            if (pFunctionCd == "TRANSFERALLTRAN" && pRtnType == PopupResultType.Success) {
                Run_SearchCommand();
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pFunctionCd == ViewModelCode.CAPITALTRANG_SETTLE) {
                switch (pActionType) {
                    case "GENERATE":
                        ReGenerate();
                        break;
                    case "TRADE":
                        Trade((GetGroupMarkerSettleResult)pParam.bData);
                        break;
                }
            }
        }


        public void OnTradeCommand(GetGroupMarkerSettleResult pData) {

            SelectedGroupMarkerSettleData = GetGroupMarkerSettleData.Where(x => x.RowID.Equals(pData.RowID)).FirstOrDefault();
            Check_ActionCodeProcess("TRADE", new ModelBase() { bFunctionCd = ViewModelCode.CAPITALTRANG_SETTLE, bData = pData });

        }

        private void OnPopDetail(object pRecord) {

            if (!string.IsNullOrEmpty(((GetGroupMarkerSettleResult)pRecord).wGuid))

                CreatePopup_TransferAllTran(((GetGroupMarkerSettleResult)pRecord).wGuid, "GMSETTLE");
        }

        public void OnReGenerateCommand() {

            if (SearchPanelVM.UcDateVM.wYearMth.Length != 6) { //yyyyMM
                ShowMessage(DialogType.Caution, Lang.statusPlsSelect + Lang.txtYearMth);
                return;
            }

            Check_ActionCodeProcess("GENERATE", new ModelBase() { bFunctionCd = ViewModelCode.CAPITALTRANG_SETTLE });
        }

        public async void ReGenerate() {

            try {

                IsBusy = true;

                if (MessageBox.Show(Lang.global_txtAskSetGenGroupMarkerSettle, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {


                    SetGenGroupMarkerSettleRt _rt = new SetGenGroupMarkerSettleRt() {
                        pYearMth = SearchPanelVM.UcDateVM.wYearMth,
                        pUpdBy = base.UpdateUserRid ?? 0,
                        bMainCompNo = LoginInfo.wCompNo,
                        pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                        pLocationGrp = SearchPanelVM.UcList3VM.SelectedValue
                    };

                    string _msg = await __repository.SetGenGroupMarkerSettle(_rt);

                    if (_msg == "OK") {
                        // Load_Data();
                        Run_SearchCommand();
                        ShowMessage(DialogType.Information, Lang.txtProcesSuccess);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _msg);
                    }
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void Trade(GetGroupMarkerSettleResult pData) {
            //IsBusy = true;

            try {
                TransferCentreModel pTCM = new TransferCentreModel();
                pTCM.pTM = new TransferModel();
                pTCM.pTM.wFuncCd = FunctionCd;

                pTCM.TransferCentreResult = new ObservableCollection<SetTransferCentreResult>();

                var _rt = new SetGroupMarkerTradeRt {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pCompNo = LoginInfo.wCompNo,
                    bCageCodeIn = LoginInfo.wCageCodeIn,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pRowID = pData.RowID,
                    pUpdBy = UpdateUserRid ?? 0,
                    pAuthBy = UpdateAuthRid ?? 0,
                    pTryRun = 'Y'
                };
                var _rp = await __repository.SetGroupMarkerTrade(_rt);

                if (_rp.msg == "OK") {
                    _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<SetTransferCentreResult>()));

                    bool rtn = CreatePopup(typeof(Base.View.Popup.PopupTransferCentreView), FunctionCd, pTCM);

                    if (rtn) {
                        IsBusy = true;

                        _rt.pTryRun = 'N';
                        var _rp_Confirm = await __repository.SetGroupMarkerTrade(_rt);
                        if (_rp_Confirm.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                        }
                        Run_SearchCommand();
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        Load_Data();
                    }
                    break;
            }
        }
        #endregion


    }
}
