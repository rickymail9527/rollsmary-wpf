using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.Model.Messages;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;

namespace RollsMary.Rolling.ViewModel {
    public class CounterBalSettleViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CounterBalSettleViewModel>(TypeKey);
        }

        #region private properties
        private string _Version = "1";
        private string _ShowType = "";
        #endregion private properties

        public CounterBalSettleViewModel() {
            VisV2Comp = Visibility.Collapsed;
        }
        #region getters and setters
        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get { return _UcCompanyVM; }
            set { Set(() => UcCompanyVM, ref _UcCompanyVM, value); }
        }

        private UcCompanyViewModel _UcCompanyVM_V2;
        public UcCompanyViewModel UcCompanyVM_V2 {
            get { return _UcCompanyVM_V2; }
            set { Set(() => UcCompanyVM_V2, ref _UcCompanyVM_V2, value); }

        }

        private Visibility _VisV1Comp;
        public Visibility VisV1Comp { get { return _VisV1Comp; } set { Set(() => VisV1Comp, ref _VisV1Comp, value); } }

        private Visibility _VisV2Comp;
        public Visibility VisV2Comp { get { return _VisV2Comp; } set { Set(() => VisV2Comp, ref _VisV2Comp, value); } }

        private DateTime? _InputDate;
        public DateTime? InputDate { get { return _InputDate; } set { Set(() => InputDate, ref _InputDate, value); } }

        private Visibility _VisSpAllLine;
        public Visibility VisSpAllLine { get { return _VisSpAllLine; } set { Set(() => VisSpAllLine, ref _VisSpAllLine, value); } }

        private Visibility _VisSpViewAll;
        public Visibility VisSpViewAll { get { return _VisSpViewAll; } set { Set(() => VisSpViewAll, ref _VisSpViewAll, value); } }

        private string _AllLineValue;
        public string AllLineValue { get { return _AllLineValue; } set { Set(() => AllLineValue, ref _AllLineValue, value); } }

        private string _ViewAllValue;
        public string ViewAllValue { get { return _ViewAllValue; } set { Set(() => ViewAllValue, ref _ViewAllValue, value); } }
        #endregion getters and setters

        #region public functions
        public override void Preload() {
            UcCompanyVM = new UcCompanyViewModel() { IsShowLocation = false, IsShowComp = false, IsShowCurrCode = false, IsShowDropDownComp = false, wLocation = "" };
            UcCompanyVM_V2 = new UcCompanyViewModel() { IsShowLocation = false, IsShowComp = false, IsShowCurrCode = false, IsShowCage = false };
            LoadData();
            base.Preload();
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.COUNTERBALSETTLE;
            //@@ModuleTitle = Lang.typeCOUNTERSETTLE_Report;
            TitleName = Lang.typeCOUNTERSETTLE_Report;
            base.Set_ViewModel();
        }
        public override void Run_PrintCommand() {
            OnPrintCommand();
            base.Run_PrintCommand();
        }

        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion public functions

        #region private functions
        private void LoadData() {
            IsBusy = true;
            try {
                InputDate = LoginInfo.wInputDate;
                VisSpViewAll = VisSpAllLine = (string.IsNullOrEmpty(LoginInfo.wLineGrp) ? Visibility.Visible : Visibility.Collapsed);
                AllLineValue = (VisSpAllLine == Visibility.Visible) ? "T" : "F";
                ViewAllValue = (VisSpViewAll == Visibility.Visible) ? "T" : "F";
                if (ParamIn != null) {
                    CounterBalSettleMessage _data = ParamIn as CounterBalSettleMessage;
                    _Version = _data.pVersion;
                    //_Version = "1";
                    _ShowType = _data.pShowType;
                }
                if (_Version == "2") {
                    VisV2Comp = Visibility.Visible;
                    VisV1Comp = Visibility.Collapsed;
                }
            } finally {
                IsBusy = false;
            }

        }

        private void OnPrintCommand() {
            IsBusy = true;
            try {
                string _Companies = string.Join(",", UcCompanyVM.MutilComp.SelectedItems.Select(q => q.wCompNo).ToArray<int>());
                string _Cages = string.Join(",", UcCompanyVM.MutilComp.SelectedItems.Select(q => q.wCageCodeIn).ToArray<string>());
                if (_Companies == "") {
                    ShowMessage(DialogType.Information, Lang.txtStatusPlsSelect + Environment.NewLine + Lang.wComp);
                } else {
                    string pFunctionCd = "eCounterBalAllSettle";
                    string strExtend = string.Format("pReport={0}&pCompanies={1}&pDate={2}&pLineGrp={3}&pIsAllLine={4}&pIsViewAll={5}&pCages={6}",
                                        "eCounterBalAllSettle", _Companies, ((DateTime)InputDate).ToString(ConstantString.STR_DATE),
                                        LoginInfo.wLineGrp, AllLineValue, ViewAllValue, _Cages);

                    if (_Version == "2") {
                        strExtend = string.Format("pReport={0}&pCompanies={1}&pDate={2}&pLineGrp={3}&pIsAllLine={4}&pIsViewAll={5}&pShowType={6}&pCages={7}&pIsOffline={8}",
                                        "eCounterBalAllSettleV2", UcCompanyVM_V2.SelectedCompany.wCompNo, ((DateTime)InputDate).ToString(ConstantString.STR_DATE),
                                        LoginInfo.wLineGrp, AllLineValue, ViewAllValue, _ShowType, UcCompanyVM_V2.SelectedCompany.wCageCodeIn, LoginInfo.wIsOffline);
                        pFunctionCd = "eCounterBalAllSettleV2";
                    }
                    try {
                        Call_ActiveReport(strExtend, base.FunctionCd);
                    } catch (CustomException _ce) {
                        ShowMessage(_ce.dialogType, _ce.Message);
                    } catch (Exception) {
                        throw;
                    }
                }
            } finally {
                IsBusy = false;
            }

        }
        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            RollingRepository _repository = new RollingRepository();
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
        #endregion private functions
    }
}
