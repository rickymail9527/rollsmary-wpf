using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Provider;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {

    [ComVisibleAttribute(true)]
    public class CallFromWebBroswer {

        public delegate void GPSHandler(decimal plng, decimal plat, decimal pradius);

        public static event GPSHandler GPSChanged;

        public void UpdateServiceCounterGPSCoverage(object plng, object plat, object pradius) {

            GPSChanged.Invoke(decimal.Parse(plng.ToString()), decimal.Parse(plat.ToString()), decimal.Parse(pradius.ToString()));
        }

    }

    public class CompanyGPSViewModel : MvvmObserver {

        public CallFromWebBroswer objCallFromWebBroswer = new CallFromWebBroswer();
        public CompanyGPSViewModel() {
            Messenger.Default.Unregister("CallFromWebBroswer");

            CallFromWebBroswer.GPSChanged -= OnGPSChanged;
            CallFromWebBroswer.GPSChanged += OnGPSChanged;
        }


        private void OnGPSChanged(decimal plng, decimal plat, decimal pradius) {
            if (pRecord != null) {
                pRecord.wLongitude = plng;
                pRecord.wLatitude = plat;
                pRecord.wRadius = pradius;
            }
        }

        #region CLEANUP
        public override void Cleanup() {

            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            base.Cleanup();

            Messenger.Default.Unregister("CallFromWebBroswer");
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompanyGPSViewModel>(TypeKey);
        }
        #endregion

        #region PRIVATE VARIABLES
        private MasterRepository _repository = new MasterRepository();
        private WebBrowser __webBrowser;
        private List<GetCompanyGPSLstResult> __companyGPSLstDataHistory;
        GetCompanyGPSLstResult pRecord;
        #endregion

        #region PROPERTY
        private ObservableCollection<GetCompanyGPSLstResult> __companyGPSLstData;
        public ObservableCollection<GetCompanyGPSLstResult> CompanyGPSLstData {
            get { return __companyGPSLstData; }
            set { Set(() => CompanyGPSLstData, ref __companyGPSLstData, value); }
        }

        private string __WebAddress;
        public string WebAddress {
            get { return __WebAddress; }
            set { Set(() => WebAddress, ref __WebAddress, value); }
        }

        private bool __isAdd;
        public bool IsAdd {
            get { return __isAdd; }
            set { Set(() => IsAdd, ref __isAdd, value); }
        }

        private ObservableCollection<Option> __companyLst;
        public ObservableCollection<Option> CompanyLst {
            get { return __companyLst; }
            private set {
                if (this.SetValue(ref __companyLst, value)) {
                    this.CompanyLstProvider = new CompanyLstProvider(value);
                }
            }
        }

        private CompanyLstProvider __companyLstProvider;
        public CompanyLstProvider CompanyLstProvider {
            get { return __companyLstProvider; }
            private set { this.SetValue(ref __companyLstProvider, value); }
        }

        private Option __selectedCompany;
        public Option SelectedCompany {
            get { return __selectedCompany; }
            set {
                if (this.SetValue(ref __selectedCompany, value, value != null) && value != null) {
                    this.UcPagerVM.PageNum = 1;
                    this.LoadData();
                }
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 10 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }
        #endregion

        #region ICOMMAND

        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_selectionChangedCommand == null) {
                    _selectionChangedCommand = new RelayCommand<object>((param) => ShowRecordMap(param));
                }
                return _selectionChangedCommand;
            }
        }
        private ICommand __sortCommand;
        public ICommand SortCommand {
            get { return __sortCommand ?? (__sortCommand = new RelayCommand<object>(param => this.Sort(param))); }
        }
        #endregion

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPANYGPS;
            ModuleTitle = "COMPANYGPS";
            TitleName = Lang.typeCOMPANYGPS_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            this.Set_CommandEnable(CommandLst.DelCommand, false);
            this.Set_CommandEnable(CommandLst.SaveCommand, false);


            loadMap();
            LoadData();
            LoadCompanyData();
            base.Preload();
            IsDirty = false;

        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "UPDATE":
                    OnSaveCompanyData(pParam.bData as GetCompanyGPSLstResult);
                    break;

                case "DELETE":
                    OnDeleteCompanyData(pParam.bData as GetCompanyGPSLstResult);
                    break;
            }
        }

        #endregion

        #region  PRIVATE FUNCTIONS
        private async void LoadData() {
            GetCompanyGPSLstRp _u = await _repository.GetCompanyGPSLst(new GetCompanyGPSLstRt() {
                pCompanyRid = (this.SelectedCompany?.Title == Lang.txtAllCompanyTitle || this.SelectedCompany == null) ? 0 : (long)(this.SelectedCompany.KeyID),
                bPageNum = UcPagerVM.PageNum,
                bPageSize = UcPagerVM.PageSize
            });

            if (_u.msg == "OK") {
                GetCompanyGPSLstResult[] _lst = _u.wLst;
                CompanyGPSLstData = new ObservableCollection<GetCompanyGPSLstResult>(_lst);
                foreach (var item in CompanyGPSLstData) {
                    if (item.RowID > 0) {
                        item.IsButtonVisible = true;
                    }
                }

                __companyGPSLstDataHistory = _lst.Select(x => {
                    var item = new GetCompanyGPSLstResult();
                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    return item;
                }).ToList();

                UcPagerVM.RecordCount = _lst.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

        }
        private async void LoadCompanyData() {
            GetCompanyRp _u = await _repository.GetCompany(new GetCompanyRt() { pLocation = null, pCName = null, bPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });
            if (_u.msg == "OK") {
                GetCompanyResult[] _lst = _u.wLst;
                var _scLst = new ObservableCollection<Option> { new Option { Key = string.Empty, KeyID = 0, Title = Lang.txtAllCompanyTitle } };
                if (_u?.wLst?.Length > 0) {
                    _scLst.AddRange(_u.wLst.Where(obj => obj.wStatus == 'A')?.Select(item => new Option { Key = item.RowID.ToString(), KeyID = item.RowID, Title = item.wCName }).OrderBy(item => item.Key).ThenBy(item => item.Title));
                }

                this.CompanyLst = _scLst;
                this.SelectedCompany = this.CompanyLst?.FirstOrDefault();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

        }

        private void loadMap() {

            //以下是測試單條記錄顯示地圖
            string sEndPoint = SysInfo.STR_ENDPOINT;
            if (sEndPoint.EndsWith(@"Services/")) {
                sEndPoint = sEndPoint.Substring(0, sEndPoint.Length - 9);
            }

            WebAddress = sEndPoint + @"HTMLPage/CompanyGPSCoverageMap.html";
        }

        private void ShowRecordMap(object param) {

            GetCompanyGPSLstResult obj = param as GetCompanyGPSLstResult;

            if (obj != null && CompanyGPSLstData != null) {
                if (CompanyGPSLstData.FirstOrDefault(item => item.IsEdit == true) != null) {
                    ShowMessage(DialogType.Caution, Lang.msg_saveCompanyGPSRecordFirst);
                    return;
                }
                CompanyGPSLstData.Where(item => item.RowID == obj.RowID && item.wCompanyRid == obj.wCompanyRid)?.Foreach(item => item.IsSelectedServiceCounter = true);
                CompanyGPSLstData.Where(item => item.RowID != obj.RowID || item.wCompanyRid != obj.wCompanyRid)?.Foreach(item => item.IsSelectedServiceCounter = false);
            }
            if (obj != null && ValidateData(obj)) {
                string[,] arr = { { obj.wName, obj.wLongitude.ToString(), obj.wLatitude.ToString(), obj.wRadius.ToString() } };

                __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });

                __webBrowser?.InvokeScript("goToFirstZoom", new object[] { arr[0, 1], arr[0, 2] });

                for (int i = 0; i < arr.Length / 4; i++) {
                    __webBrowser?.InvokeScript("showCircleForServiceCounter", new object[] { arr[i, 0], arr[i, 1], arr[i, 2], arr[i, 3] });
                }
            }

        }

        private bool ValidateData(GetCompanyGPSLstResult record) {
            if (record != null) {
                if (string.IsNullOrWhiteSpace(record.wName)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCOMPANYGPS_Core, " " + Lang.wName)));
                    return false;
                } else if (!Regex.IsMatch(record.wLongitude.ToString(), @"^\-?[1-9]\d*(?:\.\d+)?$") || record.wLongitude > 180 || record.wLongitude < -180) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeCOMPANYGPS_Core, " " + Lang.wLongitude)));
                    return false;
                } else if (!Regex.IsMatch(record.wLatitude.ToString(), @"^\-?[1-9]\d*(?:\.\d+)?$") || record.wLatitude > 90 || record.wLatitude < -90) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeCOMPANYGPS_Core, " " + Lang.wLatitude)));
                    return false;
                } else if (!Regex.IsMatch(record.wRadius.ToString(), @"^\-?[1-9]\d*(?:\.\d+)?$") || record.wRadius <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeCOMPANYGPS_Core, " " + Lang.wRadius)));
                    return false;
                }
            } else {
                return false;
            }

            return true;
        }

        private void OnSaveCompanyData(GetCompanyGPSLstResult result) {
            try {
                List<SetCompanyGPSResult> list = new List<SetCompanyGPSResult>();
                list.Add(
                    new SetCompanyGPSResult {
                        RowID = (long)(result.RowID ?? 0),
                        wName = result.wName,
                        wCompanyRid = (long)result.wCompanyRid,
                        wLatitude = (decimal)result.wLatitude,
                        wLongitude = (decimal)result.wLongitude,
                        wRadius = (decimal)result.wRadius,
                        wStatus = 'A',
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wCrtBy = (long)(result.wCrtBy ?? base.UpdateUserRid ?? 0),
                        wCrtDt = (result.wCrtDt ?? DateTime.Now),
                        wUpdDt = DateTime.Now,

                    });

                SetCompanyGPSRt rt = new SetCompanyGPSRt();
                var _actionType = (long)(list?.FirstOrDefault().RowID ?? 0) > 0 ? 'U' : 'I';
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = _actionType;
                rt.bMainCompNo = LoginInfo.wCompMainNo;

                var _rp = _repository.SetCompanyGPS(rt, _actionType == 'U' ? ActionType.UPDATE : ActionType.INSERT);
                if (_rp?.msg == "OK") {
                    LoadData();
                    pRecord.IsEdit = false;
                    IsAdd = false;
                    __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });
                    ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.typeCOMPANYGPS_Core, Lang.Msg_SaveSuccess));
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCOMPANYGPS_Core, ParamIn.bActionType.ToString(), _rp?.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCOMPANYGPS_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        private void OnDeleteCompanyData(GetCompanyGPSLstResult result) {
            try {
                List<SetCompanyGPSResult> list = new List<SetCompanyGPSResult>();
                list.Add(
                    new SetCompanyGPSResult {
                        RowID = (long)result.RowID,
                        wName = result.wName,
                        wCompanyRid = (long)result.wCompanyRid,
                        wLatitude = (decimal)result.wLatitude,
                        wLongitude = (decimal)result.wLongitude,
                        wRadius = (decimal)result.wRadius,
                        wStatus = 'T',
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wCrtBy = (long)(result.wCrtBy ?? base.UpdateUserRid ?? 0),
                        wCrtDt = (result.wCrtDt ?? DateTime.Now),
                        wUpdDt = DateTime.Now,

                    });

                SetCompanyGPSRt rt = new SetCompanyGPSRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;

                var _rp = _repository.SetCompanyGPS(rt, ActionType.DELETE);
                if (_rp?.msg == "OK") {
                    LoadData();
                    __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });
                    ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.typeCOMPANYGPS_Core, Lang.Msg_SaveSuccess));
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCOMPANYGPS_Core, ParamIn.bActionType.ToString(), _rp?.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCOMPANYGPS_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.LoadData();
                    break;
            }
        }

        #region Sort Lst
        private void Sort(object param) {
            if (param != null) {
                var propertyName = (string)param.GetType().GetProperty("PropertyName").GetValue(param);
                var direction = (ListSortDirection)param.GetType().GetProperty("Direction").GetValue(param);
                this.Sort(propertyName, direction);
            }
        }

        private void Sort(string propertyName, ListSortDirection direction) {
            if (!string.IsNullOrWhiteSpace(propertyName)) {
                if (direction == ListSortDirection.Ascending) {
                    var sortLst = CompanyGPSLstData.Where(item => item.wCompanyRid > 0).OrderBy(item => item.wCompanyRid).ThenBy(item => item.GetType().GetProperty(propertyName).GetValue(item) as IComparable).ToArray();

                    this.CompanyGPSLstData.Remove(item => item.wCompanyRid > 0);
                    this.CompanyGPSLstData.AddRange(sortLst);

                } else {
                    var sortLst = CompanyGPSLstData.Where(item => item.wCompanyRid > 0).OrderBy(item => item.wCompanyRid).ThenByDescending(item => item.GetType().GetProperty(propertyName).GetValue(item) as IComparable).ToArray();

                    this.CompanyGPSLstData.Remove(item => item.wCompanyRid > 0);
                    this.CompanyGPSLstData.AddRange(sortLst);

                }
            }
        }
        #endregion

        #endregion

        #region  PUBLIC FUNCTIONS
        public void WebBrowser_Loaded(object sender, RoutedEventArgs e) {
            __webBrowser = sender as WebBrowser;
        }
        public void WebBrowserLoadCompleted() {
            IsBusy = false;
        }
        public void SelectedCompanyChanged(string text) {
            if (this.SelectedCompany == null) {
                var company = string.IsNullOrWhiteSpace(text) ? null : this.CompanyLstProvider?.ItemsSource?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedCompany = company == null ? this.CompanyLstProvider?.ItemsSource?.FirstOrDefault() : company;
            }
        }

        public void CreateRecord(GetCompanyGPSLstResult pRecord) {
            IsAdd = true;
            if (CompanyGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true) != null) {
                ShowMessage(DialogType.Caution, Lang.msg_saveCompanyGPSRecordFirst);
                return;
            }

            if (pRecord != null) {
                var _record = new GetCompanyGPSLstResult() {
                    IsEdit = true,
                    IsButtonVisible = true,
                    wCompanyRid = pRecord.wCompanyRid,
                    wCompanyName = pRecord.wCompanyName,
                    wStatus = 'A',
                    wLongitude = (decimal)113.5609,
                    wLatitude = (decimal)22.1910,
                    wRadius = (decimal)500.0000
                };

                var _exitRecord = this.CompanyGPSLstData.FirstOrDefault(obj => obj.wCompanyRid == pRecord.wCompanyRid && obj.RowID == null);
                if (_exitRecord != null) {
                    this.pRecord = pRecord;
                    _exitRecord.IsEdit = true;
                    _exitRecord.IsButtonVisible = true;
                    _exitRecord.wLongitude = (decimal)113.5609;
                    _exitRecord.wLatitude = (decimal)22.1910;
                    _exitRecord.wRadius = (decimal)500.0000;

                } else {
                    this.pRecord = _record;
                    this.CompanyGPSLstData.Insert(0, _record);
                }

            }
        }

        public void EditRecord(GetCompanyGPSLstResult pRecord) {
            if (CompanyGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true && obj.RowID != pRecord.RowID) != null) {
                ShowMessage(DialogType.Caution, Lang.msg_saveCompanyGPSRecordFirst);
                return;
            }

            this.pRecord = pRecord;
            GetCompanyGPSLstResult result = pRecord;
            if (ValidateData(result)) {
                CompanyGPSLstData?.Foreach(obj => obj.IsSelectedServiceCounter = false);
                pRecord.IsEdit = true;

                __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });

                List<GetCompanyGPSLstResult> _result = __companyGPSLstDataHistory.Where(obj => obj.wCompanyRid == result.wCompanyRid && obj.RowID > 0 && obj.RowID != result.RowID).ToList();
                if (_result.Count() > 0) {

                    var _count = _result.Count();
                    string[,] arr = new string[_count, 4];

                    for (int i = 0; i < _count; i++) {
                        arr[i, 0] = _result[i].wName;
                        arr[i, 1] = _result[i].wLongitude.ToString();
                        arr[i, 2] = _result[i].wLatitude.ToString();
                        arr[i, 3] = _result[i].wRadius.ToString();
                    }

                    for (int i = 0; i < arr.Length / 4; i++) {
                        __webBrowser?.InvokeScript("showCircleForServiceCounter", new object[] { arr[i, 0], arr[i, 1], arr[i, 2], arr[i, 3] });
                    }
                }

                __webBrowser?.InvokeScript("changeCircle", new object[] { result.wName, result.wLongitude, result.wLatitude, result.wRadius, false });
            }
        }
        public void RadiusChanged(string pRadius) {
            if (string.IsNullOrWhiteSpace(pRadius)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeCOMPANYGPS_Core, " " + Lang.wRadius)));
                return;
            }
            GetCompanyGPSLstResult _record = CompanyGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true);
            if (_record != null) {
                __webBrowser?.InvokeScript("changeCircle", new object[] { _record.wName, _record.wLongitude, _record.wLatitude, Convert.ToDecimal(pRadius), true });
            }
        }
        public void LatitudeChanged(string pLatitude) {
            if (string.IsNullOrWhiteSpace(pLatitude)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeCOMPANYGPS_Core, " " + Lang.wLatitude)));
                return;
            }
            GetCompanyGPSLstResult _record = CompanyGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true);
            if (_record != null) {
                __webBrowser?.InvokeScript("changeCircle", new object[] { _record.wName, _record.wLongitude, Convert.ToDecimal(pLatitude), _record.wRadius, true });
            }
        }
        public void LongitudeChanged(string pLongitude) {
            if (string.IsNullOrWhiteSpace(pLongitude)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeCOMPANYGPS_Core, " " + Lang.wLongitude)));
                return;
            }
            GetCompanyGPSLstResult _record = CompanyGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true);
            if (_record != null) {
                __webBrowser?.InvokeScript("changeCircle", new object[] { _record.wName, Convert.ToDecimal(pLongitude), _record.wLatitude, _record.wRadius, true });
            }
        }

        public void CancelEditRecord(GetCompanyGPSLstResult pRecord) {

            if (pRecord != null) {
                // 恢復顯示舊數據
                IsAdd = false;

                var _exitRecord = this.__companyGPSLstDataHistory?.FirstOrDefault(item => item.RowID > 0 && item.wCompanyRid == pRecord.wCompanyRid);
                if (_exitRecord != null && (pRecord.RowID == null || pRecord.RowID <= 0)) {
                    this.CompanyGPSLstData.Remove(pRecord);
                    __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });
                    return;
                }

                var historyRecord = this.__companyGPSLstDataHistory?.FirstOrDefault(item => item.RowID == pRecord.RowID && item.wCompanyRid == pRecord.wCompanyRid);
                if (historyRecord != null) {
                    string oldValue = JsonConvert.SerializeObject(historyRecord);
                    string newValue = JsonConvert.SerializeObject(pRecord);
                    bool isCancelled = oldValue == newValue ? true : MessageBox.Show(Lang.global_MsgAskConfirmSave, Lang.global_txtAskConfirm, MessageBoxButton.YesNo) != MessageBoxResult.Yes;

                    if (isCancelled) {
                        RollsMary.Share.Utils.CopyClassProperties(historyRecord, ref pRecord);
                        if (pRecord.RowID > 0)
                            pRecord.IsButtonVisible = true;
                    } else {
                        this.SaveRecord(pRecord);
                    }
                }
            }
            __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });
        }

        public void SaveRecord(GetCompanyGPSLstResult pRecord) {

            GetCompanyGPSLstResult result = pRecord;

            if (ValidateData(result)) {
                //判斷是否存在重複的坐標數據
                if (__companyGPSLstDataHistory?.FirstOrDefault(obj => obj.RowID > 0 && obj.wCompanyRid == result.wCompanyRid && obj.wRadius == result.wRadius && obj.wLatitude == result.wLatitude && obj.wLongitude == result.wLongitude) != null) {
                    ShowMessage(DialogType.Caution, Lang.global_msgCompanyGPSRecordExist);
                    return;
                }
                Check_ActionCodeProcess("UPDATE", new ModelBase() { bData = result }, "COMPANYGPS");
            }
        }

        public void DeleteRecord(GetCompanyGPSLstResult pRecord) {
            try {
                if (CompanyGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true) != null) {
                    ShowMessage(DialogType.Caution, Lang.msg_saveCompanyGPSRecordFirst);
                    return;
                }

                GetCompanyGPSLstResult result = pRecord;

                if (ValidateData(result)) {
                    CompanyGPSLstData?.Foreach(obj => obj.IsSelectedServiceCounter = false);
                    Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "COMPANYGPS");
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCOMPANYGPS_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        public void ShowCompanyMap(long pCompanyRid) {
            __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });

            if (pCompanyRid <= 0)
                return;
            List<GetCompanyGPSLstResult> _result = __companyGPSLstDataHistory.Where(obj => obj.wCompanyRid == pCompanyRid && obj.RowID > 0).ToList();
            if (IsAdd) {
                CompanyGPSLstData?.Foreach(obj => obj.IsSelectedServiceCounter = false);

                var _count = _result.Count();
                if (_count > 0) {
                    string[,] arr = new string[_count, 4];

                    for (int i = 0; i < _count; i++) {
                        arr[i, 0] = _result[i].wName;
                        arr[i, 1] = _result[i].wLongitude.ToString();
                        arr[i, 2] = _result[i].wLatitude.ToString();
                        arr[i, 3] = _result[i].wRadius.ToString();
                    }
                    for (int i = 0; i < arr.Length / 4; i++) {
                        __webBrowser?.InvokeScript("showCircleForServiceCounter", new object[] { arr[i, 0], arr[i, 1], arr[i, 2], arr[i, 3] });
                    }
                }
                __webBrowser?.InvokeScript("changeCircle", new object[] { "", "113.5609", "22.1910", "500.0000", false });
            } else {
                if (_result.Count() <= 0) {
                    return;
                } else {
                    if (CompanyGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true) != null) {
                        ShowMessage(DialogType.Caution, Lang.msg_saveCompanyGPSRecordFirst);
                        return;
                    }
                    CompanyGPSLstData.Where(obj => obj.wCompanyRid == pCompanyRid && obj.RowID > 0)?.Foreach(obj => obj.IsSelectedServiceCounter = true);
                    CompanyGPSLstData.Where(obj => obj.wCompanyRid != pCompanyRid)?.Foreach(obj => obj.IsSelectedServiceCounter = false);

                    var _count = _result.Count();
                    string[,] arr = new string[_count, 4];

                    for (int i = 0; i < _count; i++) {
                        arr[i, 0] = _result[i].wName;
                        arr[i, 1] = _result[i].wLongitude.ToString();
                        arr[i, 2] = _result[i].wLatitude.ToString();
                        arr[i, 3] = _result[i].wRadius.ToString();
                    }

                    __webBrowser?.InvokeScript("goToFirstZoom", new object[] { arr[0, 1], arr[0, 2] });

                    for (int i = 0; i < arr.Length / 4; i++) {
                        __webBrowser?.InvokeScript("showCircleForServiceCounter", new object[] { arr[i, 0], arr[i, 1], arr[i, 2], arr[i, 3] });
                    }
                }
            }
        }
        #endregion

    }
}