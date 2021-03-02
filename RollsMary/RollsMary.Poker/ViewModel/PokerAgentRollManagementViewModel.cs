

using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    public class PokerAgentRollManagementViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerAgentRollManagementViewModel>(TypeKey);
            //GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerCentreDtlViewModel>(TypeKey);
        }

        #region private properties
        private IPokerRepository _repository;
        #endregion private properties

        #region Constructor
        public PokerAgentRollManagementViewModel(IPokerRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POKERAGENTROLLMANAGEMENT;

            this.TitleName = Lang.typePOKERAGENTROLLMANAGEMENT_Core;
            base.Set_ViewModel();

        }



        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pDatePeriod_txtDatePeriod = Lang.wDateTime,
                        pVisibility = true,
                        pSeq = 2,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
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

                    //狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 6,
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

        private List<GetPokerAgentRollManagementLstResult> _GetPokerAgentRollManagementLstRst;

        public List<GetPokerAgentRollManagementLstResult> GetPokerAgentRollManagementLstRst {
            get {
                if (_GetPokerAgentRollManagementLstRst == null) {
                    _GetPokerAgentRollManagementLstRst = new List<GetPokerAgentRollManagementLstResult>();

                }
                return _GetPokerAgentRollManagementLstRst;
            }

            set { Set(() => GetPokerAgentRollManagementLstRst, ref _GetPokerAgentRollManagementLstRst, value); }
        }

        #region ICommand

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
        #endregion


        #region Public Function

        public override void Preload() {


            base.Preload();

        }

        public override void Run_AddCommand() {
            CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView", ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0, bFunctionCd = FunctionCd }, ActionType.INSERT);
            base.Run_AddCommand();
        }

        private void EditData(object pObject) {

            GetPokerAgentRollManagementLstResult rst = (GetPokerAgentRollManagementLstResult)pObject;

            CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView", ViewModelCode.ROLLCENTERDTL, new ModelBase() { bActionType = ActionType.EDIT, bAgentCodeIn = rst.AgentCodeIn, bGuid = rst.RollingCentreBatchGuid, bRefNo = rst.RollingCentreRefNo }, ActionType.EDIT);

        }

        public override void Run_SearchCommand() {

            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            GetPokerAgentRollManagementLstRst = null;
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            _UcPagerVM.PageNum = 1;
            base.Run_ResetCommand();
        }
        #endregion


        #region Private function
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
                char _RecStatus = ' ';
                if (_spvm.UcList1VM.SelectedValue == "O") {
                    _RecStatus = Convert.ToChar("A");
                } else if (_spvm.UcList1VM.SelectedValue == "C") {
                    _RecStatus = Convert.ToChar("T");
                } else {
                    _RecStatus = ' ';
                }


                GetPokerAgentRollManagementLstRt _rt = new GetPokerAgentRollManagementLstRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pRefNo = _spvm.wText1,
                    pRefTranNo = _spvm.wText2,
                    pStartDate = _spvm.UcDateTimePeriodVM.wFmDate,
                    pEndDate = _spvm.UcDateTimePeriodVM.wToDate,
                    pStatus = _RecStatus,
                    pCurrCode = _spvm.UcCompanyVM.wCurrCode,
                    pPageNum = UcPagerVM.PageNum,
                    pPageSize = UcPagerVM.PageSize
                };


                GetPokerAgentRollManagementLstRp _a = await _repository.GetPokerAgentRollManagementLstAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    this.GetPokerAgentRollManagementLstRst = _a.wLst.ToList();
                    UcPagerVM.RecordCount = _a.wLst.Select(x => x.RecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    GetPokerAgentRollManagementLstRst = null;
                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } finally {
                IsBusy = false;
            }
        }

        private async void OnShowSubCard(object pData) {
            GetPokerAgentRollManagementLstResult selectedItem = ((GetPokerAgentRollManagementLstResult)pData);
            selectedItem.wIsSelected = !((GetPokerAgentRollManagementLstResult)pData).wIsSelected;
            var IsDtlBusy = true;

            try {
                GetPokerAgentRollDtl_ByRowIDRt _rt = new GetPokerAgentRollDtl_ByRowIDRt();
                _rt.pPokerAgentRollRID = selectedItem.RowID;
                GetPokerAgentRollDtl_ByRowIDRp _rp = await _repository.GetPokerAgentRollDtl_ByRowIDAsync(_rt);
                if (_rp.msg == "OK") {
                    selectedItem.wPokerAgentRollSubList = _rp.wResult.ToList();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsDtlBusy = false;
            }
        }
        #endregion


    }
}
