using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {

    public class MonthEndAdjustViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcCompanyVM != null) {
                _UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _UcCompanyVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MonthEndAdjustViewModel>(TypeKey);
        }

        #region properties

        private ISettlementRepository __repository;
        private string __locationGrp = "";
        private List<GetCompRateByLineGrpResult> __CompRateLst = new List<GetCompRateByLineGrpResult>();
        #endregion properties

        #region

        public MonthEndAdjustViewModel(ISettlementRepository repository) {
            __repository = repository;
            YearMthCommand = new RelayCommand(OnYearMthCommand);
        }

        #endregion

        #region getters and setters

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowDropDownComp = false;
                    _UcCompanyVM.IsShowCage = false;
                    _UcCompanyVM.IsShowComp = false;
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowAllLocation = true;
                    UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;
                    _UcCompanyVM.wLocationText = Lang.txtArea;
                }
                return _UcCompanyVM;
            }
        }

        private ObservableCollection<RateCheckList> _RateCheckLst;
        public ObservableCollection<RateCheckList> RateCheckLst { get { return _RateCheckLst; } set { Set(() => RateCheckLst, ref _RateCheckLst, value); } }

        private string _wYearMth = LoginInfo.wYearMth;
        public string wYearMth { get { return _wYearMth; } set { Set(() => wYearMth, ref _wYearMth, value); } }

        private bool _wIsChecked;
        public bool wIsChecked { get { return _wIsChecked; } set { Set(() => wIsChecked, ref _wIsChecked, value); } }

        //private string _wDisplay = "Y";
        //public string wDisplay { get { return _wDisplay; } set { Set(() => wDisplay, ref _wDisplay, value); } }

        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }
        #endregion

        #region ICommand
        public ICommand YearMthCommand { get; set; }

        #endregion ICommand

        #region public functions

        public override void Set_ViewModel() {
            this.TitleName = Lang.typeMonthEndAdjust_Core;
            FunctionCd = ViewModelCode.MONTHENDADJUST;
            //@@ModuleTitle = Lang.typeMonthEndAdjust_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadCompRate();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            //重置按鈕
            wYearMth = LoginInfo.wYearMth;
            wIsChecked = false;
            UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(x => x.wLocation == Share.Global.LoginInfo.wLocation).FirstOrDefault();
            base.Run_ResetCommand();
        }

        public override void Run_ExportCommand() {
            ExportData();
            base.Run_ExportCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<RateCheckList>(pListView);
        //}


        #endregion public functions

        #region private functions

        private void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_UcCompanyVM.SelectedLocation != null) {
                __locationGrp = _UcCompanyVM.SelectedLocation.wLocationGrp;
                //wDisplay = __locationGrp != "philip02" && __locationGrp != "" && __locationGrp != "mac01" ? "N" : "Y";
                HideColumns = __locationGrp != "philip02" && __locationGrp != "" && __locationGrp != "mac01" ? "2" : "";
                LoadCompRate();
            }

        }

        private void OnYearMthCommand() {
            if (_UcCompanyVM.SelectedLocation != null && wYearMth != null && wYearMth.Length == 6) {
                __locationGrp = _UcCompanyVM.SelectedLocation.wLocationGrp;
                //wDisplay = __locationGrp != "philip02" && __locationGrp != "" && __locationGrp != "mac01" ? "N" : "Y";
                HideColumns = __locationGrp != "philip02" && __locationGrp != "" && __locationGrp != "mac01" ? "2" : "";
                LoadCompRate();
            }
        }
        private async void LoadCompRate() {
            try {
                IsBusy = true;
                GetCompRateByLineGrpRt _rt = new GetCompRateByLineGrpRt() { pLineGrp = LoginInfo.wLineGrp, pLocationGrp = __locationGrp, pYearMth = wYearMth };
                GetCompRateByLineGrpRp _u = await __repository.GetCompRateByLineGrp(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        List<RateCheckList> _temp = new List<RateCheckList>();
                        __CompRateLst = _u.wLst.OrderBy(q => q.wDrinkGrp).ThenBy(q => q.wSortSeq).ToList();
                        foreach (var _data in __CompRateLst) {
                            //_temp.Add(new RateCheckList { isChecked = true, wCompCName = _data.wCompShortName, wCompCommRate = (int)_data.wCommRate, wDisplayType = _data.wDisplayType, wChipCode = _data.wChipCode, wCurrCode = _data.wCurrCode, wPlayType = _data.wPlayType });
                            _temp.Add(new RateCheckList {
                                isChecked = true,
                                wCompCName = _data.wCageShortName,
                                wCompCommRate = (int)_data.wCommRate,
                                wCompDrinkRate = (int)_data.wDrinkRate,
                                wCompRewardsCommRate = (int)_data.wRewardsCommRate,
                                wDisplayType = _data.wDisplayType,
                                //wChipCode = _data.wChipCode,
                                wCurrCode = _data.wCurrCode,
                                //wPlayType = _data.wPlayType
                            });
                        }
                        RateCheckLst = new ObservableCollection<RateCheckList>(_temp);
                    } else {
                        if (RateCheckLst != null) {
                            RateCheckLst.Clear();
                        }
                        if (__CompRateLst != null) {
                            __CompRateLst.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void ExportData() {
            string _actionDesc = Lang.typeMonthEndAdjust_Core + ", ";
            /*
            Dictionary<string, object> _pValueLst = new Dictionary<string, object>();
            _pValueLst.Add(Lang.wYearMth, wYearMth);
            _pValueLst.Add(Lang.txtArea, (UcCompanyVM.SelectedLocation == null) ? "" : UcCompanyVM.SelectedLocation.wLocationGrp);
            _pValueLst.Add(Lang.txtDisplayTryRun, wIsChecked);
             */
            _actionDesc += Lang.wYearMth + ":" + wYearMth + ",";
            _actionDesc += Lang.txtArea + ((UcCompanyVM.SelectedLocation == null) ? "" : UcCompanyVM.SelectedLocation.wLocationGrp);
            _actionDesc += Lang.txtDisplayTryRun + ":" + (wIsChecked ? Lang.txtStatusYes : Lang.txtStatusNo);
            WriteUserEnquiryLogRt _rt = new WriteUserEnquiryLogRt() {
                pRecordType = "REPORT",
                pComputerName = LoginInfo.wMachineName,
                pMacAddress = "",
                pAgentCodeIn = "",
                pPage = FunctionCd,
                pPageName = Lang.ResourceManager.GetString("type" + FunctionCd + "_Core"),
                pAction = "Read",
                pImgType = "",
                pCompNo = LoginInfo.wCompNo,
                pUserRID = base.UpdateUserRid ?? 0,
                pActionDesc = _actionDesc
            };
            string _u = await __repository.WriteUserEnquiryLog(_rt);
            if (_u != "OK") {
                ShowMessage(DialogType.Information, Lang.global_MsgErrForWriteUserEnquiryLog + "\n" + _u);
            }
            string __params = "4,";

            if (!string.IsNullOrEmpty(__params) && !string.IsNullOrEmpty(wYearMth) && RateCheckLst != null) {
                string __reportName = "RMTEADJREPFORACRPT";
                string _compRateList = "";
                foreach (var item in RateCheckLst.Where(w => w.isChecked == true)) {
                    //_compRateList += item.wCompCName + "|" + item.wChipCode + "|" + item.wCurrCode + "|" + item.wPlayType + "|" + item.wCompCommRate + "|" + item.wCompDrinkRate + "|" + item.wCompRewardsCommRate + ";";
                    _compRateList += item.wCompCName + "|" + item.wCurrCode + "|" + item.wCompCommRate + "|" + item.wCompDrinkRate + "|" + item.wCompRewardsCommRate + ";";
                }
                if (!string.IsNullOrEmpty(_compRateList)) {
                    _compRateList = _compRateList.Substring(0, _compRateList.Length - 1);
                }
                string strExt = "";
                strExt = String.Format("pReport={0}&pYearMth={1}&pParams={2}&pRateCheckList={3}&pLineGrp={4}&pLocationGrp={5}&pIsTryRun={6}",
                                        __reportName, wYearMth, __params, _compRateList, LoginInfo.wLineGrp, __locationGrp,
                                        (_wIsChecked ? "Y" : "N"));
                Call_ExcelExport(strExt, base.FunctionCd);
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
        }


        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            GetExcelExportRp _grp = new GetExcelExportRp();

            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);

                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    this.IsBusy = true;
                    SetTaskInProgress(true, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, null, "", "", null);
                    _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new RollsMary.Share.Helper.CustomException(Lang.global_msgNoRecord);
                        }

                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (RollsMary.Share.Helper.CustomException _ce) {
                _isNoData = true;
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                _isNoData = true;
                throw ex;
            } finally {
                this.IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Excel", _taskKey, Utils.GetLangByKey("type" + pFunctionCd + "_Report"), true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.EXPORT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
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
        //RMTEADJREPFORACRPT
        #endregion
    }

    public class RateCheckList {
        public string rowId { get; set; }
        public bool isChecked { get; set; }
        public string wCompCName { get; set; }
        public string wDisplayType { get; set; }
        //public string wChipCode { get; set; }
        public string wCurrCode { get; set; }
        //public string wPlayType { get; set; }
        public int wCompCommRate { get; set; }
        public int wCompDrinkRate { get; set; }

        public int wCompRewardsCommRate { get; set; }

        public RateCheckList() {
            isChecked = false;
        }
    }
}
