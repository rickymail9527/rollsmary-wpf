
using RollsMary.Base.Model;
using RollsMary.Share.Models;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using GalaSoft.MvvmLight.Command;
using System.Windows.Input;

namespace RollsMary.Enquiry.ViewModel {
    public class TranLogEnquiryViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _UcPagerVM = null;

            _spvm.Cleanup();
            _spvm = null;

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TranLogEnquiryViewModel>(TypeKey);
        }

        #region private properties
        private IEnquiryRepository _repository;
        #endregion private properties

        #region Constructor
        public TranLogEnquiryViewModel(IEnquiryRepository pRepository) {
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
                    //戶口，公司，檔案類型，行動，日期，資料
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TranLogTableOptLst.Options, pUcList_ItemListName = Lang.wDataCode });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ActionStatusOptLst.Options, pUcList_ItemListName = Lang.wOperation });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 6, pText_Text = Lang.wLogDesc, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 7, pText_Text = Lang.wUpdBy, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.YesNoOptLst.Options_All, pUcList_ItemListName = Lang.txtIsForeginGrp });
                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcList1VM.ShowType = UcListShowType.ComboBox;
                    _spvm.UcList2VM.ShowType = UcListShowType.ComboBox;
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcAgentCodeVM.IncludeTerminate = "I";//Task #21423 資料日誌查詢不能檢查不活躍戶口 (OP#3301)
                    _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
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

        private ObservableCollection<GetEnquiryTranLogResult> _EnquiryTranLogResult;
        public ObservableCollection<GetEnquiryTranLogResult> EnquiryTranLogResult {
            get { return _EnquiryTranLogResult; }
            set { Set(() => EnquiryTranLogResult, ref _EnquiryTranLogResult, value); }
        }

        //detail button
        private ICommand _PopDetail;

        public ICommand PopDetail {
            get {
                if (_PopDetail == null) {
                    _PopDetail = new RelayCommand<GetEnquiryTranLogResult>((param) => OnShowDetail(param.RowID));
                }
                return _PopDetail;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRANLOGENQUIRY;
            ModuleTitle = "TranlogEnquiry";
            TitleName = Lang.typeTRANLOGENQUIRY_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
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
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }



        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetEnquiryTranLogResult>(pListView);
        //}

        public override void Run_ListViewExportAllCommand(object pListView) {
            if (pListView is ListView) {
                ExportAll(pListView as ListView);
            }
        }
        #endregion

        #region private function

        private GetEnquiryTranLogRt GetCurrentEnquiryTranLogRt() {
            GetEnquiryTranLogRt pRt = new GetEnquiryTranLogRt();
            pRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
            pRt.pCompNo = _spvm.UcCompanyVM.wCompNo;
            pRt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
            pRt.pLineGrp = LoginInfo.wLineGrp;//2017-4-28 R#30577 加上wLineGrp處理
            pRt.pDataCode = _spvm.UcList1VM.SelectedItem.Key;
            pRt.pOperation = Convert.ToInt16(_spvm.UcList2VM.SelectedItem.Key);
            pRt.pLogDesc = _spvm.wText1;
            pRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
            pRt.pUpdBy = _spvm.wText2;
            pRt.pFromDate = _spvm.UcDateTimePeriodVM.wFmDate;
            pRt.pToDate = _spvm.UcDateTimePeriodVM.wToDate;
            pRt.pIsForeignGrp = _spvm.UcList3VM.SelectedItem.Key;
            pRt.bPageNum = UcPagerVM.PageNum;
            pRt.bPageSize = UcPagerVM.PageSize;
            //pRt.pCompNo = null;
            pRt.bSort = null;

            return pRt;
        }
        private async void LoadData() {
            try {
                IsBusy = true;
                GetEnquiryTranLogRt _rt = GetCurrentEnquiryTranLogRt();
                GetEnquiryTranLogRp _rp = new GetEnquiryTranLogRp();
                _rp = await _repository.GetEnquiryTranLog(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        EnquiryTranLogResult = new ObservableCollection<GetEnquiryTranLogResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = EnquiryTranLogResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (EnquiryTranLogResult != null) {
                            EnquiryTranLogResult.Clear();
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


        private async void ExportAll(ListView pListView) {
            try {
                IsBusy = true;
                GetEnquiryTranLogRt _rt = GetCurrentEnquiryTranLogRt();
                _rt.bPageNum = 1;
                _rt.bPageSize = 9999999;
                GetEnquiryTranLogRp _rp = new GetEnquiryTranLogRp();
                _rp = await _repository.GetEnquiryTranLog(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        List<GetEnquiryTranLogResult> _lst = _rp.wLst.ToList();
                        _lst.ForEach(s => s.wLogDesc = (s.wLogDesc ?? string.Empty).Trim());
                        Share.Helper.Report.ExportToExcel.ExportFromListView<object>(pListView as ListView, _lst);

                    } else {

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
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            _spvm.UcDateTimePeriodVM.wFmDate = LoginInfo.wDateStartTime;
            _spvm.UcDateTimePeriodVM.wToDate = (DateTime.UtcNow.AddHours(8) > LoginInfo.wDateEndTime) ? DateTime.UtcNow.AddHours(8) : LoginInfo.wDateEndTime;
        }

        private async void OnShowDetail(long tranLogRid) {
            List<GetTranLogDetailResult> _tranLogDetailList = new List<GetTranLogDetailResult>();
            IsBusy = true;
            try {
                GetTranLogDetailRt _rt = new GetTranLogDetailRt() {
                    pTranLogRowID = tranLogRid
                };

                GetTranLogDetailRp _a = await _repository.GetTranLogDetail(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    _tranLogDetailList = _a.wLst.ToList();
                    CreatePopup(typeof(View.Popup.PopupTranLogDtlView), ViewModelCode.AGENTLOGCHANGEDTL, new ModelBase() { bData = _tranLogDetailList.OrderBy(q => q.RowID).ToList() }, true);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
