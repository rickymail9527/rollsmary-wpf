
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Agent.ViewModel {
    public class NewAgentCodeLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<NewAgentCodeLstViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.NEWAGENTCODELST;
            ModuleTitle = Lang.txtNewAgentCodeLst;
            TitleName = Lang.txtNewAgentCodeLst;
            base.Set_ViewModel();
        }

        private const int Column_Num = 7;

        private ObservableCollection<NewAgentCodeRowModel> _NewAgentCodeRows;

        public ObservableCollection<NewAgentCodeRowModel> NewAgentCodeRows {
            get { return _NewAgentCodeRows; }
            set { Set(() => NewAgentCodeRows, ref _NewAgentCodeRows, value); }
        }


        private ObservableCollection<GetNewAgentCodeListResult> _NewAgentCodeListResult;

        public ObservableCollection<GetNewAgentCodeListResult> NewAgentCodeListResult {
            get { return _NewAgentCodeListResult; }
            set { Set(() => NewAgentCodeListResult, ref _NewAgentCodeListResult, value); }
        }


        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcIntRange, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcIntRange_Text = Lang.txtNumber });
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        //Command Function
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
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_PrintCommand() {
            PrintPDF();
            base.Run_PrintCommand();
        }



        #region Function
        private async void LoadData() {
            if (_spvm.UcIntRangeVM.wFmInt < 0 || _spvm.UcIntRangeVM.wFmInt.Value > 999999)
                _spvm.UcIntRangeVM.wFmInt = 1;
            if (_spvm.UcIntRangeVM.wToInt < 1 || _spvm.UcIntRangeVM.wToInt > 999999)
                _spvm.UcIntRangeVM.wToInt = 999999;
            string _agentCode = (_spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCode_Src : "";
            GetNewAgentCodeListRt _rt = new GetNewAgentCodeListRt() { pAgentCode = _agentCode, pFromNum = _spvm.UcIntRangeVM.wFmInt ?? 0, pToNum = _spvm.UcIntRangeVM.wToInt ?? 0 };
            GetNewAgentCodeListRp _n = await _repository.GetNewAgentCodeList(_rt);
            if (_n.msg == "OK") {
                if (_n.wRecordCount > 0) {
                    NewAgentCodeListResult = new ObservableCollection<GetNewAgentCodeListResult>(_n.wLst);
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (NewAgentCodeListResult != null) {
                        NewAgentCodeListResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _n.msg);
            }
            GenerateGrid();
        }

        private void GenerateGrid() {
            //clear
            if (NewAgentCodeListResult == null) {
                NewAgentCodeRows = new ObservableCollection<NewAgentCodeRowModel>();
                return;
            } else {
                if (NewAgentCodeRows != null) {
                    NewAgentCodeRows.Clear();
                } else {
                    NewAgentCodeRows = new ObservableCollection<NewAgentCodeRowModel>();
                }

            }
            //generate
            int _added = 0;
            List<GetNewAgentCodeListResult> _itemList = new List<GetNewAgentCodeListResult>();
            foreach (var item in NewAgentCodeListResult) {
                if (_added < Column_Num) {
                    _itemList.Add(item);
                    _added++;
                }
                if (_added == Column_Num) {
                    NewAgentCodeRows.Add(new NewAgentCodeRowModel(_itemList));
                    _itemList.Clear();
                    _added = 0;
                }

            }
            if (_itemList.Count > 0) {
                NewAgentCodeRows.Add(new NewAgentCodeRowModel(_itemList));
            }

        }

        private async void SaveData() {

        }

        private void SetInitSearchPanel() {
            //_spvm.UcIntRangeVM.IntRangeText = Lang.txtNumber;
            _spvm.UcIntRangeVM.wFmInt = 1;
            _spvm.UcIntRangeVM.wToInt = 2000;
        }
        private void PrintPDF() {
            if (_spvm.UcIntRangeVM.wFmInt < 0 || _spvm.UcIntRangeVM.wFmInt.Value > 999999)
                _spvm.UcIntRangeVM.wFmInt = 1;
            if (_spvm.UcIntRangeVM.wToInt < 1 || _spvm.UcIntRangeVM.wToInt > 999999)
                _spvm.UcIntRangeVM.wToInt = 999999;
            if (true) {
                string strExt = "";
                strExt = String.Format("pReport={0}&pAgentCode={1}&pFromNum={2}&pToNum={3}",
                        "rNewAgentCodeLst",
                        (_spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCode_Src : "",
                        _spvm.UcIntRangeVM.wFmInt.ToString(), _spvm.UcIntRangeVM.wToInt.ToString());
                //AcsShared.Call_ExcelExport(strExt);
                Call_ActiveReport(strExt, base.FunctionCd);
            }
        }
        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetActiveRptRp _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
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
        ////private void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
        ////    try {
        ////        // Get temp file name (%TEMP% path)
        ////        string _pathTemp = Path.GetTempPath();
        ////        // Get random file name without extension                
        ////        string _extention = ".pdf";
        ////        string _file = "Pdf";
        ////        if (pFilesType.Equals(ExportFileType.EXCEL)) {
        ////            _extention = ".xlsx";
        ////            _file = "Xls";
        ////        }
        ////        if (!string.IsNullOrWhiteSpace(pFunctionCd))
        ////            _file = pFunctionCd + _file;
        ////        else
        ////            _file += "Report";
        ////        _file += "_" + DateTime.Now.ToString(ConstantString.STR_RPT_DATETIME);
        ////        // Get file path
        ////        string _path = Path.Combine(_pathTemp, _file + _extention);

        ////        File.WriteAllBytes(_path, pReportArr);

        ////        Process _process = new Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();

        ////    }
        ////    catch (Exception) {
        ////        throw;
        ////    }
        ////}
        #endregion


    }
}
