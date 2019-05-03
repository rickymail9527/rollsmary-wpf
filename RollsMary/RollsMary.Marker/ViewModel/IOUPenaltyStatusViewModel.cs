using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    public class IOUPenaltyStatusViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOUPenaltyStatusViewModel>(TypeKey);
        }

        #region properties

        private IMarkerRepository __repository;
        private GetIOUPenaltyGenInfoResult __penGenInfoRec = null;

        #endregion

        public IOUPenaltyStatusViewModel(IMarkerRepository repository) {
            __repository = repository;
            settleType = "C";
            ShowLineGrpCommmand = new RelayCommand<object>(ShowLineGrp_LostFocus);
            PenaltyTypeCommand = new RelayCommand(PenaltyType_SelectionChanged);
            CutOffDateCommand = new RelayCommand(CutOffDate_Changed);
        }

        #region getter and setter

        private UcAgentViewModel _UcAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (_UcAgentCdVM == null) {
                    _UcAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentCdVM.wAgentCodeText = Lang.global_txtAgent;
                }
                return _UcAgentCdVM;
            }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                }
                return _UcDateVM;
            }
        }

        private string _wShowLineGrp;
        public string wShowLineGrp { get { return _wShowLineGrp; } set { Set(() => wShowLineGrp, ref _wShowLineGrp, value); } }

        private string _penaltyType;
        public string penaltyType { get { return _penaltyType; } set { Set(() => penaltyType, ref _penaltyType, value); } }

        private string _settleType;
        public string settleType { get { return _settleType; } set { Set(() => settleType, ref _settleType, value); } }

        private bool _IsCutOffEnable = false;
        public bool IsCutOffEnable { get { return _IsCutOffEnable; } set { Set(() => IsCutOffEnable, ref _IsCutOffEnable, value); } }

        private string _wSelectPeriod;
        public string wSelectPeriod { get { return _wSelectPeriod; } set { Set(() => wSelectPeriod, ref _wSelectPeriod, value); } }

        private bool _IsShowDisableChecked;
        public bool IsShowDisableChecked { get { return _IsShowDisableChecked; } set { Set(() => IsShowDisableChecked, ref _IsShowDisableChecked, value); } }

        private bool _IsShowRemainPenaltyChecked;
        public bool IsShowRemainPenaltyChecked { get { return _IsShowRemainPenaltyChecked; } set { Set(() => IsShowRemainPenaltyChecked, ref _IsShowRemainPenaltyChecked, value); } }

        private bool _IsConfirmCurPenaltyChecked;
        public bool IsConfirmCurPenaltyChecked { get { return _IsConfirmCurPenaltyChecked; } set { Set(() => IsConfirmCurPenaltyChecked, ref _IsConfirmCurPenaltyChecked, value); } }

        private bool _IsConfirmCurPenaltyEnable = true;
        public bool IsConfirmCurPenaltyEnable { get { return _IsConfirmCurPenaltyEnable; } set { Set(() => IsConfirmCurPenaltyEnable, ref _IsConfirmCurPenaltyEnable, value); } }

        private DateTime? _wCutOffDate;
        public DateTime? wCutOffDate { get { return _wCutOffDate; } set { Set(() => wCutOffDate, ref _wCutOffDate, value); } }

        #endregion

        #region ICommand

        public ICommand ShowLineGrpCommmand { get; set; }

        public ICommand PenaltyTypeCommand { get; set; }

        public ICommand CutOffDateCommand { get; set; }

        #endregion

        #region public functions

        public override void Preload() {
            InitControl();
            LoadData();
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.IOUPENALTYSTATUS;
            this.TitleName = Lang.typeIOUPENALTYSTATUS_Core;
            //@@ModuleTitle = Lang.typeIOUPENALTYSTATUS_Core;
            base.Set_ViewModel();
        }

        public override void Run_ExportCommand() {
            PrintData();
            base.Run_ExportCommand();
        }

        public override void Run_ResetCommand() {
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            PrintOtherData();
        }

        #endregion

        #region private functions

        private async void LoadData() {
            wSelectPeriod = "";
            GetIOUPenaltyGenInfoRt _rt = new GetIOUPenaltyGenInfoRt() { pYearMth = UcDateVM.wYearMth, pLineGrp = LoginInfo.wLineGrp, pMType = penaltyType };
            GetIOUPenaltyGenInfoRp _rp = await __repository.GetIOUPenaltyGenInfo(_rt);
            if (_rp.wData != null) {
                __penGenInfoRec = _rp.wData;
                wSelectPeriod = "(" + __penGenInfoRec.wStartDate.ToString(ConstantString.STR_DATE) + " - " + __penGenInfoRec.wEndDate.ToString(ConstantString.STR_DATE) + ")";
                if (__penGenInfoRec.wLastGenDate != null) {
                    wCutOffDate = (__penGenInfoRec.wLastGenDate.Value.AddDays(1) < __penGenInfoRec.wEndDate) ?
                                                    __penGenInfoRec.wLastGenDate.Value.AddDays(1) : __penGenInfoRec.wEndDate;
                    IsCutOffEnable = (__penGenInfoRec.wLastGenDate.Value.AddDays(1) > __penGenInfoRec.wEndDate) ? false : true;
                } else {
                    wCutOffDate = __penGenInfoRec.wStartDate;
                    IsCutOffEnable = true;
                }
            } else {
                if (__penGenInfoRec != null) {
                    __penGenInfoRec = null;
                }
            }
            IsConfirmCurPenaltyChecked = false;
        }

        private async void LoadIOUPenalty_Dtl(GetRptIOUPenalty_DtlRt pRt) {
            GetRptIOUPenalty_DtlRp _rp = await __repository.GetRptIOUPenalty_Dtl(pRt);
            if (_rp.msg != "OK") {
                MessageBox.Show(Lang.txtConfirmCurPenalty + Lang.txtSMSStatus_F);
            } else {
                IsConfirmCurPenaltyChecked = false;
                IsConfirmCurPenaltyEnable = false;
                LoadData();
                //
                string _showDisable = IsShowDisableChecked ? "Y" : "N";
                string _showRemainPenalty = IsShowRemainPenaltyChecked ? "Y" : "N";
                string strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pRefNo={3}&" +
                            "pYearMth={4}&pStartDate={5}&pCutOffDate={6}&pLineGrp={7}&pPreview={8}&pUpdBy={9}&pGenerateDate={10}&pShowDisable={11}&pShowRemainPenalty={12}&" +
                            "pShowLineGrp={13}",
                            "rIOUPenaltyPreview", LoginInfo.wCompNo, "", "", UcDateVM.wYearMth,
                            "", "", LoginInfo.wLineGrp, "Y", LoginInfo.wUserRid,
                            Utils.DateTimeToString(wCutOffDate),
                            _showDisable, _showRemainPenalty, wShowLineGrp);
                //
                Call_ExcelExport(strExtend, base.FunctionCd);
            }
        }

        private async void LoadSpecialIOUPenalty_Dtl(GetSpecialIOUPenalty_DtlRt pRt) {
            GetSpecialIOUPenalty_DtlRp _rp = await __repository.GetSpecialIOUPenalty_Dtl(pRt);
            if (_rp.msg != "OK") {
                MessageBox.Show(Lang.txtConfirmCurPenalty + Lang.txtSMSStatus_F);
            } else {
                IsConfirmCurPenaltyChecked = false;
                IsConfirmCurPenaltyEnable = false;
                LoadData();
                //
                string _showDisable = IsShowDisableChecked ? "Y" : "N";
                string _showRemainPenalty = IsShowRemainPenaltyChecked ? "Y" : "N";
                string strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pRefNo={3}&" +
                            "pYearMth={4}&pStartDate={5}&pCutOffDate={6}&pLineGrp={7}&pPreview={8}&pUpdBy={9}&pGenerateDate={10}&pShowDisable={11}&pShowRemainPenalty={12}&" +
                            "pShowLineGrp={13}&pPenaltyType={14}&pCageCodeIn={15}",
                            "rSpecialIOUPenaltyPreview", LoginInfo.wCompNo, "", "", UcDateVM.wYearMth,
                            "", "", LoginInfo.wLineGrp, "Y", LoginInfo.wUserRid,
                            Utils.DateTimeToString(wCutOffDate),
                            _showDisable, _showRemainPenalty, wShowLineGrp, _penaltyType, LoginInfo.wCageCodeIn);
                //
                Call_ExcelExport(strExtend, base.FunctionCd);
            }
        }


        private void InitControl() {
            if (!string.IsNullOrEmpty(LoginInfo.wPeriodCodeIn) && (LoginInfo.wPeriodCodeIn.Length >= 10 || LoginInfo.wPeriodCodeIn == "0")) {
                string value = (LoginInfo.wPeriodCodeIn == "0") ? new String('0', 12) : LoginInfo.wPeriodCodeIn;
                UcDateVM.wYearMth = value.Substring(3, 4) + value.Substring(7, 2);
            }
            UcAgentCdVM.Reset();
            penaltyType = "IOU";
            wShowLineGrp = "";
            IsConfirmCurPenaltyChecked = false;
            IsShowDisableChecked = true;
            IsShowRemainPenaltyChecked = false;
            wCutOffDate = DateTime.UtcNow.AddHours(8).AddDays(-1).Date;
        }

        private void ShowLineGrp_LostFocus(object obj) {
            TextBox _tb = (TextBox)obj;
            _tb.Text = _tb.Text.ToUpper();
            string _text = _tb.Text;
            if (_text != "") {
                if (_text.CompareTo("A") < 0 || _text.CompareTo("Z") > 0) {
                    ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + " A - Z ");
                    _tb.Text = "";
                    _tb.Focus();
                }
            }
        }

        void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wYear" || e.PropertyName == "wMonth")
                LoadData();
        }

        private void PenaltyType_SelectionChanged() {
            LoadData();
        }

        private void PrintData() {
            string _agentCode = (UcAgentCdVM.AgentData == null) ? "" : UcAgentCdVM.AgentData.wAgentCode;
            string _agentName = (UcAgentCdVM.AgentData == null) ? "" : UcAgentCdVM.AgentData.wCName;
            //string _penaltyType = (rbShowPenaltyIOU.IsChecked == true) ? "IOU" : ((rbShowPenaltyF.IsChecked == true) ? "F" : "Y");--penaltyType      
            string _reportPreviewName = "rIOUPenaltyPreview";
            //DateTime? _selectDate = dpCutOffDate.SelectedDate;--wCutOffDate
            if (wCutOffDate == null) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoPlsInput + Lang.txtCutOffDate);
                return;
            } else if (wCutOffDate < __penGenInfoRec.wStartDate || wCutOffDate > __penGenInfoRec.wEndDate) {
                ShowMessage(DialogType.Information, Lang.txtMsgInvalidData + " : " + Lang.txtCutOffDate);
                return;
            }
            if (IsConfirmCurPenaltyChecked) {
                if (MessageBox.Show(Lang.txtConfirmCurPenalty + " ?", Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                } else {
                    Check_ActionCodeProcess("EXPORT", new ModelBase() { });
                }
            } else {
                string strExtend = "";
                string _agentCodeIn = "";
                if (UcAgentCdVM.AgentData != null) _agentCodeIn = UcAgentCdVM.AgentData.wAgentCodeIn;
                strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pRefNo={3}&" +
                    "pYearMth={4}&pStartDate={5}&pCutOffDate={6}&pLineGrp={7}&pPreview={8}&pUpdBy={9}&pGenerateDate={10}&pShowDisable={11}&pShowRemainPenalty={12}&" +
                    "pShowLineGrp={13}&pPenaltyType={14}",
                    _reportPreviewName, LoginInfo.wCompMainNo, _agentCodeIn, "", UcDateVM.wYearMth,
                    "", "", LoginInfo.wLineGrp, IsConfirmCurPenaltyChecked ? "N" : "Y", 0,
                    Utils.DateTimeToString(wCutOffDate),
                    IsShowDisableChecked ? "Y" : "N",
                    IsShowRemainPenaltyChecked ? "Y" : "N",
                    wShowLineGrp, _penaltyType);

                Call_ExcelExport(strExtend, base.FunctionCd);
            }
        }

        private void PrintOtherData() {
            //string _penaltyType = (rbShowPenaltyIOU.IsChecked == true) ? "IOU" : ((rbShowPenaltyF.IsChecked == true) ? "F" : "Y");
            string _reportPreviewName = _penaltyType == "IOU" ? "rIOUPenaltyPreview" : "rSpecialIOUPenaltyPreview";
            string _reportName = _penaltyType == "IOU" ? "rIOUPenaltyStatus" : "rSpecialIOUPenaltyStatus";

            string _recSave = IsConfirmCurPenaltyChecked ? "Y" : "N";
            string _showDisable = IsShowDisableChecked ? "Y" : "N";
            string _showRemainPenalty = IsShowRemainPenaltyChecked ? "Y" : "N";
            string _showLineGrp = wShowLineGrp;
            if (_recSave == "Y") {

                if (_penaltyType == "IOU") {
                    GetRptIOUPenalty_DtlRt _rt = new GetRptIOUPenalty_DtlRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pCompNo = LoginInfo.wCompNo,
                        pAgentCodeIn = "",
                        pRefNo = "",
                        pGenerateDate = wCutOffDate,
                        pYearMth = "",
                        pStartDate = null,
                        pCutOffDate = null,
                        pLineGrp = LoginInfo.wLineGrp,
                        pShowDisable = _showDisable,
                        pShowRemainPenalty = _showRemainPenalty,
                        pShowLineGrp = _showLineGrp,
                        pPreview = "N",
                        pUpdBy = LoginInfo.wUserRid,
                    };
                    LoadIOUPenalty_Dtl(_rt);
                } else {
                    GetSpecialIOUPenalty_DtlRt _rt = new GetSpecialIOUPenalty_DtlRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pCompNo = LoginInfo.wCompNo,
                        pAgentCodeIn = "",
                        pRefNo = "",
                        pGenerateDate = wCutOffDate,
                        pYearMth = "",
                        pStartDate = null,
                        pCutOffDate = null,
                        pLineGrp = LoginInfo.wLineGrp,
                        pShowDisable = _showDisable,
                        pShowRemainPenalty = _showRemainPenalty,
                        pShowLineGrp = _showLineGrp,
                        pPreview = "N",
                        pUpdBy = LoginInfo.wUserRid,
                        pMType = penaltyType
                    };
                    LoadSpecialIOUPenalty_Dtl(_rt);
                }
            } else {
                string strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pRefNo={3}&" +
                        "pYearMth={4}&pStartDate={5}&pCutOffDate={6}&pLineGrp={7}&pPreview={8}&pUpdBy={9}&pGenerateDate={10}&pShowDisable={11}&pShowRemainPenalty={12}&" +
                        "pShowLineGrp={13}&pPenaltyType={14}",
                        _reportPreviewName, LoginInfo.wCompNo, "", "", UcDateVM.wYearMth,
                        "", "", LoginInfo.wLineGrp, "Y", (LoginInfo.wUserRid ?? 0).ToString(),
                        Utils.DateTimeToString(wCutOffDate),
                        _showDisable, _showRemainPenalty, _showLineGrp, _penaltyType);
                //
                Call_ExcelExport(strExtend, base.FunctionCd);
            }

        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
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

        ////        System.Diagnostics.Process _process = new System.Diagnostics.Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();

        ////    }
        ////    catch (Exception) {
        ////        throw;
        ////    }
        ////}


        private void CutOffDate_Changed() {
            DateTime? _selectDate = wCutOffDate;
            if (__penGenInfoRec != null && _selectDate != null) {
                IsConfirmCurPenaltyChecked = false;
                IsConfirmCurPenaltyEnable = true;
                if (_selectDate < __penGenInfoRec.wStartDate || _selectDate > __penGenInfoRec.wEndDate) {
                    ShowMessage(DialogType.Information, Lang.txtMsgInvalidData + " : " + Lang.txtCutOffDate);
                } else if (__penGenInfoRec.wLastGenDate != null) {
                    DateTime _newGenDate = (__penGenInfoRec.wLastGenDate == null) ? __penGenInfoRec.wStartDate : __penGenInfoRec.wLastGenDate.Value.AddDays(1);
                    IsConfirmCurPenaltyEnable = (_selectDate.Value.Date <= __penGenInfoRec.wLastGenDate.Value.Date) ? false : true;
                }
            }
        }

        #endregion

    }
}
