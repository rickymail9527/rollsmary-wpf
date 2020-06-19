
using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Data.OleDb;
using System.Linq;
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

            if (_spvm != null) {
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
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtBatchNo });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtBlackListName });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtIDNo });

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

        private ObservableCollection<GetBlackListImportResult> _GetBlackListImport;
        public ObservableCollection<GetBlackListImportResult> GetBlackListImport {
            get {
                return _GetBlackListImport;
            }
            set {
                Set(() => GetBlackListImport, ref _GetBlackListImport, value);
            }
        }

        #endregion "getters and setters"


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BLACKLISTIMPORTDTL;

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
            //__PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();

            base.Run_SearchCommand();
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                GetBlackListImportRt pRt = new GetBlackListImportRt();
                pRt.pBatchNo = _spvm.wText1;
                pRt.pBlackListName = _spvm.wText2;
                pRt.pIDNo = _spvm.wText3;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                GetBlackListImportRp _rp = new GetBlackListImportRp();
                _rp = await _repository.GetBlackListImport(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetBlackListImport = new ObservableCollection<GetBlackListImportResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = GetBlackListImport.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (GetBlackListImport != null) {
                            GetBlackListImport.Clear();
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

        private void OnImportCommand() {
            OpenFileDialog openFileDialog1 = new OpenFileDialog();
            openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
            DialogResult result = openFileDialog1.ShowDialog(); // Show the dialog.
            bool IsVaild = true;
            if (result == DialogResult.OK) {
                string file = openFileDialog1.FileName;
                try {
                    IsBusy = true;
                    string strConn = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + file + "; Extended Properties=\"Excel 12.0;HDR=YES;IMEX=0\"";
                    OleDbConnection conn = new OleDbConnection(strConn);
                    conn.Open();
                    string sheet1 = conn.GetSchema("Tables").Rows[0]["TABLE_NAME"].ToString();
                    OleDbCommand oconn = new OleDbCommand("select * from [" + sheet1 + "]", conn);

                    OleDbDataReader myReader = oconn.ExecuteReader(CommandBehavior.CloseConnection);

                    List<BlackListImportDataModel> ImportLst = new List<BlackListImportDataModel>();
                    int _ExcelRow = 1;
                    while (myReader.Read()) {

                        BlackListImportDataModel data = new BlackListImportDataModel();
                        data.BlackListName = (string)myReader["黑名單名稱"].ToString();
                        data.BlackListTransliterate = (string)myReader["譯音"].ToString();
                        data.Nationality = string.IsNullOrEmpty((string)myReader["國家"].ToString()) ? "" : Share.Global.OptionLst.NationalityOptionLst.Options.Where(x => x.Title == (string)myReader["國家"].ToString()).Select(x => x.Key).FirstOrDefault();
                        data.IDTypeName = (string)myReader["證件類別"].ToString();
                        data.IDNo = (string)myReader["證件號碼"].ToString();
                        data.BlackListType = string.IsNullOrEmpty((string)myReader["黑名單類型"].ToString()) ? "" : (string)Share.Global.OptionLst.BlackListTypeOptionLst.Options.Where(x => x.Title == (string)myReader["黑名單類型"].ToString()).Select(x => x.Key).FirstOrDefault();
                        data.BlackListCompNo = string.IsNullOrEmpty((string)myReader["場館"].ToString()) ? 0 : int.Parse(Share.Global.OptionLst.CompanyLst.OptionsAll.Where(x => x.Title == (string)myReader["場館"].ToString()).Select(x => x.Key).FirstOrDefault());
                        data.ProhibitEndDate = DateTime.Parse(string.IsNullOrEmpty((string)myReader["禁止期限"].ToString()) ? ConstantString.STR_VALID_DATE_PERMANENT : (string)myReader["禁止期限"].ToString());
                        data.Remark = (string)myReader["備註"].ToString();
                        data.UpdBy = LoginInfo.wUserRid ?? 0;

                        IsVaild = CheckBlackListImportData(data);

                        if (!IsVaild) {
                            break;
                        }

                        ImportLst.Add(data);
                        _ExcelRow++;
                    }

                    conn.Close();

                    if (IsVaild) {
                        Import(ImportLst);
                    }

                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        private bool CheckBlackListImportData(BlackListImportDataModel ImportData) {
            if ((String.IsNullOrEmpty(ImportData.BlackListName) && String.IsNullOrEmpty(ImportData.BlackListTransliterate) && String.IsNullOrEmpty(ImportData.IDNo))) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoBlackListNameOrTransliterateOrIDNo);
                return false;
            } else if (String.IsNullOrEmpty(ImportData.BlackListType)) {

                ShowMessage(DialogType.Error, Lang.global_msgInfoBlackListType);
                return false;
            } else {
                return true;
            }
        }
        private async void Import(List<BlackListImportDataModel> pList) {
            List<GetBlackListImportResult> _dtlRst = new List<GetBlackListImportResult>();
            try {
                SetBaseRp _rp = await _repository.SetBlackListImport(pList);
                if (_rp.msg == "OK") {
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }


        }

        private void OnExcelReport() {
            string strExtend = string.Empty;

            strExtend = string.Format("pReport={0}", "EXBLACKLISTIMPORTDTL_Template");

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private void OnClearFilter() {
            _spvm.wText1 = null;
            _spvm.wText2 = null;
            _spvm.wText3 = null;

            LoadData();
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

    }

}

