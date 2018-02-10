using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    public class FxRateLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FxRateLstViewModel>(TypeKey);
        }

        #region properties

        private IAccountingRepository __repository = new AccountingRepository();

        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FXRATELST;
            TitleName = Lang.typeFXRATELST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.wText1 = string.Empty;
            _spvm.wText2 = string.Empty;
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(FxRateDtlView),
                "",
                new ModelBase() { bActionType = ActionType.INSERT },
                true,
                ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType _actionType = (ActionType)Enum.Parse(typeof(ActionType), pActionType);
            switch (_actionType) {
                case ActionType.EDIT:
                    CreatePopup(typeof(FxRateDtlView),
                        "",
                       pParam,
                       true,
                       ActionType.INSERT);
                    break;
                default:
                    break;
            }
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion public function

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pText_Text = Lang.global_txtCurrency, pVisibility = true, pSeq = 1, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pText_Text = Lang.global_txtExchangeCurrCode, pVisibility = true, pSeq = 2, pParentPanel = ParentPanel.NormalPanel });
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


        private ObservableCollection<GetFxRateListResult> _FxRateLst;
        public ObservableCollection<GetFxRateListResult> FxRateLst {
            get {
                return _FxRateLst;
            }
            set {
                Set(() => FxRateLst, ref _FxRateLst, value);
            }
        }

        #endregion

        #region icommand

        private ICommand _EditCommand;
        public ICommand EditCommand {
            get {
                if (_EditCommand == null) {
                    _EditCommand = new RelayCommand<GetFxRateListResult>(OnEditData);
                }
                return _EditCommand;
            }
        }

        #endregion icommand

        #region private function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetFxRateListRt _rt = new GetFxRateListRt {
                    pCurrCode = _spvm.wText1,
                    pToCurrCode = _spvm.wText2,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bSort = _UcPagerVM.SortParam
                };
                GetFxRateListRp _u = await __repository.GetFxRateList(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        FxRateLst = new ObservableCollection<GetFxRateListResult>(_u.wLst);
                        _UcPagerVM.RecordCount = _u.wLst.Select(x => x.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        if (FxRateLst != null) {
                            FxRateLst.Clear();
                        }
                        _UcPagerVM.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (FxRateLst != null) {
                        FxRateLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                }

            } finally {
                IsBusy = false;
            }
        }
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void OnEditData(GetFxRateListResult obj) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = obj, bRowID = obj.RowID });
        }

        #endregion
    }
}
