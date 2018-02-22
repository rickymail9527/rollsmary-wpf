using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.Model;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Others.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class OtherJunketLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OtherJunketLstViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository;
        #endregion

        #region Constructor
        public OtherJunketLstViewModel(IOthersRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetJunketLstResult> _JunketLstResult;
        public ObservableCollection<GetJunketLstResult> JunketLstResult { get { return _JunketLstResult; } set { Set(() => JunketLstResult, ref _JunketLstResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wJunketCode, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 2, pText_Text = Lang.wCName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });


                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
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
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OTHERJUNKETLST;
            ModuleTitle = Lang.typeOTHERJUNKETLST_Core;
            TitleName = Lang.typeOTHERJUNKETLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_AddCommand() {
            ModelBase _param = new EditRemittanceTranMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageJunketDtl(_param);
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
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetJunketLstResult>(pListView);
        //}


        #endregion

        #region private Function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetJunketLstRt _rt = new GetJunketLstRt() { pJunketCode = _spvm.wText1, pCName = _spvm.wText2, bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize };
                GetJunketLstRp _u = await _repository.GetJunketLst(_rt);
                //_ucCustomerLstVM.wAgentCodeIn = _ucAgentVM.wAgentCodeIn;
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        JunketLstResult = new ObservableCollection<GetJunketLstResult>(_u.wLst);
                        _UcPagerVM.RecordCount = JunketLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (JunketLstResult != null)
                            JunketLstResult.Clear();

                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }


        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { bData = pRecord, bActionType = ActionType.EDIT, bRowID = ((GetJunketLstResult)pRecord).RowID, pActionType = 'U' });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            //CreatePage(typeof(CompanyDtlView).Module.Name, typeof(CompanyDtlView).FullName, ViewModelCode.COMPANYDTL, pParam, pParam.bActionType);

            // Popup View
            //CreatePopup(typeof(CompanyDtlView), "COMPANYDTL_RTN", pParam,true);
            CreatePageJunketDtl(pParam);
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

        private void CreatePageJunketDtl(ModelBase pParam) {

            CreatePage(typeof(OtherJunketDtlView).Module.Name, typeof(OtherJunketDtlView).FullName, ViewModelCode.OTHERJUNKETDTL, pParam, pParam.bActionType);

        }
        #endregion
    }
}
