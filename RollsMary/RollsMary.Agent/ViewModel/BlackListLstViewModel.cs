using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class BlackListLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BlackListLstViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BLACKLISTLST;
            ModuleTitle = Lang.txtBlackListLst;
            this.TitleName = Lang.txtBlackListLst;
            base.Set_ViewModel();
        }
        public override void Preload() {
            //Run_Base_Command(CommandLst.SearchCommand);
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

            bool _isValid = false;
            if (!string.IsNullOrEmpty(_spvm.wText1) || !string.IsNullOrEmpty(_spvm.wText2) || !string.IsNullOrEmpty(_spvm.UcList1VM.Key) || !string.IsNullOrEmpty(_spvm.wText3) || !string.IsNullOrEmpty(_spvm.wText4)) {
                _isValid = true;
            }

            if ((_spvm.UcDateTimePeriodVM.wFmDate != null || _spvm.UcDateTimePeriodVM.wToDate != null) || (_spvm.UcDateTimePeriod2VM.wFmDate != null || _spvm.UcDateTimePeriod2VM.wToDate != null)) {
                _isValid = true;
            }

            if (_isValid) {
                return base.Before_SearchCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgPlsInputOneSearchField);
                return false;
            }
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            OnExcelReport();
            base.Run_ExportCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBlackListListResult>(pListView);
        //}


        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtBlackListName });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtBlackListTransliterate });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.NationalityOptionLst.Options, pUcList_ItemListName = Lang.global_txtNationality, pUcList_ShowType = UcListShowType.ComboBox });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_txtDatePeriod = Lang.global_txtBirthDate });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtIDTypeName });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text4, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtIDNo });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.BlackListTypeOptionLst.OptionsAll, pUcList_ItemListName = Lang.global_txtBlackListType });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod2, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_txtDatePeriod = Lang.global_txtProhibitEndDate });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pSeq = 9, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.OptionsAll, pUcList_ItemListName = Lang.RecStatus, pUcList_ShowType = UcListShowType.ComboBox });

                    _spvm.UcDateTimePeriodVM.IsShowDateShift = _spvm.UcDateTimePeriodVM.IsShowTime = false;
                    _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
                    _spvm.UcDateTimePeriod2VM.IsShowDateShift = _spvm.UcDateTimePeriod2VM.IsShowTime = false;
                    _spvm.UcDateTimePeriod2VM.wFmDate = _spvm.UcDateTimePeriod2VM.wToDate = null;
                    //狀態Default  有效
                    _spvm.UcList3VM.SelectedValue = "A";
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
            CreatePageBlackListTranDtl(_param);
            base.Run_AddCommand();
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<GetBlackListListResult>(OnEditCommand);
                }
                return _editGrid;
            }
        }

        private ICommand _BlackListImportCommand;

        public ICommand BlackListImportCommand {
            get {
                if (_BlackListImportCommand == null) {
                    _BlackListImportCommand = new RelayCommand(OnBlackListImport);
                }
                return _BlackListImportCommand;
            }
        }

        private ObservableCollection<GetBlackListListResult> _roveTranLstResult;
        public ObservableCollection<GetBlackListListResult> BlackListLstResult {
            get { return _roveTranLstResult; }
            set { Set(() => BlackListLstResult, ref _roveTranLstResult, value); }
        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetBlackListListRt pRt = new GetBlackListListRt();
                pRt.pBlackListName = _spvm.wText1;
                pRt.pBlackListTransliterate = _spvm.wText2;
                pRt.pNationality = _spvm.UcList1VM.Key ?? "";
                pRt.pBeginBirthDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDate : null;
                pRt.pEndBirthDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDate : null;
                pRt.pIDTypeName = _spvm.wText3;
                pRt.pIDNo = _spvm.wText4;
                pRt.pProhibitBeginDate = (_spvm.UcDateTimePeriod2VM != null) ? _spvm.UcDateTimePeriod2VM.wFmDate : null;
                pRt.pProhibitEndDate = (_spvm.UcDateTimePeriod2VM != null) ? _spvm.UcDateTimePeriod2VM.wToDate : null;
                pRt.pBlackListType = _spvm.UcList2VM.SelectedValue;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                pRt.pRecStatus = _spvm.UcList3VM.Key ?? "";
                //pRt.pCompNo = null;
                GetBlackListListRp _rp = new GetBlackListListRp();
                _rp = await _repository.GetBlackListLst(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        BlackListLstResult = new ObservableCollection<GetBlackListListResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = BlackListLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (BlackListLstResult != null) {
                            BlackListLstResult.Clear();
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
            CreatePageBlackListTranDtl(pParam);
        }

        private void CreatePageBlackListTranDtl(ModelBase pParam) {

            CreatePage(typeof(BlackListDtlView).Module.Name, typeof(BlackListDtlView).FullName, ViewModelCode.BLACKLISTLST, pParam, pParam.bActionType);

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

        private void OnEditCommand(GetBlackListListResult item) {
            Check_ActionCodeProcess("EDIT", new EditAgentMessage() { RowId = item.RowID, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        //private void SetInitSearchPanel() {
        //    _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
        //    _spvm.UcCompanyVM.SelectedCompany = Share.Global.SysInfo.UcCompany.Where(q => q.wLocation == _spvm.UcCompanyVM.wLocation && q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
        //    _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
        //}

        private void OnBlackListImport() {
            CreatePage(typeof(BlackListImportLstView).Module.Name, typeof(BlackListImportLstView).FullName, ViewModelCode.BLACKLISTIMPORTLST, new ModelBase() { bActionType = ActionType.EDIT, bRowID = 0 }, ActionType.EDIT);
        }

        private void OnExcelReport() {
            string _pBlackListName = _spvm.wText1;
            string _pBlackListTransliterate = _spvm.wText2;
            string _pNationality = _spvm.UcList1VM.Key ?? "";
            DateTime? _pBeginBirthDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDate : null;
            DateTime? _pEndBirthDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDate : null;
            string _pIDTypeName = _spvm.wText3;
            string _pIDNo = _spvm.wText4;
            DateTime? _pProhibitBeginDate = (_spvm.UcDateTimePeriod2VM != null) ? _spvm.UcDateTimePeriod2VM.wFmDate : null;
            DateTime? _pProhibitEndDate = (_spvm.UcDateTimePeriod2VM != null) ? _spvm.UcDateTimePeriod2VM.wToDate : null;
            string _pBlackListType = _spvm.UcList2VM.SelectedValue;
            string pFunctionCd = "rBlackListReport";
            string strExtend = string.Format("pReport={0}&pBlackListName={1}&pBlackListTransliterate={2}&pNationality={3}&pBeginBirthDate={4}" +
                                                "&pEndBirthDate={5}&pIDTypeName={6}&pIDNo={7}&pProhibitBeginDate={8}&pProhibitEndDate={9}&pBlackListType={10}"
                                                , pFunctionCd, _pBlackListName, _pBlackListTransliterate, _pNationality, _pBeginBirthDate
                                                , _pEndBirthDate, _pIDTypeName, _pIDNo, _pProhibitBeginDate, _pProhibitEndDate, _pBlackListType);
            Call_ExcelExport(strExtend, base.FunctionCd);
        }
        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }

        #endregion


    }

}
