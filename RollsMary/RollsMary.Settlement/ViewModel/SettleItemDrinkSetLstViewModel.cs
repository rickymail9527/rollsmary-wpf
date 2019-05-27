using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SettleItemDrinkSetLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleItemDrinkSetLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion private properties

        #region Constructor
        public SettleItemDrinkSetLstViewModel(ISettlementRepository pRepository) {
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
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetSettleItemDrinkSetLstResult> _SettleItemDrinkSetLstResult;
        public ObservableCollection<GetSettleItemDrinkSetLstResult> SettleItemDrinkSetLstResult {
            get { return _SettleItemDrinkSetLstResult; }
            set { Set(() => SettleItemDrinkSetLstResult, ref _SettleItemDrinkSetLstResult, value); }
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

        #endregion

        #region Command
        //Grid Command

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditGrid(param));
                }
                return _editGrid;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLEITEMDRINKSETLST;
            TitleName = Lang.typeSETTLEITEMDRINKSETLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
            GetSettleItemDrinkSetLstResult sResult = new GetSettleItemDrinkSetLstResult();
            try {
                IsBusy = true;
                GetSettleItemDrinkSetLstRt _rt = new GetSettleItemDrinkSetLstRt();
                _rt.pCompNo = 0;
                _rt.pCurrCode = "";
                _rt.pAgentCodeIn = "";
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pIsDefault = "Y";
                _rt.bPageNum = 1;
                _rt.bPageSize = 100;
                GetSettleItemDrinkSetLstRp _c =  _repository.GetSettleItemDrinkSetLst(_rt);
                
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        sResult = _c.wLst.FirstOrDefault();                     
                    } 
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
                IsBusy = false;
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
                ModelBase _param = new EditSettleItemDrinkSetMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I', bData = sResult };
                CreatePageSettleItemDrinkSetDtl(_param);
            }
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
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }


        #endregion

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;

                GetSettleItemDrinkSetLstRt _rt = new GetSettleItemDrinkSetLstRt();
                _rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                _rt.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pIsDefault = "N";
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetSettleItemDrinkSetLstRp _c = await _repository.GetSettleItemDrinkSetLstAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        SettleItemDrinkSetLstResult = new ObservableCollection<GetSettleItemDrinkSetLstResult>(_c.wLst);
                        _UcPagerVM.RecordCount = SettleItemDrinkSetLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        SettleItemDrinkSetLstResult = new ObservableCollection<GetSettleItemDrinkSetLstResult>();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
                IsBusy = false;
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditGrid(object pRecord) {
            ActionType _at = ActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new EditSettleItemDrinkSetMessage() { bData = pRecord, bActionType = ActionType.EDIT });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageSettleItemDrinkSetDtl(pParam);
        }

        private void CreatePageSettleItemDrinkSetDtl(ModelBase pParam) {
            CreatePage(typeof(SettleItemDrinkSetDtlView).Module.Name, typeof(SettleItemDrinkSetDtlView).FullName, ViewModelCode.SETTLEITEMDRINKSETDTL, pParam, pParam.bActionType);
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

        private void SetInitSearchPanel() {
            // 地區, 公司, 貨幣
            _spvm.UcCompanyVM.VisCurrCode = Visibility.Visible;
            _spvm.UcCompanyVM.IsShowAllCompany = true;
            _spvm.UcCompanyVM.IsShowDropDownComp = true;
            _spvm.UcCompanyVM.IsShowCurrCode = true;
            _spvm.UcCompanyVM.IsShowAllCurrency = true;
            _spvm.UcCompanyVM.SelectedCompany = Share.Global.SysInfo.UcCompany.Where(q => q.wLocation == _spvm.UcCompanyVM.wLocation && q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;

            // 代理
            _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;

        }
        #endregion

    }
}
