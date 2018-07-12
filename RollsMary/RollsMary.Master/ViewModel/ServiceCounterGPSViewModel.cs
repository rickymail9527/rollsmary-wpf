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

    public class ServiceCounterGPSViewModel : MvvmObserver {

        public CallFromWebBroswer objCallFromWebBroswer = new CallFromWebBroswer();
        public ServiceCounterGPSViewModel() {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterGPSViewModel>(TypeKey);
        }
        #endregion

        #region PRIVATE VARIABLES
        private MasterRepository _repository = new MasterRepository();
        private WebBrowser __webBrowser;
        private List<GetServiceCounterGPSLstResult> __serviceCounterGPSLstDataHistory;
        GetServiceCounterGPSLstResult pRecord;
        #endregion

        #region PROPERTY
        private ObservableCollection<GetServiceCounterGPSLstResult> __serviceCounterGPSLstData;
        public ObservableCollection<GetServiceCounterGPSLstResult> ServiceCounterGPSLstData {
            get { return __serviceCounterGPSLstData; }
            set { Set(() => ServiceCounterGPSLstData, ref __serviceCounterGPSLstData, value); }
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

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            private set {
                if (this.SetValue(ref __serviceCounterLst, value)) {
                    this.ServiceCounterProvider = new ServiceCounterProvider(value);
                }
            }
        }

        private ServiceCounterProvider __serviceCounterProvider;
        public ServiceCounterProvider ServiceCounterProvider {
            get { return __serviceCounterProvider; }
            private set { this.SetValue(ref __serviceCounterProvider, value); }
        }

        private Option __selectedServiceCounter;
        public Option SelectedServiceCounter {
            get { return __selectedServiceCounter; }
            set {
                if (this.SetValue(ref __selectedServiceCounter, value, value != null) && value != null) {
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
            FunctionCd = ViewModelCode.SERVICECOUNTERGPS;
            ModuleTitle = "SERVICECOUNTERGPS";
            TitleName = Lang.typeSERVICECOUNTERGPS_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            this.Set_CommandEnable(CommandLst.DelCommand, false);
            this.Set_CommandEnable(CommandLst.SaveCommand, false);


            loadMap();
            LoadData();
            LoadServiceCounterData();
            base.Preload();
            IsDirty = false;

        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "UPDATE":
                    OnSaveServiceCounterData(pParam.bData as GetServiceCounterGPSLstResult);
                    break;

                case "DELETE":
                    OnDeleteServiceCounterData(pParam.bData as GetServiceCounterGPSLstResult);
                    break;
            }
        }

        #endregion

        #region  PRIVATE FUNCTIONS
        private async void LoadData() {
            GetServiceCounterGPSLstRp _u = await _repository.GetServiceCounterGPSLst(new GetServiceCounterGPSLstRt() {
                pServiceCounterRid = (this.SelectedServiceCounter?.Title == Lang.txtAllServiceCounterTitle || this.SelectedServiceCounter == null) ? 0 : (long)(this.SelectedServiceCounter.KeyID),
                bPageNum = UcPagerVM.PageNum,
                bPageSize = UcPagerVM.PageSize
            });

            if (_u.msg == "OK") {
                GetServiceCounterGPSLstResult[] _lst = _u.wLst;
                ServiceCounterGPSLstData = new ObservableCollection<GetServiceCounterGPSLstResult>(_lst);
                foreach (var item in ServiceCounterGPSLstData) {
                    if (item.RowID > 0) {
                        item.IsButtonVisible = true;
                    }
                }

                __serviceCounterGPSLstDataHistory = _lst.Select(x => {
                    var item = new GetServiceCounterGPSLstResult();
                    RollsMary.Share.Utils.CopyClassProperties(x, ref item);
                    return item;
                }).ToList();

                UcPagerVM.RecordCount = _lst.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

        }
        private async void LoadServiceCounterData() {
            GetServiceCounterRp _u = await _repository.GetServiceCounterAsync(new GetServiceCounterRt() { pDefaultHotelCode = "", pRegion = "", pName = "", pStatus = 'A', bIp = LoginInfo.wCurrentIp });
            if (_u.msg == "OK") {
                GetServiceCounterResult[] _lst = _u.wLst;
                var _scLst = new ObservableCollection<Option> { new Option { Key = string.Empty, KeyID = 0, Title = Lang.txtAllServiceCounterTitle } };
                if (_u?.wLst?.Length > 0) {
                    _scLst.AddRange(_u?.wLst?.Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName }).OrderBy(item => item.Key).ThenBy(item => item.Title));
                }

                this.ServiceCounterLst = _scLst;
                this.SelectedServiceCounter = this.ServiceCounterLst?.FirstOrDefault();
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

            WebAddress = sEndPoint + @"HTMLPage/SetServiceCounterGPSCoverageMap.html";
        }

        private void ShowRecordMap(object param) {

            GetServiceCounterGPSLstResult obj = param as GetServiceCounterGPSLstResult;

            if (obj != null && ServiceCounterGPSLstData != null) {
                if (ServiceCounterGPSLstData.FirstOrDefault(item => item.IsEdit == true) != null) {
                    ShowMessage(DialogType.Caution, Lang.msg_saveServiceCounterGPSRecordFirst);
                    return;
                }
                ServiceCounterGPSLstData.Where(item => item.RowID == obj.RowID && item.wServiceCounterRid == obj.wServiceCounterRid)?.Foreach(item => item.IsSelectedServiceCounter = true);
                ServiceCounterGPSLstData.Where(item => item.RowID != obj.RowID || item.wServiceCounterRid != obj.wServiceCounterRid)?.Foreach(item => item.IsSelectedServiceCounter = false);
            }
            if (obj != null && ValidateData(obj)) {
                string[,] arr = { { obj.wName, obj.wLongitude.ToString(), obj.wLatitude.ToString(), obj.wRadius.ToString() } };

                __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });

                for (int i = 0; i < arr.Length / 4; i++) {
                    __webBrowser?.InvokeScript("showCircleForServiceCounter", new object[] { arr[i, 0], arr[i, 1], arr[i, 2], arr[i, 3] });
                }
            }

        }

        private bool ValidateData(GetServiceCounterGPSLstResult record) {
            if (record != null) {
                if (string.IsNullOrWhiteSpace(record.wName)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeSERVICECOUNTERGPS_Core, " " + Lang.wName)));
                    return false;
                } else if (!Regex.IsMatch(record.wLongitude.ToString(), @"^\-?[1-9]\d*(?:\.\d+)?$") || record.wLongitude > 180 || record.wLongitude < -180) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeSERVICECOUNTERGPS_Core, " " + Lang.wLongitude)));
                    return false;
                } else if (!Regex.IsMatch(record.wLatitude.ToString(), @"^\-?[1-9]\d*(?:\.\d+)?$") || record.wLatitude > 90 || record.wLatitude < -90) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeSERVICECOUNTERGPS_Core, " " + Lang.wLatitude)));
                    return false;
                } else if (!Regex.IsMatch(record.wRadius.ToString(), @"^\-?[1-9]\d*(?:\.\d+)?$") || record.wRadius <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.typeSERVICECOUNTERGPS_Core, " " + Lang.wRadius)));
                    return false;
                }
            } else {
                return false;
            }

            return true;
        }

        private void OnSaveServiceCounterData(GetServiceCounterGPSLstResult result) {
            try {
                List<SetServiceCounterGPSResult> list = new List<SetServiceCounterGPSResult>();
                list.Add(
                    new SetServiceCounterGPSResult {
                        RowID = (long)(result.RowID ?? 0),
                        wName = result.wName,
                        wServiceCounterRid = (long)result.wServiceCounterRid,
                        wLatitude = (decimal)result.wLatitude,
                        wLongitude = (decimal)result.wLongitude,
                        wRadius = (decimal)result.wRadius,
                        wStatus = 'A',
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wCrtBy = (long)(result.wCrtBy ?? base.UpdateUserRid ?? 0),
                        wCrtDt = (result.wCrtDt ?? DateTime.Now),
                        wUpdDt = DateTime.Now,

                    });

                SetServiceCounterGPSRt rt = new SetServiceCounterGPSRt();
                var _actionType = (long)(list?.FirstOrDefault().RowID ?? 0) > 0 ? 'U' : 'I';
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = _actionType;
                rt.bMainCompNo = LoginInfo.wCompMainNo;

                var _rp = _repository.SetServiceCounterGPS(rt, _actionType == 'U' ? ActionType.UPDATE : ActionType.INSERT);
                if (_rp?.msg == "OK") {
                    LoadData();
                    pRecord.IsEdit = false;
                    IsAdd = false;
                    __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });
                    ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.typeSERVICECOUNTERGPS_Core, Lang.Msg_SaveSuccess));
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSERVICECOUNTERGPS_Core, ParamIn.bActionType.ToString(), _rp?.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSERVICECOUNTERGPS_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }
        private void OnDeleteServiceCounterData(GetServiceCounterGPSLstResult result) {
            try {
                List<SetServiceCounterGPSResult> list = new List<SetServiceCounterGPSResult>();
                list.Add(
                    new SetServiceCounterGPSResult {
                        RowID = (long)result.RowID,
                        wName = result.wName,
                        wServiceCounterRid = (long)result.wServiceCounterRid,
                        wLatitude = (decimal)result.wLatitude,
                        wLongitude = (decimal)result.wLongitude,
                        wRadius = (decimal)result.wRadius,
                        wStatus = 'T',
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wCrtBy = (long)(result.wCrtBy ?? base.UpdateUserRid ?? 0),
                        wCrtDt = (result.wCrtDt ?? DateTime.Now),
                        wUpdDt = DateTime.Now,

                    });

                SetServiceCounterGPSRt rt = new SetServiceCounterGPSRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;

                var _rp = _repository.SetServiceCounterGPS(rt, ActionType.DELETE);
                if (_rp?.msg == "OK") {
                    LoadData();
                    __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });
                    ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.typeSERVICECOUNTERGPS_Core, Lang.Msg_SaveSuccess));
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSERVICECOUNTERGPS_Core, ParamIn.bActionType.ToString(), _rp?.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSERVICECOUNTERGPS_Core, ParamIn.bActionType.ToString(), ex.Message));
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
                    var sortLst = ServiceCounterGPSLstData.Where(item => item.wServiceCounterRid > 0).OrderBy(item => item.wServiceCounterRid).ThenBy(item => item.GetType().GetProperty(propertyName).GetValue(item) as IComparable).ToArray();

                    this.ServiceCounterGPSLstData.Remove(item => item.wServiceCounterRid > 0);
                    this.ServiceCounterGPSLstData.AddRange(sortLst);

                } else {
                    var sortLst = ServiceCounterGPSLstData.Where(item => item.wServiceCounterRid > 0).OrderBy(item => item.wServiceCounterRid).ThenByDescending(item => item.GetType().GetProperty(propertyName).GetValue(item) as IComparable).ToArray();

                    this.ServiceCounterGPSLstData.Remove(item => item.wServiceCounterRid > 0);
                    this.ServiceCounterGPSLstData.AddRange(sortLst);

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
        public void SelectedServiceCounterChanged(string text) {
            if (this.SelectedServiceCounter == null) {
                var hotel = string.IsNullOrWhiteSpace(text) ? null : this.ServiceCounterProvider?.ItemsSource?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedServiceCounter = hotel == null ? this.ServiceCounterProvider?.ItemsSource?.FirstOrDefault() : hotel;
            }
        }

        public void CreateRecord(GetServiceCounterGPSLstResult pRecord) {
            IsAdd = true;
            if (ServiceCounterGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true) != null) {
                ShowMessage(DialogType.Caution, Lang.msg_saveServiceCounterGPSRecordFirst);
                return;
            }

            if (pRecord != null) {
                var _record = new GetServiceCounterGPSLstResult() {
                    IsEdit = true,
                    IsButtonVisible = true,
                    wServiceCounterRid = pRecord.wServiceCounterRid,
                    wServiceCounterName = pRecord.wServiceCounterName,
                    wStatus = 'A'
                };

                var _exitRecord = this.ServiceCounterGPSLstData.FirstOrDefault(obj => obj.wServiceCounterRid == pRecord.wServiceCounterRid && obj.RowID == null);
                if (_exitRecord != null) {
                    this.pRecord = pRecord;
                    _exitRecord.IsEdit = true;
                    _exitRecord.IsButtonVisible = true;

                } else {
                    this.pRecord = _record;
                    this.ServiceCounterGPSLstData.Insert(0, _record);
                }

            }
        }

        public void EditRecord(GetServiceCounterGPSLstResult pRecord) {
            if (ServiceCounterGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true) != null) {
                ShowMessage(DialogType.Caution, Lang.msg_saveServiceCounterGPSRecordFirst);
                return;
            }

            this.pRecord = pRecord;
            GetServiceCounterGPSLstResult result = pRecord;
            if (ValidateData(result)) {
                ServiceCounterGPSLstData?.Foreach(obj => obj.IsSelectedServiceCounter = false);
                pRecord.IsEdit = true;
                __webBrowser?.InvokeScript("changeCircle", new object[] { result.wName, result.wLongitude, result.wLatitude, result.wRadius });
            }
        }

        public void CancelEditRecord(GetServiceCounterGPSLstResult pRecord) {

            if (pRecord != null) {
                // 恢復顯示舊數據
                IsAdd = false;

                var _exitRecord = this.__serviceCounterGPSLstDataHistory?.FirstOrDefault(item => item.RowID > 0 && item.wServiceCounterRid == pRecord.wServiceCounterRid);
                if (_exitRecord != null && (pRecord.RowID == null || pRecord.RowID <= 0)) {
                    this.ServiceCounterGPSLstData.Remove(pRecord);
                    __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });
                    return;
                }

                var historyRecord = this.__serviceCounterGPSLstDataHistory?.FirstOrDefault(item => item.RowID == pRecord.RowID && item.wServiceCounterRid == pRecord.wServiceCounterRid);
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

        public void SaveRecord(GetServiceCounterGPSLstResult pRecord) {

            GetServiceCounterGPSLstResult result = pRecord;

            if (ValidateData(result)) {
                //判斷是否存在重複的坐標數據
                if (ServiceCounterGPSLstData?.FirstOrDefault(obj => obj.RowID > 0 && obj.wServiceCounterRid == result.wServiceCounterRid && obj.wRadius == result.wRadius && obj.wLatitude == result.wLatitude && obj.wLongitude == result.wLongitude) != null) {
                    ShowMessage(DialogType.Caution, Lang.global_msgServiceCounterGPSRecordExist);
                    return;
                }
                Check_ActionCodeProcess("UPDATE", new ModelBase() { bData = result }, "SERVICECOUNTERGPS");
            }
        }

        public void DeleteRecord(GetServiceCounterGPSLstResult pRecord) {
            try {
                if (ServiceCounterGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true) != null) {
                    ShowMessage(DialogType.Caution, Lang.msg_saveServiceCounterGPSRecordFirst);
                    return;
                }

                GetServiceCounterGPSLstResult result = pRecord;

                if (ValidateData(result)) {
                    ServiceCounterGPSLstData?.Foreach(obj => obj.IsSelectedServiceCounter = false);
                    Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result }, "SERVICECOUNTERGPS");
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeSERVICECOUNTERGPS_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        public void ShowServiceCounterMap(long pServiceCounterRid) {
            __webBrowser?.InvokeScript("clearAllCoverage", new object[] { });

            if (pServiceCounterRid <= 0)
                return;
            if (IsAdd) {
                __webBrowser?.InvokeScript("changeCircle", new object[] { "", "113.5609", "22.1910", "500.0000" });
            } else {
                List<GetServiceCounterGPSLstResult> _result = __serviceCounterGPSLstDataHistory.Where(obj => obj.wServiceCounterRid == pServiceCounterRid && obj.RowID > 0).ToList();
                if (_result.Count() <= 0) {
                    return;
                } else {
                    if (ServiceCounterGPSLstData?.FirstOrDefault(obj => obj.IsEdit == true) != null) {
                        ShowMessage(DialogType.Caution, Lang.msg_saveServiceCounterGPSRecordFirst);
                        return;
                    }
                    ServiceCounterGPSLstData.Where(obj => obj.wServiceCounterRid == pServiceCounterRid && obj.RowID > 0)?.Foreach(obj => obj.IsSelectedServiceCounter = true);
                    ServiceCounterGPSLstData.Where(obj => obj.wServiceCounterRid != pServiceCounterRid)?.Foreach(obj => obj.IsSelectedServiceCounter = false);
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
            }
        }
        #endregion

    }
}