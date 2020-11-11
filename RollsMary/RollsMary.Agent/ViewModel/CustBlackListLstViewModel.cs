using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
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

namespace RollsMary.Agent.ViewModel {
    public class CustBlackListLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustBlackListLstViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTBLACKLISTLST;
            ModuleTitle = Lang.txtCustBlackListLst;
            this.TitleName = Lang.txtCustBlackListLst;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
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
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCustBlackListListResult>(pListView);
        //}


        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtCName });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtEName });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_txtDatePeriod = Lang.global_txtDateOfBirth });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.IDTypeOptionLst.OptionsAll, pUcList_ItemListName = Lang.wIDType });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtIDNo });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Text = Lang.wIsDICJBlackList });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox2, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Text = Lang.wIsCompBlackList });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox3, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Text = Lang.wIsGroupBlackList });

                    _spvm.UcDateTimePeriodVM.IsShowDateShift = _spvm.UcDateTimePeriodVM.IsShowTime = false;
                    _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;

                    //_spvm.UcCompanyVM.IsShowDropDownComp = true;
                    //_spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowCurrCode = false;

                    //_spvm.UcDateTimePeriodVM.IsShowTime = false;
                    //_spvm.UcDateTimePeriodVM.IsShowDateShift = false;
                    //_spvm.UcDateTimePeriodVM.txtDate = Lang.wDate;

                    //SetInitSearchPanel();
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

        //Command Function
        public override void Run_AddCommand() {
            ModelBase _param = new EditAgentMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageCustBlackListTranDtl(_param);
            base.Run_AddCommand();
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<GetCustBlackListListResult>(OnEditCommand);
                }
                return _editGrid;
            }
        }

        private ObservableCollection<GetCustBlackListListResult> _roveTranLstResult;
        public ObservableCollection<GetCustBlackListListResult> CustBlackListLstResult {
            get { return _roveTranLstResult; }
            set { Set(() => CustBlackListLstResult, ref _roveTranLstResult, value); }
        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetCustBlackListListRt pRt = new GetCustBlackListListRt();
                pRt.pCName = _spvm.wText1;
                pRt.pEName = _spvm.wText2;
                pRt.pBeginBirthDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDate : null;
                pRt.pEndBirthDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDate : null;
                pRt.pIDType = _spvm.UcList1VM.SelectedValue;
                pRt.pIDNo = _spvm.wText3;
                pRt.pwIsDICJBlackList = (_spvm.wCheckBox1 == "Y") ? "Y" : "";
                pRt.pwIsCompBlackList = (_spvm.wCheckBox2 == "Y") ? "Y" : "";
                pRt.pwIsGroupBlackList = (_spvm.wCheckBox3 == "Y") ? "Y" : "";
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                //pRt.pCompNo = null;
                GetCustBlackListListRp _rp = new GetCustBlackListListRp();
                _rp = await _repository.GetCustBlackListLst(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        CustBlackListLstResult = new ObservableCollection<GetCustBlackListListResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = CustBlackListLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (CustBlackListLstResult != null) {
                            CustBlackListLstResult.Clear();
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            CreatePageCustBlackListTranDtl(pParam);
        }

        private void CreatePageCustBlackListTranDtl(ModelBase pParam) {

            CreatePage(typeof(CustBlackListDtlView).Module.Name, typeof(CustBlackListDtlView).FullName, ViewModelCode.CUSTBLACKLISTDTL, pParam, pParam.bActionType);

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

        private void OnEditCommand(GetCustBlackListListResult item) {
            Check_ActionCodeProcess("EDIT", new EditAgentMessage() { RowId = item.RowID, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        //private void SetInitSearchPanel() {
        //    _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
        //    _spvm.UcCompanyVM.SelectedCompany = Share.Global.SysInfo.UcCompany.Where(q => q.wLocation == _spvm.UcCompanyVM.wLocation && q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
        //    _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
        //}
        #endregion


    }

}
