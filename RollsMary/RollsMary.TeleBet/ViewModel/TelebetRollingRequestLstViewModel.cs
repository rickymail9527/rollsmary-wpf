using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model.Message;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class TelebetRollingRequestLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelebetRollingRequestLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;

        #endregion private properties

        #region Constructor
        public TelebetRollingRequestLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }

        #endregion

        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //上線， 中文姓名，登入戶口，狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pCompIsShowAllCompany = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options, pUcList_ItemListName = Lang.wChipCode
                    });



                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private void SetInitSearchPanel() {
            //_spvm.UcList1VM.SelectedItem.Key = "";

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

        private ObservableCollection<GetTelebetRollingRequestResult> _TelebetRollingRequestResult;
        public ObservableCollection<GetTelebetRollingRequestResult> TelebetRollingRequestResult {
            get { return _TelebetRollingRequestResult; }
            set { Set(() => TelebetRollingRequestResult, ref _TelebetRollingRequestResult, value); }
        }

        private bool IsConfirm = false;
        private bool IsCancel = false;


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELEBETROLLINGREQUESTLST;
            TitleName = Lang.typeTELEBETROLLINGREQUESTLST_Core;
            this.TitleName = Lang.typeTELEBETROLLINGREQUESTLST_Core;

            base.Set_ViewModel();

        }
        public override void Preload() {
            if (ParamIn != null && ParamIn.bRt != null) {



                FunctionCd = ViewModelCode.TELEBETROLLINGREQUESTLST;
                TitleName = Lang.typeTELEBETROLLINGREQUESTLST_Core;
                this.TitleName = Lang.typeTELEBETROLLINGREQUESTLST_Core;


            }

            base.Preload();
        }

        private async void LoadData() {
            try {

                GetTelebetRollingRequestRt pRt = new GetTelebetRollingRequestRt();
                pRt.pCompno = _spvm.UcCompanyVM.wCompNo;
                pRt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                pRt.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                pRt.pChipCode = _spvm.UcList1VM.Key;

                GetTelebetRollingRequestRp _rp = new GetTelebetRollingRequestRp();
                _rp = await _repository.GetTelebetRollingRequest(pRt);
                if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                    TelebetRollingRequestResult = new ObservableCollection<GetTelebetRollingRequestResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = TelebetRollingRequestResult.Count;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (TelebetRollingRequestResult != null) {
                        TelebetRollingRequestResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }


        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            //__PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        private ICommand _ConfirmCommand;
        public ICommand ConfirmCommand {
            get {
                if (_ConfirmCommand == null) {
                    _ConfirmCommand = new RelayCommand<GetTelebetRollingRequestResult>(OnConfirmCommand);
                }
                return _ConfirmCommand;
            }
        }

        private ICommand _CancelCommand;
        public ICommand CancelCommand {
            get {
                if (_CancelCommand == null) {
                    _CancelCommand = new RelayCommand<GetTelebetRollingRequestResult>(OnCancelCommand);
                }
                return _CancelCommand;
            }
        }



        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (IsConfirm) {
                //CreatePageCustChipTranDtl(pParam);
                CreateCounterRollingView(pParam);
                IsConfirm = false;
            } else if (IsCancel) {
                CancelRollingRequest(pParam);
                IsCancel = false;

            }
        }


        private void OnConfirmCommand(GetTelebetRollingRequestResult pData) {
            IsConfirm = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }


        private void OnCancelCommand(GetTelebetRollingRequestResult pData) {
            IsCancel = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });

        }

        private async void CancelRollingRequest(ModelBase pParam) {
            GetTelebetRollingRequestResult rt = new GetTelebetRollingRequestResult();
            rt = pParam.bData as GetTelebetRollingRequestResult;

            rt.wCurDateTime = DateTime.Now;
            rt.wRequestUpdBy = base.UpdateUserRid ?? 0;
            rt.wUpdBy = base.UpdateUserRid ?? 0;
            rt.wUpdDt = DateTime.Now;
            rt.wStatus = 'F';

            SetTelebetRollingRequestRp _rp = await _repository.SetTelebetRollingRequest(rt, 'U');

            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }

        }

        private void CreateCounterRollingView(ModelBase pParam) {
            long _RowID = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).RowID : 0;
            int _compNo = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wCompNo : 0;
            string _cageCodeIn = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wCageCodeIn.ToString() : string.Empty;
            long _customerRid = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wCustomerRid : 0;
            string _telbCustomerId = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wTelbCustomerID.ToString() : string.Empty;
            string _tranNo = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wTranNo.ToString() : string.Empty;
            long _rollTranRid = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wRollTranRid : 0;
            string _currCode = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wCurrCode.ToString() : string.Empty;
            string _chipCode = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wChipCode.ToString() : string.Empty;
            decimal _amount = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wAmount : 0;
            string _cardCode = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wCardCode : "";
            string _agentCodeIn = pParam.bData != null ? ((GetTelebetRollingRequestResult)pParam.bData).wAgentCodeIn : "";


            CreatePopup("RollsMary.Rolling.dll", "RollsMary.Rolling.View.CounterRollingView", "TELEBETROLLINGREQUESTLST",
                         new TelebetRollingRequestModel() {
                             bFunctionCd = ViewModelCode.TELEBETROLLINGREQUESTLST, bRowID = _RowID, bCompNo = _compNo, bCageCodeIn = _cageCodeIn, bAgentCodeIn = _agentCodeIn, wCustomerRid = _customerRid,
                             wTelbCustomerID = _telbCustomerId, wTranNo = _tranNo, wRollTranRid = _rollTranRid, wCurrCode = _currCode, wChipCode = _chipCode, wAmount = _amount,
                             wCardCode = _cardCode
                         }, true, ActionType.NONE, false, false);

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
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_SearchCommand();

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }




    }





}
