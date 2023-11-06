using GalaSoft.MvvmLight.Command;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;
using RollsMary.Share.Global.Constants;
using RollsMary.Base.ViewModel;
using RollsMary.Base.Model;
using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.CreditControl.View;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global;
using System.Threading.Tasks;
using RollsMary.Base.ViewModel.UserControls;
using System.ComponentModel;
using System.IO;
using Microsoft.Win32;
using System.CodeDom.Compiler;
using System.Diagnostics;

namespace RollsMary.CreditControl.ViewModel {
    public class LyncsonCreditRptLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public LyncsonCreditRptLstViewModel() {
            this.SearchPanelVM = this.GetSearchPanelVM();
        }
        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
             new SearchPanelModel {
                 pControl = SearchControl.AgentCode,
                 pUcList_ItemListName = Lang.global_txtAgent,
                 pVisibility = true,
                 pSeq = 1,
                 pParentPanel = ParentPanel.NormalPanel
             });
            return _spvm;
        }

        private CreditControlRepository _repository = new CreditControlRepository();
        private string __AgentCodeInSearch = string.Empty;

        public override void Cleanup() {
            base.Cleanup();
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
                __ucPagerVM = null;
            }
            if (__searchPanelVM != null) {
                __searchPanelVM.Cleanup();
                __searchPanelVM = null;
            }
            SearchPanelVM.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<LyncsonCreditRptLstViewModel>(TypeKey);
        }

        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };

                    __searchPanelVM.ShowShortSearchPanel();
                }
                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetLyncsonReportLstResult> __LyncsonReportLstResultData;
        public ObservableCollection<GetLyncsonReportLstResult> LyncsonReportLstResultData {
            get { return __LyncsonReportLstResultData; }
            set { Set(() => LyncsonReportLstResultData, ref __LyncsonReportLstResultData, value); }
        }
   
        private ICommand __editGridCommand;
        public ICommand EditGridCommand {
            get { return __editGridCommand ?? (__editGridCommand = new RelayCommand<object>((param) => EditData(param))); }
        }

        private ICommand __downloadGridCommand;
        public ICommand DownloadGridCommand {
            get { return __downloadGridCommand ?? (__downloadGridCommand = new RelayCommand<object>((param) => DownloadReportFile(param))); }
        }

        private ICommand __viewGridCommand;
        public ICommand ViewGridCommand {
            get { return __viewGridCommand ?? (__viewGridCommand = new RelayCommand<object>((param) => ViewDocFile(param))); }
        }

        public List<Option> StatusList = null;
        public List<Option> CityList = null;
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.LYNCSONCREDITRPTLST;
            ModuleTitle = Lang.typeLYNCSONCREDITRPTLST_Core;
            base.TitleName = Lang.typeLYNCSONCREDITRPTLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Onload();
            base.Preload();
        }

        private void Onload() {
           
            LoadDropDownList();
            this.SearchPanelVM.ShowShortSearchPanel();
            Run_Base_Command(CommandLst.SearchCommand);            
        }

        private void LoadDropDownList() {
            List<Option> _locationLst = new List<Option>();
            var _mlookupProvi = SysInfo.mLookup.Where(e => e.wType == "PROVI");
            foreach (mLookupModel m in _mlookupProvi) {
                _locationLst.Add(new Option() { Key = m.wCode, Title = m.wTitle });
            }
            CityList = _locationLst;

            List<Option> _StatusLst = new List<Option>();
            var _mlookupStatus = RollsMary.Share.Global.OptionLst.LyncsonCreditRpStatusLst.Options;
            foreach (Option m in _mlookupStatus) {
                _StatusLst.Add(new Option() { Key = m.Key, Title = m.Title });
            }
            StatusList = _StatusLst;
        }
        
        private async Task LoadReportList(int pPageSize, int pPageNumber) {
            GetLyncsonReportLstRt pRt = new GetLyncsonReportLstRt();
            pRt.bPageSize = pPageSize;
            pRt.bPageNum = pPageNumber;
            pRt.pAgentCodeIn = __AgentCodeInSearch;

            LyncsonReportLstResultData = new ObservableCollection<GetLyncsonReportLstResult>((await _repository.GetLyncsonReportLst(pRt)).wLst);
            UcPagerVM.RecordCount = LyncsonReportLstResultData.FirstOrDefault()?.wRecordCount ?? 0;
            if (UcPagerVM.RecordCount ==0)
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            //LyncsonReportLstVM.LyncsonReportLstResultData = (await _repository.GetLyncsonReportLst(new GetLyncsonReportLstRt())).wLst;
        }

        private void EditData(object pRecord) {
            CreatePopup(typeof(LyncsonCreditRptDtlView).Module.Name,
                typeof(LyncsonCreditRptDtlView).FullName,
                "",
                new ModelBase() { bRowID = ((GetLyncsonReportLstResult)pRecord).RowID, bActionType = ActionType.UPDATE },
                true,
                ActionType.UPDATE);           
            Run_Base_Command(CommandLst.SearchCommand);           
        }

        private async void DownloadReportFile(object pRecord) {
            IsBusy = true;
            await DownloadDocFile(pRecord);
            IsBusy = false;
        }

        private async void ViewReportFile(object pRecord) {
            IsBusy = true;
            await DownloadDocFile(pRecord);
            IsBusy = false;
        }

        private void ViewDocFile(object pRecord) {
            ///* http://localhost/RollsMary.WebAPI.Lyncson/LyncsonReport/V1/TestFunction/
              
            // */

            //var httpWebRequest = (HttpWebRequest)WebRequest.Create("http://localhost/RollsMary.WebAPI.Lyncson/LyncsonReport/V1/TestFunction/");
            //httpWebRequest.ContentType = "application/json";
            //httpWebRequest.Method = "POST";

            //using (var streamWriter = new StreamWriter(httpWebRequest.GetRequestStream())) {
            //    string json = "{\"LycnsonReportId\":\"LycnsonReportId\"," +
            //                "\"RollsmaryReportId\":\"RollsmaryReportId\"," +
            //                "\"Filename\":\"Filename\"," +
            //                "\"FileData\":\"FileData\"," +
            //                "\"password\":\"bla\"}";

            //    streamWriter.Write(json);
            //    streamWriter.Flush();
            //    streamWriter.Close();
            //}

            //var httpResponse = (HttpWebResponse)httpWebRequest.GetResponse();
            //using (var streamReader = new StreamReader(httpResponse.GetResponseStream())) {
            //    var result = streamReader.ReadToEnd();
            //}
            //return;
            GetLyncsonReportLstResult selectedItem = (GetLyncsonReportLstResult)pRecord;

            long pRowID = ((GetLyncsonReportLstResult)pRecord).wDocumentRID;
            // The first parameter of Download function is named pAgentCodeIn
            // But in the sp, it is to check the field wRefID.
            byte[] _byteFile = Download(selectedItem.RowID.ToString(), pRowID);

            //Create a temp file for view
            Stream stream = new MemoryStream(_byteFile);
            var tempFiles = new TempFileCollection();
           
            string file = tempFiles.AddExtension("pdf");
            File.WriteAllBytes(file, _byteFile);

            var process = new Process();
            process.StartInfo.FileName = file;
            process.Exited += new EventHandler(myProcess_Exited);
            process.Start();
        }

        private void myProcess_Exited(object sender, System.EventArgs e) {
            //Delete the temp file.
            File.Delete(((Process)sender).StartInfo.FileName);
        }

        private async Task DownloadDocFile(object pRecord) {
            GetLyncsonReportLstResult selectedItem = (GetLyncsonReportLstResult)pRecord;
            
            long pRowID = ((GetLyncsonReportLstResult)pRecord).wDocumentRID ;
            // The first parameter of Download function is named pAgentCodeIn
            // But in the sp, it is to check the field wRefID.
            byte[] _byteFile = Download(selectedItem.RowID.ToString(), pRowID);

            Stream stream = new MemoryStream(_byteFile);

            SaveFileDialog file = new SaveFileDialog();
            file.AddExtension = true;
            file.Filter = "PDF file (*.pdf)|*.pdf";
            file.FileName = pRowID.ToString();
             if (file.ShowDialog() ?? false ) {
                if (file.FileName != "") {
                    File.WriteAllBytes(file.FileName, _byteFile);
                    ShowMessage( DialogType.Information ,Lang.global_msgSuccess);
                }
             }
        }     

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            __AgentCodeInSearch = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(LyncsonCreditRptDtlView).Module.Name,
                          typeof(LyncsonCreditRptDtlView).FullName,
                          "",
                          new ModelBase() { bActionType = ActionType.INSERT },
                          true,
                          ActionType.INSERT);            
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            SearchPanelVM.ShowShortSearchPanel();
            __AgentCodeInSearch = "";
            UcPagerVM.PageNum = 1;
            base.Run_ResetCommand();
        }
       
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":                   
                   this.IsBusy = true;
                   await this.LoadReportList(UcPagerVM.PageSize , UcPagerVM.PageNum);
                   this.IsBusy = false;                   
                   break;
            }
        }
    }
}