
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Enquiry.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.Enquiry.ViewModel {
    /// <summary>
    /// 電話查詢記錄
    /// </summary>
    public class CiscoActionHisEnquiryViewModel : RollsMary.Base.ViewModel.ViewModelBase {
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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CiscoActionHisEnquiryViewModel>(TypeKey);
        }

        #region private properties
        private IEnquiryRepository _repository;
        #endregion private properties

        #region Constructor
        public CiscoActionHisEnquiryViewModel(IEnquiryRepository pRepository) {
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
                    //戶口，時間段,電話,狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 1, pText_Text = "GUID", pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 3,
                        pVisibility = true,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 4, pText_Text = Lang.wComp, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowCurrCode = false });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 4, pText_Text = Lang.wTel, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 5, pText_Text = Lang.wTelExt_In, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.CiscoActionStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SuccessFailLst.OptionsAll, pUcList_ItemListName = Lang.wIs_Success });

                    _spvm.UcDateTimePeriodVM.IsShowDateShift = _spvm.UcDateTimePeriodVM.IsShowTime = false;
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

        private ObservableCollection<GetCiscoActionHistory_EnquiryResult> _CiscoActionHistoryResult;
        public ObservableCollection<GetCiscoActionHistory_EnquiryResult> CiscoActionHistoryResult {
            get { return _CiscoActionHistoryResult; }
            set { Set(() => CiscoActionHistoryResult, ref _CiscoActionHistoryResult, value); }
        }
        #endregion

        #region public function

        private ICommand _PopDetailCommand;

        public ICommand PopDetailCommand {
            get {
                if (_PopDetailCommand == null) {
                    _PopDetailCommand = new RelayCommand<object>((param) => OnPopDetailCommand(param));
                }
                return _PopDetailCommand;
            }
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CISCOACTIONHISENQUIRY;
            ModuleTitle = "CiscoActionHisEnquiry";
            TitleName = Lang.typeCISCOACTIONHISENQUIRY_Core;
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
            _UcPagerVM.PageSize = 100;
            base.Run_SearchCommand();
        }




        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCiscoActionHistory_EnquiryResult>(pListView);
        //}

        public override void Run_ListViewExportAllCommand(object pListView) {
            if (pListView is ListView) {
                ExportAll(pListView as ListView);
            }
        }
        #endregion

        #region private function

        private GetCiscoActionHistory_EnquiryRt GetCurrentEnquiryTranLogRt() {
            GetCiscoActionHistory_EnquiryRt pRt = new GetCiscoActionHistory_EnquiryRt();
            pRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
            pRt.pTelNo = _spvm.wText1;
            pRt.pType = _spvm.UcList1VM.SelectedItem.Key;
            pRt.pLineGrp = LoginInfo.wLineGrp; //20170511 R#30577 加上wLineGrp處理
            pRt.pDateFrom = _spvm.UcDateTimePeriodVM.wFmDate;
            pRt.pDateTo = _spvm.UcDateTimePeriodVM.wToDate;
            pRt.bPageNum = UcPagerVM.PageNum;
            pRt.bPageSize = UcPagerVM.PageSize;
            pRt.bSort = null;
            pRt.pGuid = _spvm.wText2;
            pRt.pIsSuccess = _spvm.UcList2VM.SelectedItem.Key;
            pRt.pTelExt_In = _spvm.wText3;
            //pRt.pCompNo = _spvm.UcCompanyVM.wCompNo;

            return pRt;
        }
        private async void LoadData() {
            try {
                IsBusy = true;
                GetCiscoActionHistory_EnquiryRt _rt = GetCurrentEnquiryTranLogRt();
                GetCiscoActionHistory_EnquiryRp _rp = new GetCiscoActionHistory_EnquiryRp();
                _rp = await _repository.GetCiscoActionHistory_EnquiryAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        CiscoActionHistoryResult = new ObservableCollection<GetCiscoActionHistory_EnquiryResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = CiscoActionHistoryResult.Select(s => s.record_count).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (CiscoActionHistoryResult != null) {
                            CiscoActionHistoryResult.Clear();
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
                GetCiscoActionHistory_EnquiryRt _rt = GetCurrentEnquiryTranLogRt();
                _rt.bPageNum = 1;
                _rt.bPageSize = 9999999;
                GetCiscoActionHistory_EnquiryRp _rp = new GetCiscoActionHistory_EnquiryRp();
                _rp = await _repository.GetCiscoActionHistory_EnquiryAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        List<GetCiscoActionHistory_EnquiryResult> _lst = _rp.wLst.ToList();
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
            _spvm.UcDateTimePeriodVM.wFmDate = LoginInfo.wDateStartTime;
            _spvm.UcDateTimePeriodVM.wToDate = (DateTime.UtcNow.AddHours(8) > LoginInfo.wDateEndTime) ? DateTime.UtcNow.AddHours(8) : LoginInfo.wDateEndTime;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pFunctionCd == ViewModelCode.CISCOACTIONHISENQUIRY) {
                // PopDetail(pParam.bData);
                CreatePopup(typeof(CiscoActionHisEnquiryDtlView).Module.Name, typeof(CiscoActionHisEnquiryDtlView).FullName, "", pParam, true, pParam.bActionType);
            }
        }

        public void OnPopDetailCommand(object pRecord) {

            Check_ActionCodeProcess("DETAIL", new ModelBase() { bFunctionCd = ViewModelCode.CISCOACTIONHISENQUIRY, bData = pRecord });

        }


        private async void PopDetail(object pRecord) {
            string _Guid = ((GetCiscoActionHistory_EnquiryResult)pRecord).wRequest_Guid;
            //_Guid = "26366ecc-0475-45c0-b8a7-c1e828225524";
            var _GridView = new GridView();

            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.wDate, DisplayMemberBinding = new Binding("wDate") };
            GridViewColumn _Col_wAgentCodeIn_Display = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtAgent, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wTel = new GridViewColumn { Header = Lang.wTel, DisplayMemberBinding = new Binding("wTelNo") };
            GridViewColumn _Col_wStatus = new GridViewColumn { Header = Lang.wStatus, DisplayMemberBinding = new Binding("wStatus") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CiscoActionStatusLst.Options } };
            GridViewColumn _Col_wTelExt_In = new GridViewColumn { Header = Lang.wTelExt_In, DisplayMemberBinding = new Binding("wTelExt_In") };
            GridViewColumn _Col_wHasIVR = new GridViewColumn { Header = "IVR", CellTemplate = Application.Current.FindResource("Template_wHasIVR") as DataTemplate };
            GridViewColumn _Col_wIVRResult = new GridViewColumn { Header = Lang.wIs_Success, DisplayMemberBinding = new Binding("wIVRResult") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.SuccessFailLst.Options } };
            GridViewColumn _Col_wDurationTime = new GridViewColumn { Header = Lang.wDurationTime, DisplayMemberBinding = new Binding("wDurationTime") };
            GridViewColumn _Col_wStatusCode = new GridViewColumn { Header = Lang.wStatusCode, DisplayMemberBinding = new Binding("wStatusCode") };
            GridViewColumn _Col_wStatusCodeDesc = new GridViewColumn { Header = Lang.wStatusCodeDesc, DisplayMemberBinding = new Binding("wStatusCodeDesc") };


            _GridView.Columns.Add(_Col_wDate);
            _GridView.Columns.Add(_Col_wAgentCodeIn_Display);
            _GridView.Columns.Add(_Col_wAgentCName);
            _GridView.Columns.Add(_Col_wTel);
            _GridView.Columns.Add(_Col_wStatus);
            _GridView.Columns.Add(_Col_wTelExt_In);
            _GridView.Columns.Add(_Col_wHasIVR);
            _GridView.Columns.Add(_Col_wIVRResult);
            _GridView.Columns.Add(_Col_wDurationTime);
            _GridView.Columns.Add(_Col_wStatusCode);
            _GridView.Columns.Add(_Col_wStatusCodeDesc);

            if (new string[] { "Administrator", "IT NETWORK TEAM" }.Contains(LoginInfo.wRoleCd)) {
                GridViewColumn _Col_wDTMFInput = new GridViewColumn { Header = Lang.wDTMFInput, DisplayMemberBinding = new Binding("wDTMFInput") };
                _GridView.Columns.Add(_Col_wDTMFInput);
            }


            GetCiscoActionHistoryDtl_EnquiryRp _GetCiscoActionHistoryDtl_EnquiryRp =
                        await _repository.GetCiscoActionHistoryDtl_EnquiryAsync(new GetCiscoActionHistoryDtl_EnquiryRt() {
                            pGuid = _Guid
                        });

            if (_GetCiscoActionHistoryDtl_EnquiryRp.wRecordCount > 0) {
                CreatePopup_List(new PopupListModel() {
                    pView = _GridView,
                    pDataSet = new List<object>(_GetCiscoActionHistoryDtl_EnquiryRp.wLst),
                    pTitle = "GUID: " + _Guid
                });
            }

        }

        #endregion
    }
}
