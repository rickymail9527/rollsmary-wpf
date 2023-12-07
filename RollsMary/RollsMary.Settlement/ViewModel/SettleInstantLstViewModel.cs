using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SettleInstantLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleInstantLstViewModel>(TypeKey);
        }

        #region Private Properties
        private ISettlementRepository _repository;

        private Regex __reg = new Regex("^[0-9]+$");
        #endregion

        #region Constructor
        public SettleInstantLstViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region Command
        private ICommand _HaveInstantMthCommand;
        public ICommand HaveInstantMthCommand {
            get {
                if (_HaveInstantMthCommand == null) {
                    _HaveInstantMthCommand = new RelayCommand<GetSettleInstantCommSetLstResult>((param) => OnHaveInstantMthCommand(param));
                }
                return _HaveInstantMthCommand;
            }
        }

        private ICommand _HavePointCommand;
        public ICommand HavePointCommand {
            get {
                if (_HavePointCommand == null) {
                    _HavePointCommand = new RelayCommand<GetSettleInstantCommSetLstResult>((param) => OnHavePointCommand(param));
                }
                return _HavePointCommand;
            }
        }
        #endregion

        #region Public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLEINSTANTMANAGEMENT;
            ModuleTitle = Lang.typeSETTLEINSTANTMANAGEMENT_Core;
            TitleName = Lang.typeSETTLEINSTANTMANAGEMENT_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.SearchCommand, true);
            Set_CommandEnable(CommandLst.SaveCommand, true);

            Run_Base_Command(CommandLst.SearchCommand);

            _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
            _spvm.UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;
            base.Preload();
        }

        private void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            ResetIsDownLevelListVM();
        }

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (SearchPanelVM.UcList1VM.SelectedValue == "D") {
                SearchPanelVM.SearchPanelModel.Where(x => x.pControl == SearchControl.AgentCode).FirstOrDefault().pVisibility = false;
                SearchPanelVM.UcAgentCodeVM.Reset();
            } else {
                SearchPanelVM.SearchPanelModel.Where(x => x.pControl == SearchControl.AgentCode).FirstOrDefault().pVisibility = true;
            }
            ResetIsDownLevelListVM();
            _spvm.RefreshLayout();
        }

        private void ResetIsDownLevelListVM() {
            if (SearchPanelVM.UcCompanyVM.SelectedCompany != null) {
                if (SearchPanelVM.UcCompanyVM.SelectedCompany.wCompNo == 0 && SearchPanelVM.UcList1VM.SelectedValue == "I") {
                    SearchPanelVM.UcList2VM.wIsEnabled = false;
                    SearchPanelVM.UcList2VM.SelectedValue = "N";
                } else {
                    SearchPanelVM.UcList2VM.wIsEnabled = true;
                    SearchPanelVM.UcList2VM.SelectedValue = "Y";
                }
            }
        }

        public override void Run_ResetCommand() {
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand() && ValidateSearchRule();
        }

        public override void Run_SearchCommand() {
            LoadData();
        }

        public override bool Before_SaveCommand() {

            DataList<GetSettleInstantCommSetLstResult> EditedData = SettleInstantCommSetLst.GetChange();
            if (EditedData.Count == 0) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoNoChange);

                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            SaveData();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(PopupAddSettleInstantCommView), "POPUPADDSETTLEINSTANTCOMM", new ModelBase() { }, true, ActionType.INSERT, true);

            base.Run_AddCommand();
        }

        #endregion

        #region Data Binding
        private bool __isBusy;
        public bool IsBusy { get { return __isBusy; } set { Set(() => IsBusy, ref __isBusy, value); } }

        private double __WidthAgentCodeCol;
        public double WidthAgentCodeCol {
            get { return __WidthAgentCodeCol; }
            set { Set(() => WidthAgentCodeCol, ref __WidthAgentCodeCol, value); }
        }

        private double __WidthPermanentMonSettleCol;
        public double WidthPermanentMonSettleCol {
            get { return __WidthPermanentMonSettleCol; }
            set { Set(() => WidthPermanentMonSettleCol, ref __WidthPermanentMonSettleCol, value); }
        }

        private double __WidthCashPointCol;
        public double WidthCashPointCol {
            get { return __WidthCashPointCol; }
            set { Set(() => WidthCashPointCol, ref __WidthCashPointCol, value); }
        }

        private double __WidthCapitalCommCol;
        public double WidthCapitalCommCol {
            get { return __WidthCapitalCommCol; }
            set { Set(() => WidthCapitalCommCol, ref __WidthCapitalCommCol, value); }
        }

        private double __WidthCapitalPointCol;
        public double WidthCapitalPointCol {
            get { return __WidthCapitalPointCol; }
            set { Set(() => WidthCapitalPointCol, ref __WidthCapitalPointCol, value); }
        }

        private double __WidthIOUCommCol;
        public double WidthIOUCommCol {
            get { return __WidthIOUCommCol; }
            set { Set(() => WidthIOUCommCol, ref __WidthIOUCommCol, value); }
        }

        private double __WidthIOUPointCol;
        public double WidthIOUPointCol {
            get { return __WidthIOUPointCol; }
            set { Set(() => WidthIOUPointCol, ref __WidthIOUPointCol, value); }
        }

        private double __WidthCompIOUCommCol;
        public double WidthCompIOUCommCol {
            get { return __WidthCompIOUCommCol; }
            set { Set(() => WidthCompIOUCommCol, ref __WidthCompIOUCommCol, value); }
        }

        private double __WidthCompIOUPointCol;
        public double WidthCompIOUPointCol {
            get { return __WidthCompIOUPointCol; }
            set { Set(() => WidthCompIOUPointCol, ref __WidthCompIOUPointCol, value); }
        }

        private double __WidthMonthPointCol;
        public double WidthMonthPointCol {
            get { return __WidthMonthPointCol; }
            set { Set(() => WidthMonthPointCol, ref __WidthMonthPointCol, value); }
        }

        private double __WidthHavePointCol;
        public double WidthHavePointCol {
            get { return __WidthHavePointCol; }
            set { Set(() => WidthHavePointCol, ref __WidthHavePointCol, value); }
        }

        private double __WidthLineGrpCol;
        public double WidthLineGrpCol
        {
            get { return __WidthLineGrpCol; }
            set { Set(() => WidthLineGrpCol, ref __WidthLineGrpCol, value); }
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.InstantTypeOptLst.Options, pUcList_ItemListName = Lang.global_txtTypeCode });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 3, pVisibility = false, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.InstantDownLvOptLst.Options, pUcList_ItemListName = Lang.txtWithDownLv });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.InstantSettleTypeOptLst.Options, pUcList_ItemListName = Lang.global_txtValue });

                    _spvm.UcCompanyVM.IsShowAllCompany = false;
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private DataList<GetSettleInstantCommSetLstResult> __SettleInstantCommSetLst;
        public DataList<GetSettleInstantCommSetLstResult> SettleInstantCommSetLst {
            get { return __SettleInstantCommSetLst; }
            set {
                Set(() => SettleInstantCommSetLst, ref __SettleInstantCommSetLst, value);
            }
        }
        #endregion

        #region Private Functions

        private async void LoadData() {
            try {
                IsBusy = true;
                SetGridColWidth();
                string _type = _spvm.UcList1VM.SelectedValue;
                if (_spvm.UcList1VM != null && _spvm.UcList1VM.SelectedValue != null && _spvm.UcList1VM.SelectedValue == "D1") {
                    _type = "D";

                }
                GetSettleInstantCommSetLstRp _rp = await _repository.GetSettleInstantCommSetLst(new GetSettleInstantCommSetLstRt() {
                    pLocation = _spvm.UcCompanyVM.wLocation,
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                    pIncludeDownLine = _spvm.UcList2VM.SelectedValue,
                    pType = _type,//_spvm.UcList1VM.SelectedValue,
                    pSettleType = _spvm.UcList3VM.SelectedValue
                });
                if (_rp.wLst == null || _rp.wLst.Count() == 0) {
                    SettleInstantCommSetLst = new DataList<GetSettleInstantCommSetLstResult>();
                    ShowMessage(DialogType.Information, Lang.txtNoData);
                } else {
                    //_rp.wLst.Where(r => r.wType == "D" && !string.IsNullOrEmpty(r.wAgentCodeIn)).ToList().ForEach(r => r.wType = "D1");
                    SettleInstantCommSetLst = new DataList<GetSettleInstantCommSetLstResult>(_rp.wLst);

                    if (_spvm != null)
                        _spvm.ShowShortSearchPanel();
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            if (SettleInstantCommSetLst == null || SettleInstantCommSetLst.Count == 0) {
                ShowMessage(DialogType.Information, Lang.txtNoData);
                return;
            }
            try {
                IsBusy = true;

                List<GetSettleInstantCommSetLstResult> _updateLst = new List<GetSettleInstantCommSetLstResult>();

                int? _errCode = 0;
                string _msg = string.Empty;

                DataList<GetSettleInstantCommSetLstResult> EditedData = SettleInstantCommSetLst.GetChange();
                foreach (var item in EditedData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                    item.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _updateLst.Add(item);
                }

                if (_updateLst.Count() > 0) {
                    _updateLst.Where(r => r.wType == "D1").ToList().ForEach(r => r.wType = "D");
                    OnlyMsgRp _u = await _repository.SetSettleInstantCommSetProcess(new SetSettleInstantCommSetProcessRt() { pData = _updateLst.ToArray(), bMainCompNo = LoginInfo.wCompMainNo });
                    _errCode = _u.ErrCode;
                    _msg = _u.msg;
                }


                if (_errCode == 0) {
                    LoadData();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.IsShowCurrCode = false;
            _spvm.UcCompanyVM.IsShowAllLocation = false;
        }

        private void SetGridColWidth() {
            WidthAgentCodeCol = 150;
            WidthCashPointCol = 100;
            WidthCapitalCommCol = 100;
            WidthCapitalPointCol = 100;
            WidthIOUCommCol = 100;
            WidthIOUPointCol = 100;
            WidthCompIOUCommCol = 120;
            WidthCompIOUPointCol = 120;
            WidthHavePointCol = 90;
            WidthMonthPointCol = 100;
            WidthPermanentMonSettleCol = 140;
            if ((_spvm.UcList1VM.SelectedValue == "I" || _spvm.UcList1VM.SelectedValue == "D1") && _spvm.UcList3VM.SelectedValue == "I") {
                WidthCashPointCol = 0;
                WidthCapitalCommCol = 0;
                WidthCapitalPointCol = 0;
                WidthIOUCommCol = 0;
                WidthIOUPointCol = 0;
                WidthCompIOUCommCol = 0;
                WidthCompIOUPointCol = 0;
                WidthHavePointCol = 0;
                WidthMonthPointCol = 0;
            } else if (_spvm.UcList1VM.SelectedValue == "D" && _spvm.UcList3VM.SelectedValue == "I") {
                WidthAgentCodeCol = 0;
                WidthCashPointCol = 0;
                WidthCapitalCommCol = 0;
                WidthCapitalPointCol = 0;
                WidthIOUCommCol = 0;
                WidthIOUPointCol = 0;
                WidthCompIOUCommCol = 0;
                WidthCompIOUPointCol = 0;
                WidthHavePointCol = 0;
                WidthMonthPointCol = 0;
                WidthPermanentMonSettleCol = 0;
            } else if (_spvm.UcList1VM.SelectedValue == "D" && _spvm.UcList3VM.SelectedValue == "MI") {
                WidthAgentCodeCol = 0;
                WidthHavePointCol = 0;
                WidthPermanentMonSettleCol = 0;
            }


            WidthLineGrpCol = _spvm.UcList1VM.SelectedValue == "D" ? 40 : 0;            
        }

        private void OnHaveInstantMthCommand(GetSettleInstantCommSetLstResult param) {
            SettleInstantCommSetLst.Where(x => x.wAgentCodeIn == param.wAgentCodeIn).Select(x => { x.wHaveMthInstant = param.wHaveMthInstant; return x; }).ToList();
        }

        private void OnHavePointCommand(GetSettleInstantCommSetLstResult param) {
            SettleInstantCommSetLst.Where(x => x.wAgentCodeIn == param.wAgentCodeIn).Select(x => { x.wHavePoint = param.wHavePoint; return x; }).ToList();
        }

        private bool ValidateSearchRule() {
            if (string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCodeIn) && _spvm.UcList2VM.SelectedValue == "Y" && _spvm.UcList1VM.SelectedValue == "I") {
                ShowMessage(DialogType.Warning, Lang.msgErrMustInputAgentIfDownLvSelected);
                return false;
            } else if (_spvm.UcCompanyVM.SelectedCompany.wCompNo == 0 && _spvm.UcList1VM.SelectedValue == "I") {
                ShowMessage(DialogType.Warning, Lang.msgErrMustInputAgentIfGroupIndividualSelected);
                return false;
            } else if (_spvm.UcList1VM.SelectedValue == "D1" && string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Warning, Lang.msgErrMustInputAgentIfTypeSelected);
                return false;
            } else {
                return true;
            }
        }

        private void InitControl() {
            _spvm.Reset();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == ViewModelCode.POPUPADDSETTLEINSTANTCOMM) {
                base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);

                LoadData();
            }
        }
        #endregion
    }
}
