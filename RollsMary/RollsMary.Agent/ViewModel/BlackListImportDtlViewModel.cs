
using GalaSoft.MvvmLight.Command;
using GemBox.Spreadsheet;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Forms;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class BlackListImportDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_UcPagerVM1 != null) {
                _UcPagerVM1.PropertyChanged -= _UcPagerVM1_PropertyChanged;
                _UcPagerVM1.Cleanup();
            }
            if (_spvm != null) {
                _spvm.PropertyChanged -= _spvm_PropertyChanged;
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BlackListImportDtlViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();

        #region "Command"

        private ICommand _ImportCommand;

        public ICommand ImportCommand {
            get {
                if (_ImportCommand == null) {
                    _ImportCommand = new RelayCommand(OnImportCommand);
                }
                return _ImportCommand;
            }
        }

        private ICommand _ExportSampleCommand;

        public ICommand ExportSampleCommand {
            get {
                if (_ExportSampleCommand == null) {
                    _ExportSampleCommand = new RelayCommand(OnExcelReport);
                }
                return _ExportSampleCommand;
            }
        }

        private ICommand _ClearFilterCommand;

        public ICommand ClearFilterCommand {
            get {
                if (_ClearFilterCommand == null) {
                    _ClearFilterCommand = new RelayCommand(OnClearFilter);
                }
                return _ClearFilterCommand;
            }
        }

        #endregion

        #region "getters and setters"
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtBlackListName });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtIDNo });
                    //2021-06-07 kim
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.BlackListTypeOptionLst.Options, pUcList_ItemListName = Lang.global_txtBlackListType });
                    _spvm.PropertyChanged += _spvm_PropertyChanged;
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

        private UcPagerViewModel _UcPagerVM1;

        public UcPagerViewModel UcPagerVM1 {
            get {
                if (_UcPagerVM1 == null) {
                    _UcPagerVM1 = new UcPagerViewModel();
                    _UcPagerVM1.PropertyChanged += _UcPagerVM1_PropertyChanged;
                }
                return _UcPagerVM1;
            }
        }

        private ObservableCollection<GetBlackListImportDtlResult> _GetBlackListImportDtl;

        public ObservableCollection<GetBlackListImportDtlResult> GetBlackListImportDtl {
            get {
                return _GetBlackListImportDtl;
            }
            set {
                Set(() => GetBlackListImportDtl, ref _GetBlackListImportDtl, value);
            }
        }

        private DataList<GetBlackListImportDtlResult> _GetBlackListImportDtlLst_ALL;
        public DataList<GetBlackListImportDtlResult> GetBlackListImportDtlLst_ALL {
            get {
                return _GetBlackListImportDtlLst_ALL;
            }
            set {
                Set(() => GetBlackListImportDtlLst_ALL, ref _GetBlackListImportDtlLst_ALL, value);
                if (_GetBlackListImportDtlLst_ALL != null && _GetBlackListImportDtlLst_ALL.Count > 0) {
                    GetBlackListImportDatalLst_ALL = new DataList<GetBlackListImportDtlResult>(_GetBlackListImportDtlLst_ALL.Where(s => s.ImportType == "IMPORT").ToList());
                    GetBlackListClearDatalLst_ALL = new DataList<GetBlackListImportDtlResult>(_GetBlackListImportDtlLst_ALL.Where(s => s.ImportType == "CLEAR").ToList());
                    GetBlackListImportDataPageList = GetBlackListImportDatalLst_ALL;
                    GetBlackListClearDataPageList = GetBlackListClearDatalLst_ALL;
                }
            }
        }

        private DataList<GetBlackListImportDtlResult> _GetBlackListImportDataLst_ALL;
        public DataList<GetBlackListImportDtlResult> GetBlackListImportDatalLst_ALL {
            get {
                return _GetBlackListImportDataLst_ALL;
            }
            set {
                Set(() => GetBlackListImportDatalLst_ALL, ref _GetBlackListImportDataLst_ALL, value);
            }
        }
        private DataList<GetBlackListImportDtlResult> _GetBlackListClearDataLst_ALL;
        public DataList<GetBlackListImportDtlResult> GetBlackListClearDatalLst_ALL {
            get {
                return _GetBlackListClearDataLst_ALL;
            }
            set {
                Set(() => GetBlackListClearDatalLst_ALL, ref _GetBlackListClearDataLst_ALL, value);
            }
        }

        private DataList<GetBlackListImportDtlResult> _GetBlackListImportDataPagList;

        public DataList<GetBlackListImportDtlResult> GetBlackListImportDataPageList {
            get {
                return _GetBlackListImportDataPagList;
            }
            set {
                Set(() => GetBlackListImportDataPageList, ref _GetBlackListImportDataPagList, value);
            }
        }

        private DataList<GetBlackListImportDtlResult> _GetBlackListClearDataPageList;

        public DataList<GetBlackListImportDtlResult> GetBlackListClearDataPageList {
            get {
                return _GetBlackListClearDataPageList;
            }
            set {
                Set(() => GetBlackListClearDataPageList, ref _GetBlackListClearDataPageList, value);
            }
        }

        private DataList<GetBlackListImportDtlResult> _GetBlackListImportDataPagePvList;

        public DataList<GetBlackListImportDtlResult> GetBlackListImportDataPagePvList {
            get {
                return _GetBlackListImportDataPagePvList;
            }
            set {
                Set(() => GetBlackListImportDataPagePvList, ref _GetBlackListImportDataPagePvList, value);
            }
        }

        private DataList<GetBlackListImportDtlResult> _GetBlackListClearDataPagePvList;

        public DataList<GetBlackListImportDtlResult> GetBlackListClearDataPagePvList {
            get {
                return _GetBlackListClearDataPagePvList;
            }
            set {
                Set(() => GetBlackListClearDataPagePvList, ref _GetBlackListClearDataPagePvList, value);
            }
        }

        private List<BlackListImportDataModel> _BlackListImportDataList;

        public List<BlackListImportDataModel> BlackListImportDataList {
            get {
                return _BlackListImportDataList;
            }
            set {
                Set(() => BlackListImportDataList, ref _BlackListImportDataList, value);
            }
        }
        private string _CurrBatchNo;
        public string CurrBatchNo {
            get { return _CurrBatchNo; }
            set { Set(() => CurrBatchNo, ref _CurrBatchNo, value); }
        }

        private Visibility _VisFunctionKey;
        public Visibility VisFunctionKey {
            get { return _VisFunctionKey; }
            set { Set(() => VisFunctionKey, ref _VisFunctionKey, value); }
        }


        private string _BlackListTotalImportData = "";
        public string BlackListTotalImportData {
            get { return _BlackListTotalImportData; }
            set { Set(() => BlackListTotalImportData, ref _BlackListTotalImportData, value); }
        }


        private string _BlackListTotalClearData = "";
        public string BlackListTotalClearData {
            get { return _BlackListTotalClearData; }
            set { Set(() => BlackListTotalClearData, ref _BlackListTotalClearData, value); }
        }

        #endregion "getters and setters"


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BLACKLISTIMPORTDTL;
            ModuleTitle = Lang.typeBLACKLISTIMPORTDTL_Core;
            TitleName = Lang.typeBLACKLISTIMPORTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                if (ParamIn.bActionType == ActionType.EDIT) {
                    GetBlackListImportListResult _rts = new GetBlackListImportListResult();
                    _rts = (GetBlackListImportListResult)ParamIn.bData;
                    CurrBatchNo = _rts.BatchNo;

                    this.Set_CommandEnable(CommandLst.SaveCommand, false);
                    VisFunctionKey = Visibility.Collapsed;
                    LoadBlackListImportDtl();
                }
            } else {
                this.Set_CommandEnable(CommandLst.SaveCommand, true);
            }
            base.Preload();
        }


        public override void Run_SaveCommand() {
            SaveBlackListImport();
            base.Run_SaveCommand();
            base.Run_CloseCommand();
        }

        private void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wText1":
                case "wText2":
                    FilterPageList();
                    break;
                default:
                    break;
            }
        }

        private async void SaveBlackListImport() {
            List<BlackListImportDataModel> _List = new List<BlackListImportDataModel>();
            if (BlackListImportDataList == null) {
                ShowMessage(DialogType.Error, Lang.txtMsgNoRecord + "\n");

            } else {
                try {
                    IsBusy = true;
                    _List = BlackListImportDataList;
                    DateTime? _maxClearDateTime = null;
                    if (GetBlackListClearDataPageList != null) {
                        if (GetBlackListClearDataPageList.Count > 0) 
                            _maxClearDateTime = GetBlackListClearDataPageList.Max(s => s.CrtTimestamp);
                    }
                    int _totalClearData = GetBlackListImportDatalLst_ALL.Select(s=>s.TotalClearData).FirstOrDefault() ?? 0;
                    // GetBlackListImportDatalLst_ALL.ToList().ForEach(q => _List.Add(q.CastWithPropertyNames<BlackListImportDataModel>()));
                    SetBlackListImportRt _rt = new SetBlackListImportRt() { pIsPreview = false, 
                                                                 pClearDataMaxDateTime = _maxClearDateTime,
                                                                 pTotalClearData = _totalClearData,
                                                                pUpdBy = base.UpdateUserRid ?? 0,
                                                                bMainCompNo = LoginInfo.wCompNo, pBlackListImportData = _List.ToArray() };
                    SetBlackListImportRp _rp = await _repository.SetBlackListImport(_rt);
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Confirm, Lang.Msg_SaveSuccess);
                        this.Set_CommandEnable(CommandLst.SaveCommand, false);
                        VisFunctionKey = Visibility.Collapsed;
                        if (_rp.wLst.Count() > 0) {
                            CurrBatchNo = _rp.wLst.FirstOrDefault().BatchNo;
                        }
                        LoadBlackListImportDtl();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                } catch (Exception _ex) {

                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        private async void LoadBlackListImportDtl() {
            try {
                IsBusy = true;
                GetBlackListImportDtlRt pRt = new GetBlackListImportDtlRt();
                pRt.pBatchNo = CurrBatchNo;
                pRt.pBlackListName = _spvm.wText1;
                pRt.pIDNo = _spvm.wText2;
                pRt.bPageNum = 1;
                pRt.bPageSize = 999999;
                GetBlackListImportDtlRp _rp = await _repository.GetBlackListImportDtl(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetBlackListImportDtlLst_ALL = new DataList<GetBlackListImportDtlResult>(_rp.wLst);
                        BlackListTotalImportData = Lang.txtTotalImportData + _rp.wLst.FirstOrDefault().TotalImportData;
                        BlackListTotalClearData = Lang.txtTotalClearData + _rp.wLst.FirstOrDefault().TotalClearData;
                    } else {
                        if (GetBlackListImportDtlLst_ALL != null) {
                            GetBlackListImportDtlLst_ALL.Clear();

                            BlackListTotalImportData = Lang.txtTotalImportData + 0;
                            BlackListTotalClearData = Lang.txtTotalClearData + 0;
                        }
                    }
                    //GetBlackListImportDataPageList = GetBlackListImportDatalLst_ALL;
                    //GetBlackListClearDataPageList = GetBlackListImportDatalLst_ALL;

                    ResetIndexOfPageList(GetBlackListImportDataPageList, UcPagerVM, true);
                    ResetIndexOfPageList(GetBlackListClearDataPageList, UcPagerVM1, true);
                    LoadPagerFilterAndSetPageNum(GetBlackListImportDataPageList, UcPagerVM, true);
                    LoadPagerFilterAndSetPageNum(GetBlackListClearDataPageList, UcPagerVM1, true);

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void LoadPagerFilterAndSetPageNum(DataList<GetBlackListImportDtlResult> pList, UcPagerViewModel UcPager, bool pIsNeedResetPageNum = false) {
            UcPager.RecordCount = (pList == null) ? 0 : pList.Count();
            if (pIsNeedResetPageNum == true) {
                UcPager.PageNum = 1;
            }

            LoadPagerFilter(UcPager);
        }

        private void ResetIndexOfPageList(DataList<GetBlackListImportDtlResult> pList, UcPagerViewModel UcPager, bool pIsNeedResetPageNum = false) {
            int _index = 0;
            if (pList != null && pList.Count > 0) {
                foreach (GetBlackListImportDtlResult item in pList) {
                    item.wIndex_z = _index;
                    _index = _index + 1;
                }
            }

            LoadPagerFilterAndSetPageNum(pList, UcPager, pIsNeedResetPageNum);

        }
        private void LoadPagerFilter(UcPagerViewModel UcPager) {
            int _startIndex = (UcPager.PageNum - 1) * UcPager.PageSize;
            int _endIndex = (UcPager.PageNum) * UcPager.PageSize - 1;
            if (UcPager == UcPagerVM) {
                if (GetBlackListImportDataPageList != null)
                GetBlackListImportDataPagePvList = new DataList<GetBlackListImportDtlResult>(GetBlackListImportDataPageList.Where(s => s.wIndex_z >= _startIndex && s.wIndex_z <= _endIndex));
            } else {
                if (GetBlackListClearDataPageList != null)
                    GetBlackListClearDataPagePvList = new DataList<GetBlackListImportDtlResult>(GetBlackListClearDataPageList.Where(s => s.wIndex_z >= _startIndex && s.wIndex_z <= _endIndex));
            }
        }

        private async void OnImportCommand() {

            //2021-06-07 kim
            if (GetBlackListImportDataPageList != null) 
                GetBlackListImportDataPageList.Clear();

            if (GetBlackListClearDataPageList != null) 
                GetBlackListClearDataPageList.Clear();

            ResetIndexOfPageList(GetBlackListImportDataPageList, UcPagerVM, true);
            ResetIndexOfPageList(GetBlackListClearDataPageList, UcPagerVM1, true);
            LoadPagerFilterAndSetPageNum(GetBlackListImportDataPageList, UcPagerVM, true);
            LoadPagerFilterAndSetPageNum(GetBlackListClearDataPageList, UcPagerVM1, true);

            bool IsVaild = true;
            List<BlackListImportDataModel> lst = new List<BlackListImportDataModel>();
            OpenFileDialog openFileDialog1 = new OpenFileDialog();
            openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
            DialogResult result = openFileDialog1.ShowDialog();
            if (result == DialogResult.OK) {
                string file = openFileDialog1.FileName;
                try {
                    IsBusy = true;
                     lst = await Task.Run(() => {
                        List<BlackListImportDataModel> impLst = new List<BlackListImportDataModel>();
                        SpreadsheetInfo.SetLicense("E43Z-JVGL-CTRJ-1YHT");
                        var __excel = ExcelFile.Load(file);
                        ExcelWorksheet _ws = __excel.Worksheets[0];

                         for (int i = 2; i < 99999; i++) {
                             if (_ws.Cells["A" + i.ToString()].Value == null && _ws.Cells["C" + i.ToString()].Value == null && _ws.Cells["D" + i.ToString()].Value == null && _ws.Cells["G" + i.ToString()].Value == null) {
                                 break;
                             }
                             BlackListImportDataModel item = new BlackListImportDataModel();
                             item.BlackListTypeName = _ws.Cells["A" + i.ToString()].Value == null ? "" : _ws.Cells["A" + i.ToString()].Value.ToString();

                             //2021-06-07 kim
                             if (item.BlackListTypeName == Lang.IsCompBlackList)
                                    item.BlackListCompName = _ws.Cells["B" + i.ToString()].Value == null ? "" : _ws.Cells["B" + i.ToString()].Value.ToString();
                             else
                                    item.BlackListCompName = "";

                             item.BlackListName = _ws.Cells["C" + i.ToString()].Value == null ? "" : _ws.Cells["C" + i.ToString()].Value.ToString();
                             item.BlackListTransliterate = _ws.Cells["D" + i.ToString()].Value == null ? "" : _ws.Cells["D" + i.ToString()].Value.ToString();
                             try {
                                 if (_ws.Cells["E" + i.ToString()].Value != null && _ws.Cells["E" + i.ToString()].Value.ToString() != "N/A" && _ws.Cells["E" + i.ToString()].Value.ToString().Trim() != "") {
                                     item.BirthDateStr = DateTime.Parse(_ws.Cells["E" + i.ToString()].Value.ToString()).ToShortDateString();
                                 } else {
                                     item.BirthDateStr = "";
                                 }
                             } catch {

                                 item.BirthDateStr = _ws.Cells["E" + i.ToString()].Value == null ? "" : _ws.Cells["E" + i.ToString()].Value.ToString();
                             }

                             item.IDTypeName = _ws.Cells["F" + i.ToString()].Value == null ? "" : _ws.Cells["F" + i.ToString()].Value.ToString();
                             item.IDNo = _ws.Cells["G" + i.ToString()].Value == null ? "" : _ws.Cells["G" + i.ToString()].Value.ToString();

                             try {
                                 if (_ws.Cells["H" + i.ToString()].Value != null && _ws.Cells["H" + i.ToString()].Value.ToString().Trim() != "永久" && _ws.Cells["H" + i.ToString()].Value.ToString().Trim() != "") {
                                     item.ProhibitEndDateStr = DateTime.Parse(_ws.Cells["H" + i.ToString()].Value.ToString()).ToShortDateString();
                                 } else {
                                     item.ProhibitEndDateStr = "";
                                 }
                             } catch {
                                 item.ProhibitEndDateStr = _ws.Cells["H" + i.ToString()].Value == null ? "" : _ws.Cells["H" + i.ToString()].Value.ToString();
                             }

                             item.Remark = _ws.Cells["I" + i.ToString()].Value == null ? "" : _ws.Cells["I" + i.ToString()].Value.ToString();

                             IsVaild = CheckBlackListImportData(item);
                             if (!IsVaild) {
                                 break;
                             }
                             impLst.Add(item);
                         }                           
                        return impLst;
                    });
                  

                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                    IsVaild = false;
                } finally {
                    IsBusy = false;
                }

                if (IsVaild) {
                    Import(lst);
                }
            }

        }

        //2021-06-07 kim
        private ObservableCollection<Option> LoadCompany() {
            var _companyLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "" } };
            _companyLst.AddRange(SysInfo.UcCompany?.Select(item => new Option { Title = string.Compare(LoginInfo.wUsrSysLang, "en-gb", true) == 0 ? item.wEName : item.wCName, Key = item.wCompNo.ToString() }));

            return _companyLst;
        }

        private bool CheckBlackListImportData(BlackListImportDataModel ImportData) {

            //2021-06-07 kim
            ObservableCollection<Option> _companyLst = null;
            _companyLst = this.LoadCompany();
            var _company = _companyLst.FirstOrDefault(i => i.Title == ImportData.BlackListCompName);

            string _ImportType = _spvm.UcList1VM.SelectedItem.Title.ToString();

            if (_ImportType != ImportData.BlackListTypeName) {
                ShowMessage(DialogType.Error, Lang.global_msgWrongBlackListType);
                return false;
            } else if (_company == null) {
                ShowMessage(DialogType.Error, Lang.msgServiceCounterError);
                return false;
            } else if ((ImportData.BlackListTypeName == Lang.IsCompBlackList && _company.Title == "") || (ImportData.BlackListTypeName != Lang.IsCompBlackList && _company.Title != "")) {
                ShowMessage(DialogType.Error, Lang.msgServiceCounterError);
                return false;
            } else if (ImportData.BlackListName == "" && ImportData.BlackListTransliterate == "" && ImportData.IDNo == "") {
                ShowMessage(DialogType.Error, Lang.global_msgInfoBlackListNameOrTransliterateOrIDNo);
                return false;
            } else if (ImportData.BlackListTypeName == "") {
                ShowMessage(DialogType.Error, Lang.global_msgInfoBlackListType);
                return false;
            } else {
                return true;
            }
        }

        private async void Import(List<BlackListImportDataModel> pList) {
            List<SetProcessBlackListImportResult> _SetBlackListImportLst = new List<SetProcessBlackListImportResult>();
            List<GetBlackListImportDtlResult> _dtlRst = new List<GetBlackListImportDtlResult>();
            try {
                IsBusy = true;
                SetBlackListImportRt _rt = new SetBlackListImportRt() { pIsPreview = true, pUpdBy = base.UpdateUserRid ?? 0, bMainCompNo = LoginInfo.wCompNo, pBlackListImportData = pList.ToArray() };
                SetBlackListImportRp _rp = await _repository.SetBlackListImport(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _SetBlackListImportLst = _rp.wLst.ToList();

                        foreach (var item in _rp.wLst) {
                            _dtlRst.Add(new GetBlackListImportDtlResult() {
                                RowID = item.RowID,
                                CrtTimestamp = item.CrtTimestamp,
                                UpdByCName = item.UpdByCName,
                                BatchNo = item.BatchNo,
                                TotalImportData = item.TotalImportData ?? 0,
                                TotalClearData = item.TotalClearData ?? 0,
                                BlackListType = item.BlackListType,
                                CompCName = item.CompCName,
                                BlackListName = item.BlackListName,
                                BlackListTransliterate = item.BlackListTransliterate,
                                BirthDate = item.BirthDate,
                                IDTypeName = item.IDTypeName,
                                IDNo = item.IDNo,
                                ProhibitEndDate = item.ProhibitEndDate,
                                Remark = item.Remark,
                                ImportType = item.ImportType

                            });
                        }
                        BlackListImportDataList = pList;

                        this.GetBlackListImportDtlLst_ALL = new DataList<GetBlackListImportDtlResult>(_dtlRst);

                        //this.GetBlackListImportDtlPageList = new DataList<GetBlackListImportDtlResult>(_dtlRst);

                        BlackListTotalImportData = Lang.txtTotalImportData + _dtlRst.FirstOrDefault().TotalImportData;
                        BlackListTotalClearData = Lang.txtTotalClearData + _dtlRst.FirstOrDefault().TotalClearData;

                        GetBlackListImportDataPageList = GetBlackListImportDatalLst_ALL;
                        GetBlackListClearDataPageList = GetBlackListClearDatalLst_ALL;

                        ResetIndexOfPageList(GetBlackListImportDataPageList, UcPagerVM, true);
                        ResetIndexOfPageList(GetBlackListClearDataPageList, UcPagerVM1, true);
                        LoadPagerFilterAndSetPageNum(GetBlackListImportDataPageList, UcPagerVM, true);
                        LoadPagerFilterAndSetPageNum(GetBlackListClearDataPageList, UcPagerVM1, true);

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }


        }

        private void OnExcelReport() {
            string strExtend = string.Empty;

            strExtend = string.Format("pReport={0}", "EXBLACKLISTIMPORTDTL_Template");

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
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
            } finally {
                IsBusy = false;
            }
        }

        private void OnClearFilter() {
            _spvm.wText1 = "";
            _spvm.wText2 = "";
            FilterPageList();
        }

        private void FilterPageList() {
            try {
                if (this.GetBlackListImportDatalLst_ALL != null || GetBlackListImportDatalLst_ALL.Count > 0) {
                    var _filterLst = this.GetBlackListImportDatalLst_ALL.Where(x => (x.BlackListName == _spvm.wText1 || _spvm.wText1 == "")
                                                                                            && (x.IDNo == _spvm.wText2 || _spvm.wText2 == "")
                                                                                            );
                    GetBlackListImportDataPageList = new DataList<GetBlackListImportDtlResult>(_filterLst);
                    ResetIndexOfPageList(GetBlackListImportDataPageList, UcPagerVM, true);
                    LoadPagerFilterAndSetPageNum(GetBlackListImportDataPageList, UcPagerVM, true);
                }
            } catch (Exception ex) {
                throw ex;
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadPagerFilter(UcPagerVM);
                    break;
            }
        }
        private void _UcPagerVM1_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadPagerFilter(UcPagerVM1);
                    break;
            }
        }


    }

}

