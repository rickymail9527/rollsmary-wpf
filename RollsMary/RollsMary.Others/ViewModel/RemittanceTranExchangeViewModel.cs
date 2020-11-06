using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SUNERP_EX;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class RemittanceTranExchangeViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RemittanceTranExchangeViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository = new OthersRepository();
        private Base.Service.IBaseRepository _baserepository = new Base.Service.BaseRepository();
        #endregion private properties

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_REMITTANCE_EXCHANGE;
            ModuleTitle = Lang.typeREMITTANCETRANLST_Core;
            TitleName = Lang.typeREMITTANCETRANLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region getters and setters



        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口，日期，類型 

                    //_spvm.SearchPanelModel.Add(
                    //    new SearchPanelModel {
                    //        pControl = SearchControl.Company,
                    //        pSeq = 1,
                    //        pVisibility = true,
                    //        pParentPanel = ParentPanel.NormalPanel,
                    //        pCompIsShowCurrCode = false,
                    //        pCompIsShowLocation = false,
                    //        pCompIsShowAllCompany = true,
                    //        pCompIsShowBPlayCompany = false,
                    //        pCompIsShowComp = false
                    //    });


                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.Remittance.RecStatusOptLst.Options, pUcList_ItemListName = Lang.txtType
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.Remittance.RecStatusExchangeOptLst.Options.Where(q => q.Key != "R").ToList(), pUcList_ItemListName = Lang.wTradingStatus
                    });

                    _spvm.UcList1VM.SelectedValue = "0";
                    _spvm.UcList2VM.SelectedValue = "A";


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

        private ObservableCollection<GetRemittanceTranExchangeHeaderModel> _RemittanceTranExchangeListResult;
        public ObservableCollection<GetRemittanceTranExchangeHeaderModel> RemittanceTranExchangeListResult {
            get { return _RemittanceTranExchangeListResult; }
            set { Set(() => RemittanceTranExchangeListResult, ref _RemittanceTranExchangeListResult, value); }
        }

        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }


        #endregion

        #region command

        private RelayCommand<object> __ShowSubCommand;
        public RelayCommand<object> ShowSubCommand {
            get {
                if (__ShowSubCommand == null) {
                    __ShowSubCommand = new RelayCommand<object>((param) => OnShowSub(param));
                }
                return __ShowSubCommand;
            }
        }

        private RelayCommand<object> __ExchangeCommand;
        public RelayCommand<object> ExchangeCommand {
            get {
                if (__ExchangeCommand == null) {
                    __ExchangeCommand = new RelayCommand<object>((param) => OnExchange(param));
                }
                return __ExchangeCommand;
            }
        }

        private RelayCommand<object> __CancelCommand;
        public RelayCommand<object> CancelCommand {
            get {
                if (__CancelCommand == null) {
                    __CancelCommand = new RelayCommand<object>((param) => OnCancel(param));
                }
                return __CancelCommand;
            }
        }

        private RelayCommand<object> __ReserveCommand;
        public RelayCommand<object> ReserveCommand {
            get {
                if (__ReserveCommand == null) {
                    __ReserveCommand = new RelayCommand<object>((param) => OnReserve(param));
                }
                return __ReserveCommand;
            }
        }

        private RelayCommand<object> __RemarkCommand;
        public RelayCommand<object> RemarkCommand {
            get {
                if (__RemarkCommand == null) {
                    __RemarkCommand = new RelayCommand<object>((param) => PopUpAgentRemark(param));
                }
                return __RemarkCommand;
            }
        }

        private RelayCommand<object> _PopPageCommand;
        public RelayCommand<object> PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
                }
                return _PopPageCommand;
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

        #endregion

        #region function

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {

            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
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


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ((EditRemittanceTranMessage)pParam).pUpdBy = UpdateUserRid ?? 0;
            switch (pActionType) {
                case "UPDATE":
                    CreatePopup(typeof(View.Popup.RemittanceExchangeView), ViewModelCode.REMITTANCETRAN_EXCHANGE, pParam, false, pParam.bActionType, true, true);
                    break;
                case "RESERVE":
                    SetRemittanceExchangeRp _ur = _repository.SetRemittanceExchange(
                    new SetRemittanceExchangeRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pCompNo = LoginInfo.wCompNo,
                        bCageCodeIn = LoginInfo.wCageCodeIn,
                        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                        bMainCounter = LoginInfo.wCounterMain,
                        pData = ((GetRemittanceTranExchangeHeaderModel)((EditRemittanceTranMessage)pParam).bData).SubList.ToArray(),
                        pUpdBy = UpdateUserRid ?? 0,
                        pAuthBy = UpdateAuthRid ?? 0,
                        pTryRun = 'N',
                        pIsCancel = 'N',
                        pIsReserved = 'Y',
                    });

                    if (_ur.ErrCode == 0) {
                        LoadData();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _ur.msg);
                    }

                    break;
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            if (pFunctionCd != "Pop_Dialog_Message" && pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }



        private async void LoadData() {

            IsBusy = true;
            try {
                GetRemittanceTranExchangeRt _rt = new GetRemittanceTranExchangeRt() { };
                //_rt.pCageCodeIn = (FunctionCd == ViewModelCode.REMITTANCETRANLST ? _spvm.UcCompanyVM.wCageCodeIn : LoginInfo.wCageCodeIn);
                _rt.pCageCodeIn = LoginInfo.wCageCodeIn;
                _rt.pFmDT = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDateTime : null;
                _rt.pToDT = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDateTime : null;
                _rt.pRemittanceRecStatus = (_spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? int.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0;
                _rt.pRecStatus = (_spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.Key : "A";
                _rt.pageNum = _UcPagerVM.PageNum;
                _rt.pageSize = _UcPagerVM.PageSize;


                GetRemittanceTranExchangeRp _u = _repository.GetRemittanceTranExchange(_rt);

                RemittanceTranExchangeListResult = new ObservableCollection<GetRemittanceTranExchangeHeaderModel>() { };

                if (_u.msg == "OK" && _u.wLst.Count() > 0) {

                    List<GetRemittanceTranExchangeHeaderModel> result = _u.wLst.GroupBy(g => g.BatchUUID)
                        .Select(s => new GetRemittanceTranExchangeHeaderModel {
                            FmAgentCodeIn = s.First().FmAgentCodeIn,
                            AgentCodeIn = s.First().AgentCodeIn,
                            BatchUUID = s.First().BatchUUID,
                            IsPriority = s.Max(c => c.IsPriority),
                            RecStatus = s.First().RecStatus,
                            TranType = s.First().TranType,
                            UUID = s.First().UUID,
                            UpdBy = s.First().UpdBy,
                            AuthBy = s.First().AuthBy,
                            UpdByExchange = s.First().UpdByExchange ?? 0,
                            AuthByExchange = s.First().AuthByExchange ?? 0,

                            UpdByCName = s.First().UpdByCName,
                            AuthByCName = s.First().AuthByCName,
                            UpdByExchangeCName = s.First().UpdByExchangeCName,
                            AuthByExchangeCName = s.First().AuthByExchangeCName,
                            ReservedByCName = s.First().ReservedByCName,
                            UpdDtExchange = s.First().UpdDtExchange,
                            RecStatusExchange = s.First().RecStatusExchange,
                            CancelRemark = s.First().CancelRemark,
                            //Amt_CR = s.Where(c => c.TranType == "CR").Sum(c => c.RecStatus == 3 ? c.TransferredAmt : c.RefundedAmt),
                            //Amt_CS = s.Where(c => c.TranType == "CS").Sum(c => c.RecStatus == 3 ? c.TransferredAmt : c.RefundedAmt),
                        }).ToList();

                    foreach (var item in result) {
                        item.SubList = new List<GetRemittanceTranExchangeModel>(_u.wLst.Where(q => q.BatchUUID == item.BatchUUID));
                        RemittanceTranExchangeListResult.Add(item);
                    }

                    _UcPagerVM.RecordCount = _u.wLst.FirstOrDefault().RecordCount;

                } else if (_u.msg == "OK" && _u.wLst.Count() == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgErrRecordNotFound);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } finally {
                IsBusy = false;
            }

        }

        private void OnShowSub(object pData) {
            var selectedItem = ((GetRemittanceTranExchangeHeaderModel)pData);
            selectedItem.wIsSelected = !((GetRemittanceTranExchangeHeaderModel)pData).wIsSelected;
        }

        private void OnExchange(object pData) {
            var selectedItem = ((GetRemittanceTranExchangeHeaderModel)pData);
            if (selectedItem.CanExchange) {
                __PageAgentCodeIn = selectedItem.AgentCodeIn;
                selectedItem.SubList.ForEach(sub => sub.WithStore = selectedItem.WithStore ? 'Y' : 'N');

                Check_ActionCodeProcess("UPDATE", new EditRemittanceTranMessage() { bData = selectedItem, bActionType = ActionType.UPDATE });
            } else {
                ShowMessage(DialogType.Information, Lang.txtMsgGoToAgentSummaryMainViewFirst);
            }
        }
        private void OnCancel(object pData) {
            var selectedItem = ((GetRemittanceTranExchangeHeaderModel)pData);
            if (ShowDialogMessage(Lang.msgConfirmCancel, DialogType.WarningConfirm)) {
                selectedItem.SubList.ForEach(sub => sub.WithStore = selectedItem.WithStore ? 'Y' : 'N');
                CreatePopup(typeof(View.Popup.RemittanceExchangeCancelView), ViewModelCode.SUNERP_REMITTANCE_CANCEL
                    , new EditRemittanceTranMessage() { bData = selectedItem, bActionType = ActionType.UPDATE }
                    , true, ActionType.UPDATE, true, false);

            }
        }
        private void OnReserve(object pData) {
            var selectedItem = ((GetRemittanceTranExchangeHeaderModel)pData);
            selectedItem.SubList.ForEach(sub => sub.WithStore = selectedItem.WithStore ? 'Y' : 'N');
            Check_ActionCodeProcess("RESERVE", new EditRemittanceTranMessage() { bData = selectedItem });
        }


        private void OnPopDetail(object pRecord) {
            var selectedItem = ((GetRemittanceTranExchangeHeaderModel)pRecord);

            CreatePopup_TransferAllTran(selectedItem.UUID);
        }


        private async void PopUpAgentRemark(object pData) {
            var selectedItem = ((GetRemittanceTranExchangeModel)pData);
            string pAgentCodeIn = selectedItem.AgentCodeIn;

            var _AgentRemarkResult = new List<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>();

            Base.BaseService.GetAgentRemarkHistoryRp _agentRemarkHistoryRp = await _baserepository.GetAgentRemarkHistoryListAsync(new Base.BaseService.GetAgentRemarkHistoryRt() {
                pAgentCodeIn = pAgentCodeIn,
                pCompNo = LoginInfo.wCompNo,
                pUserRid = LoginInfo.wUserRid ?? 0,
                pForFunc = "",
                pLocation = ""
            });

            if (_agentRemarkHistoryRp.mLst != null)
                _agentRemarkHistoryRp.mLst.ToList().ForEach(e => _AgentRemarkResult.Add(e.CastWithPropertyNames<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>()));

            new Task(() => CreatePopup_AgentRemark(pAgentCodeIn, _AgentRemarkResult.ToArray())).Start();
        }

        public void Pop_Page(object pValue) {
            
            var selectedItem = ((GetRemittanceTranExchangeModel)(pValue as object[])[2]);
            RemittanceTranExchangeListResult.Where(q => q.BatchUUID == selectedItem.BatchUUID).FirstOrDefault().CanExchange = true;
            Base_Pop_Page(pValue);
        }
        #endregion
    }
}
