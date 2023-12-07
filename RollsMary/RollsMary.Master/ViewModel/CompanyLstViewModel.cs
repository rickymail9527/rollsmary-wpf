using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class CompanyLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompanyLstViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPANYLST;
            base.TitleName = Lang.txtCompanyLst;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<GetCompanyResult> _CompanyResult;
        public ObservableCollection<GetCompanyResult> CompanyResult { get { return _CompanyResult; } set { Set(() => CompanyResult, ref _CompanyResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 2, pText_Text = Lang.global_txtCName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //Add what you want in Search panel
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCodeIn, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.AdvPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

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

        //Command Function
        //Just override the command which you use.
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
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCompanyResult>(pListView);
        //}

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

        #region Function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetCompanyRt _rt = new GetCompanyRt() { pLocation = _spvm.wLocation, bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize, pCName = _spvm.wText1 };
                GetCompanyRp _u = await _repository.GetCompany(_rt);
                //_ucCustomerLstVM.wAgentCodeIn = _ucAgentVM.wAgentCodeIn;
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetCompanyResult[] _lst = _u.wLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wCompNo_DESC|") == 0) {//wCompNo
                                _lst = _lst.OrderByDescending(s => s.wCompNo).ToArray();
                            } else if (_sort.IndexOf("|wCompNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCompNo).ToArray();
                            } else if (_sort.IndexOf("|wCName_DESC|") == 0) {//wCName
                                _lst = _lst.OrderByDescending(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wEName_DESC|") == 0) { //wEName
                                _lst = _lst.OrderByDescending(s => s.wEName).ToArray();
                            } else if (_sort.IndexOf("|wEName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wEName).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode_DESC|") == 0) {//wCurrCode
                                _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            }
                        }

                        CompanyResult = new ObservableCollection<GetCompanyResult>(_lst);
                        _UcPagerVM.RecordCount = CompanyResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (CompanyResult != null)
                            CompanyResult.Clear();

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
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = ((GetCompanyResult)pRecord).RowID, bActionType = ActionType.EDIT });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePage(typeof(CompanyDtlView).Module.Name, typeof(CompanyDtlView).FullName, ViewModelCode.COMPANYDTL, pParam, pParam.bActionType);

            // Popup View
            //CreatePopup(typeof(CompanyDtlView), "COMPANYDTL_RTN", pParam,true);
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
        #endregion

    }
}