using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model.Message;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using RollsMary.TeleBet.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class CustomerChipTranBLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustomerChipTranBLstViewModel>(TypeKey);
        }

        #region properties members
        private ITelebetRepository _repository;
        #endregion

        #region Constructor
        public CustomerChipTranBLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口， 狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcCustomerID, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 2, pText_Text = Lang.global_txtName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 3, pText_Text = Lang.wTelbSMS, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = true;
                    //_spvm.UcDateTimePeriodVM.Reset();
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

        private ObservableCollection<GetCustomerChipTranByTypeResult> _CustomerChipTranByTypeResult;
        public ObservableCollection<GetCustomerChipTranByTypeResult> CustomerChipTranByTypeResult {
            get { return _CustomerChipTranByTypeResult; }
            set { Set(() => CustomerChipTranByTypeResult, ref _CustomerChipTranByTypeResult, value); }
        }
        #endregion

        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }


        //控制px_ProcessAction裏面調用的
        private bool IsAgentInfoLite = false;
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTOMERCHIPTRANBLST;
            ModuleTitle = Lang.typeCUSTOMERCHIPTRANBLST_Core;

            TitleName = Lang.typeCUSTOMERCHIPTRANBLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new EditChipTranMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageCustomerChipTranBDTL(_param);
            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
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
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //	base.Base_ListViewExport<GetCustomerChipTranByTypeResult>(pListView);
        //}

        #endregion

        #region private function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetCustomerChipTranByTypeRt pRt = new GetCustomerChipTranByTypeRt();
                pRt.pTranType = "";
                pRt.pType = "";
                pRt.pLineGrp = LoginInfo.wLineGrp;
                pRt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                pRt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                pRt.pCustomerRowID = _spvm.UcCustomerIDVM.wCustomerID;
                pRt.pCompLocation = _spvm.UcCompanyVM.wLocation;
                pRt.pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation == null ? LoginInfo.wCompLocationGrp : _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                pRt.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                pRt.pFromCreateDate = _spvm.UcDateTimePeriodVM.wFmDate;
                pRt.pToCreateDate = _spvm.UcDateTimePeriodVM.wToDate;
                pRt.pDepositor = _spvm.wText1;
                pRt.pTelbSMS = _spvm.wText2;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;

                GetCustomerChipTranByTypeRp _rp = new GetCustomerChipTranByTypeRp();
                _rp = await _repository.GetCustomerChipTranByType(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        CustomerChipTranByTypeResult = new ObservableCollection<GetCustomerChipTranByTypeResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = CustomerChipTranByTypeResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (CustomerChipTranByTypeResult != null) {
                            CustomerChipTranByTypeResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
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

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.wLocation = LoginInfo.wLocation;
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            _spvm.UcDateTimePeriodVM.wFmDate = LoginInfo.wDateStartTime;
            _spvm.UcDateTimePeriodVM.wToDate = (DateTime.UtcNow.AddHours(8) > LoginInfo.wDateEndTime) ? DateTime.UtcNow.AddHours(8) : LoginInfo.wDateEndTime;

        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditChipTranMessage() { RowId = ((GetCustomerChipTranByTypeResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT });
            //Check_ActionCodeProcess("EDIT", new EditAgentMessage() { RowId = ((GetAgentRoveListResult)pRecord).RowID });

        }



        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageCustomerChipTranBDTL(pParam);
        }

        private void CreatePageCustomerChipTranBDTL(ModelBase pParam) {
            if (!IsAgentInfoLite) {

                CreatePage(typeof(CustomerChipTranBDtlView).Module.Name, typeof(CustomerChipTranBDtlView).FullName, ViewModelCode.CUSTOMERCHIPTRANBDTL, pParam, pParam.bActionType);

            } else {
                IsAgentInfoLite = false;
                GetCustomerChipTranByTypeResult _data = pParam.bData as GetCustomerChipTranByTypeResult;

                CreatePopup_AgentSummary(_data.wAgentCodeIn);
            }

        }
        #endregion


    }
}
