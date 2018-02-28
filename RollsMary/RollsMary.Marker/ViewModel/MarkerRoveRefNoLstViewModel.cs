using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    public class MarkerRoveRefNoLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MarkerLstViewModel>(TypeKey);
        }

        private IMarkerRepository _repository;

        private GetIOUTranForRoveRefNoResult __IOUTranSetDef;

        private List<IOUTranRoveRefNoEx> __oldRecordLst = new List<IOUTranRoveRefNoEx>();

        private Regex __reg = new Regex("^[0-9]+$");

        List<IOUTranRoveRefNoEx> __tempSaveRecord = new List<IOUTranRoveRefNoEx>();
        public MarkerRoveRefNoLstViewModel(IMarkerRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MARKERROVEREFNOLST;
            TitleName = Lang.typeMARKERROVEREFNOLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        #region Commands
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {
            //Check Any Edit Exist
            if (IOUTranForRoveRefNoLst != null && IOUTranForRoveRefNoLst.Count > 0) {

                foreach (var item in IOUTranForRoveRefNoLst) {
                    if (__tempSaveRecord.Where(e => e.RowID == item.RowID).Any()) {
                        var old = __tempSaveRecord.Where(e => e.RowID == item.RowID).FirstOrDefault();
                        __tempSaveRecord.Remove(old);
                    }
                    if (item.wIsModify == "Y") {
                        __tempSaveRecord.Add(item.CastWithPropertyNames<IOUTranRoveRefNoEx>());
                    }
                }
            }

            if (__tempSaveRecord != null && __tempSaveRecord.Count > 0) {
                foreach (var item in __tempSaveRecord) {
                    string _manualNo = item.wRoveRefNo.Contains("-") ? item.wRoveRefNo.Split('-')[1] : item.wRoveRefNo;

                    if (!string.IsNullOrEmpty(_manualNo)) {
                        if (!__reg.IsMatch(_manualNo)) {
                            ShowMessage(DialogType.Caution, String.Format("{0}{1}", Lang.txtRoveRefNo, Lang.txtAccecptNumericOnly));
                            return false;
                        }
                    }
                }
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoNoChange);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_ExportCommand() {
            ExcelReport();
            base.Run_ExportCommand();
        }

        public ICommand _RoveRefNoChange;
        public ICommand RoveRefNoChange {
            get {
                if (_RoveRefNoChange == null) {
                    _RoveRefNoChange = new RelayCommand<object>(RoveRefNo_TextChanged);
                }
                return _RoveRefNoChange;
            }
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
                    //戶口號碼  OP#15762 巨額交易報告書編號管理加過濾器篩選(Branch: GZ-LittleTasks) 20180122
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //借款人   OP#15762 巨額交易報告書編號管理加過濾器篩選(Branch: GZ-LittleTasks) 20180122
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 2, pText_Text = Lang.wBorrower, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //日期， 地區，公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowLocation = true, pCompIsShowCurrCode = true });
                    //單號碼
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 5, pText_Text = Lang.wRefNo, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowCurrCode = false;
                    _spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowDropDownComp = true;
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

        private ObservableCollection<GetIOUTranForRoveRefNoResult> _IOUTranForRoveRefNoLst;
        public ObservableCollection<GetIOUTranForRoveRefNoResult> IOUTranForRoveRefNoLst {
            get { return _IOUTranForRoveRefNoLst; }
            set { Set(() => IOUTranForRoveRefNoLst, ref _IOUTranForRoveRefNoLst, value); }
        }
        #endregion

        #region Function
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

        private async void LoadData() {
            try {
                IsBusy = true;
                //Check Any Edit Exist
                if (IOUTranForRoveRefNoLst != null && IOUTranForRoveRefNoLst.Count > 0) {

                    foreach (var item in IOUTranForRoveRefNoLst) {
                        if (__tempSaveRecord.Where(e => e.RowID == item.RowID).Any()) {
                            var old = __tempSaveRecord.Where(e => e.RowID == item.RowID).FirstOrDefault();
                            __tempSaveRecord.Remove(old);
                        }
                        if (item.wIsModify == "Y") {
                            __tempSaveRecord.Add(item.CastWithPropertyNames<IOUTranRoveRefNoEx>());
                        }
                    }
                }

                GetIOUTranForRoveRefNoRt _rt = new GetIOUTranForRoveRefNoRt {
                    pCurDateFrom = SearchPanelVM.UcDateTimePeriodVM.wFmDate,
                    pCurDateTo = SearchPanelVM.UcDateTimePeriodVM.wToDate,
                    pCompNo = SearchPanelVM.UcCompanyVM.wCompNo,
                    pRefNo = SearchPanelVM.wText1,
                    pCompLocation = SearchPanelVM.UcCompanyVM.wLocation,
                    pCompLocationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation != null ? SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp : string.Empty,
                    pCageCodeIn = SearchPanelVM.UcCompanyVM.wCageCodeIn,
                    pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                    pBorrower = SearchPanelVM.wText2,

                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bSort = _UcPagerVM.SortParam
                };

                GetIOUTranForRoveRefNoRp _c = await _repository.GetIOUTranForRoveRefNo(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {

                        __oldRecordLst.Clear();
                        __oldRecordLst = _c.wLst.Select(o =>
                                            new IOUTranRoveRefNoEx {
                                                RowID = o.RowID,
                                                wRoveRefNo = o.wRoveRefNo
                                            }).ToList();

                        foreach (GetIOUTranForRoveRefNoResult d in _c.wLst) {
                            if (__tempSaveRecord != null && __tempSaveRecord.Any(t => t.RowID == d.RowID)) {
                                string _savedRoveRefNo = __tempSaveRecord.Where(t => t.RowID == d.RowID).Select(t => t.wRoveRefNo).FirstOrDefault();

                                d.wRoveRefNo_ManualNo = _savedRoveRefNo.Contains("-") ? _savedRoveRefNo.Split('-')[1] : _savedRoveRefNo;
                                d.wIsModify = "Y";
                            } else if (!string.IsNullOrEmpty(d.wRoveRefNo))
                                d.wRoveRefNo_ManualNo = d.wRoveRefNo.Contains("-") ? d.wRoveRefNo.Split('-')[1] : d.wRoveRefNo;
                        }
                        IOUTranForRoveRefNoLst = new ObservableCollection<GetIOUTranForRoveRefNoResult>(_c.wLst);
                        _UcPagerVM.RecordCount = IOUTranForRoveRefNoLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (IOUTranForRoveRefNoLst != null) {
                            IOUTranForRoveRefNoLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }

        }

        private void RoveRefNo_TextChanged(object pData) {
            __IOUTranSetDef = pData as GetIOUTranForRoveRefNoResult;
            if (__IOUTranSetDef != null) {
                __IOUTranSetDef.wRoveRefNo = __IOUTranSetDef.wRoveRefNo_Prefix + __IOUTranSetDef.wRoveRefNo_ManualNo;
                __IOUTranSetDef.wIsModify = __oldRecordLst.Where(o => o.RowID == __IOUTranSetDef.RowID).FirstOrDefault().wRoveRefNo == __IOUTranSetDef.wRoveRefNo ? "N" : "Y";
            }
        }

        private async void SaveData() {
            bool _saveSuccess = false;
            try {
                IsBusy = true;

                if (IOUTranForRoveRefNoLst != null && IOUTranForRoveRefNoLst.Count > 0) {
                    foreach (var item in IOUTranForRoveRefNoLst) {
                        if (__tempSaveRecord.Where(e => e.RowID == item.RowID).Any()) {
                            var old = __tempSaveRecord.Where(e => e.RowID == item.RowID).FirstOrDefault();
                            __tempSaveRecord.Remove(old);
                        }
                        if (item.wIsModify == "Y") {
                            __tempSaveRecord.Add(item.CastWithPropertyNames<IOUTranRoveRefNoEx>());
                        }
                    }
                }

                if (__tempSaveRecord.Count > 0) {
                    SetIOUTranRoveRefNoRt _rt = new SetIOUTranRoveRefNoRt() {
                        pData = __tempSaveRecord.ToArray(),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pUpdBy = base.UpdateUserRid ?? 0
                    };

                    SetIOUTranRoveRefNoRp _rtn = await _repository.SetIOUTranRoveRefNo(_rt);
                    if (_rtn.msg == "OK") {
                        _saveSuccess = true;
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        LoadData();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                    }
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                if (_saveSuccess) {
                    __tempSaveRecord.Clear();
                    IOUTranForRoveRefNoLst.Clear();
                    LoadData();
                } else {
                    IsBusy = false;
                }
            }
        }

        private void ExcelReport() {

            string _fmDateStr = (_spvm.UcDateTimePeriodVM.wFmDate != null) ? _spvm.UcDateTimePeriodVM.wFmDate.Value.ToString(ConstantString.STR_DATETIME_LONG) : string.Empty;
            string _toDateStr = (_spvm.UcDateTimePeriodVM.wToDate != null) ? _spvm.UcDateTimePeriodVM.wToDate.Value.ToString(ConstantString.STR_DATETIME_LONG) : string.Empty;

            string strExtend = string.Format("pReport={0}&pCurDateFrom={1}&pCurDateTo={2}"
                                           + "&pCompNo={3}&pRefNo={4}"
                                           + "&pCompLocation={5}&pCompLocationGrp={6}&pCageCodeIn={7}&pCompMainNo={8}&pAgentCodeIn={9}&pBorrower={10}"
                                           , "RRPTGAMBLINGIOU", _fmDateStr, _toDateStr, SearchPanelVM.UcCompanyVM.wCompNo
                                           , SearchPanelVM.wText1, SearchPanelVM.UcCompanyVM.wLocation, SearchPanelVM.UcCompanyVM.SelectedLocation != null ? SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp : string.Empty
                                           , SearchPanelVM.UcCompanyVM.wCageCodeIn, LoginInfo.wCompMainNo, SearchPanelVM.UcAgentCodeVM.wAgentCodeIn, SearchPanelVM.wText2);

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
