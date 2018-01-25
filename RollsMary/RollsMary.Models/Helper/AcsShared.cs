using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Threading.Tasks;
using RollsMary.Wcf;
using RollsMary.Models.RollsMaryService;

namespace RollsMary.Models {

    public static class AcsShared {
        private static RollsMaryService.RollsMaryServiceClient __client = new RollsMaryServiceClient();
        private static LoginRp _currentUser;

        public static LoginRp CurrentUser {
            get {
                if (_currentUser == null) {
                    _currentUser = new LoginRp();
                }
                return _currentUser;
            }
            set {
                if (!ReferenceEquals(_currentUser, value)) {
                    _currentUser = value;
                }
            }
        }

        public static DateTime? PublishDate { get; set; }

        private static Object _paramInquiryObj;

        public static Object ParamInquiryObj {
            get { return _paramInquiryObj; }
            set {
                if (!ReferenceEquals(_paramInquiryObj, value)) {
                    _paramInquiryObj = value;
                }
            }
        }

        private static string _currentIp;

        public static string CurrentIp {
            get { return _currentIp; }
            set {
                if (!ReferenceEquals(_currentIp, value)) {
                    _currentIp = value;
                }
            }
        }

        private static string _webHostAddr;

        public static string WebHostAddr {
            get { return _webHostAddr; }
            set {
                if (!ReferenceEquals(_webHostAddr, value)) {
                    _webHostAddr = value;
                }
            }
        }

        private static int _currentPgeSize = 15;

        public static int CurrentPageSize {
            get { return _currentPgeSize; }
            set {
                if (!ReferenceEquals(_currentPgeSize, value)) {
                    if (value < 5) {
                        value = 5;
                    }

                    _currentPgeSize = value;
                }
            }
        }

        /// <summary>
        /// 最小, 一般為Get一條記錄,而database記錄數比較小,暫定20s(millisecondsDelay 毫秒為單位)
        /// </summary>
        public static int DelayTimeShort = 20000;

        /// <summary>
        /// 一般，數據量相對比較小的List/Save時間不需要太長, database記錄數也不多，暫定30s (millisecondsDelay 毫秒為單位)
        /// </summary>
        public static int DelayTime = 30000;

        /// <summary>
        /// 超過一般，數據量相對比較多，或需要Save的時間比較長,斬定300s (millisecondsDelay 毫秒為單位)
        /// </summary>
        public static int DelayTimeLong = 300000;

        /// <summary>
        /// 需要非常長的時間，暫定600s(millisecondsDelay 毫秒為單位)
        /// </summary>
        public static int DelayTimeMax = 600000;

        public static string EncryptSalt = "RollexSamLin";

        public static string SystemErrorMsg = "SYSTEM_ERROR";

        //public static LoginRp UserData { get; set; }

        #region CompCtrl

        private static Dictionary<string, string> _compControlDict = new Dictionary<string, string>();

        public static Dictionary<string, string> CompControlDict {
            get { return _compControlDict; }
            set {
                _compControlDict = value;
            }
        }

        #endregion CompCtrl

        private static AcsLoginInfo __loginInfo;

        public static AcsLoginInfo LoginInfo {
            get {
                if (__loginInfo == null) __loginInfo = new AcsLoginInfo();
                if (__loginInfo.wLineGrp == null) __loginInfo.wLineGrp = "";//temp for test 2014.07.22
                return __loginInfo;
            }
            set {
                __loginInfo = value;
            }
        }

        // mRole
        private static List<spqRoleListResult> __roles;

        public static List<spqRoleListResult> Roles {
            get {
                if (__roles == null) __roles = new List<spqRoleListResult>();
                return __roles;
            }
            set { __roles = value; }
        }

        /// <summary>
        /// for init baseRt from AcsShared
        /// </summary>
        /// <param name="pRt"></param>
        public static void SetBaseRt(BaseRt pRt) {
            pRt.wCageCodeIn = AcsShared.LoginInfo.wCageCodeIn ?? "";
            pRt.wCompNo = AcsShared.LoginInfo.wCompNo;
            pRt.wIp = AcsShared.CurrentIp;
            pRt.wUsrId = AcsShared.CurrentUser.wUsrId;
            pRt.wToken = AcsShared.CurrentUser.wToken;
            pRt.wDelayTime = AcsShared.DelayTime;
        }

        public static CheckBeforeProcessRt GetCheckBeforeProcess(CheckBeforeProcessRt pRt) {
            CheckBeforeProcessRt rt = new CheckBeforeProcessRt();
            if (pRt != null) {
                rt.wUserActionCode = AcsUtils.SHA1(pRt.wUserActionCode);
                rt.wAction = pRt.wAction;
                rt.wFormName = pRt.wFormName;
            }
            AcsShared.SetBaseRt(rt);
            DateTime _getTime_mUsr = DateTime.UtcNow.AddHours(8);
            rt.wInputDate = AcsShared.LoginInfo.wInputDate;
            rt.wInputShift = AcsShared.LoginInfo.wInputShift;
            rt.wGetTime_mUsr = _getTime_mUsr;
            rt.wUpdDt = null;
            rt.wUserLineGrp = AcsShared.CurrentUser.wLineGrp ?? "";
            rt.wCurrentUserRid = AcsShared.CurrentUser.RowID;
            rt.wNeedActionCode = "Y";
            rt.wAuthFunction = rt.wAuthFunction ?? "";

            return rt;
        }

        // you should call this fn after edit mRole
        public static async void LoadRoles() {
            try {
                RoleListRt rt = new RoleListRt() {
                    wIp = "",
                    wToken = AcsShared.CurrentUser.wToken,
                    wUsrId = AcsShared.CurrentUser.wUsrId,
                    wLineGrp = "",
                    wTitle = "",
                    wSort = "DEFAULT",
                    wPageNum = 0,
                    wPageSize = 0
                };
                GetRoleLstRp rp = await GetRoleLstRp(rt);
                if (rp.mLst != null) {
                    Roles = rp.mLst.ToList();
                }
            }
            catch { }
        }

        private async static Task<GetRoleLstRp> GetRoleLstRp(RoleListRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetRoleLstRp> _task = __client.GetRoleLstAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException _ce) {
                AcsUtils.WriteEvtLog(_ce);
                throw _ce;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(_ex);
                throw _ex;
            }
        }

        /// <summary>
        /// ConvertTo Obj
        /// </summary>
        /// <typeparam name="T1">BeConvert Class</typeparam>
        /// <typeparam name="T2">ConvertTo Class</typeparam>
        /// <param name="beCon">BeConvert object</param>
        /// <returns></returns>
        public static T2 ConvertToRt<T1, T2>(T1 beCon)
            where T2 : BaseRt, new() {
            try {
                T2 objT2 = new T2() {
                    wIp = "",
                    wToken = CurrentUser.wToken,
                    wUsrId = CurrentUser.wUsrId,
                    wCompNo = CurrentUser.wCompNo,
                    wCageCodeIn = CurrentUser.wCageCodeIn,
                    ExtensionData = CurrentUser.ExtensionData,
                };
                Type t2 = objT2.GetType();
                var wUpdByPro = t2.GetProperty("wUpdBy");
                if (wUpdByPro != null) {
                    wUpdByPro.SetValue(objT2, CurrentUser.RowID);
                }

                if (beCon == null) return objT2;

                Type t1 = beCon.GetType();

                foreach (var t1Info in t1.GetProperties()) {
                    var t2Info = t2.GetProperty(t1Info.Name);
                    if (t2Info != null && t2Info.PropertyType.Equals(t1Info.PropertyType)) {
                        t2Info.SetValue(objT2, t1Info.GetValue(beCon));
                    }
                }

                return objT2;
            }
            catch {
                return default(T2);
            }
        }

        #region Call Report

        public static void Call_ReportViewer(string pParam) {
            if (AcsShared.CurrentUser.RptUrlToken) {
                // Wcf _ws = new Wcf();
                //  InvokeOperation _io = _ws.GenAccessToken(pParam);
                // _io.Completed += GenAccessTokenCompleted1;
            }
            else {
                //Run_ReportViewer(pParam);
            }
        }

        public async static void Call_ActiveReport(string pParam) {
            pParam = "pCompMainNo=" + AcsShared.LoginInfo.wCompMainNo.ToString() + "&" + pParam;
            if (AcsShared.CurrentUser.RptUrlToken) {
                try {
                    GenAccessTokenRp _rp = await GenAccessToken(pParam);
                    if (_rp == null) return;
                    if (_rp.msg == SysMsg.OK.ToString()) {
                        Run_ActiveReport("token=" + _rp.wToken);
                    }
                    else {
                        AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                    }
                }
                catch (Exception ex) {
                    throw ex;
                }
            }
            else {
                Run_ActiveReport(pParam);
            }
        }

        public async static void Call_ExcelExport(string pParam, int filterRowNumber = 0) {
            pParam = "pCompMainNo=" + AcsShared.LoginInfo.wCompMainNo.ToString() + "&" + pParam;
            if (AcsShared.CurrentUser.RptUrlToken) {
                try {
                    ;
                    GenAccessTokenRp _rp = await GenAccessToken(pParam);
                    if (_rp == null) return;
                    if (_rp.msg == SysMsg.OK.ToString()) {
                        Run_ExcelExport("token=" + _rp.wToken);
                    }
                    else {
                        AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                    }
                }
                catch (Exception ex) {
                    throw ex;
                }
            }
            else {
                Run_ExcelExport(pParam, filterRowNumber);
            }
        }

        private async static Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, wUsrId = AcsShared.CurrentUser.wUsrId, wIp = AcsShared.CurrentIp };
            try {
                _rt.wDelayTime = AcsShared.DelayTime;
                Task<GenAccessTokenRp> _task = __client.GenAccessTokenAsync(_rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(_rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce, _rt);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex, _rt);
                throw ex;
            }
        }

        private static void GenAccessTokenCompleted(object sender, EventArgs e) {
            //InvokeOperation<string> _io = (InvokeOperation<string>)sender;
            //_io.Completed -= GenAccessTokenCompleted;
            //if (!_io.HasError) {
            //    string _token = _io.Value.ToString();
            //    Run_ActiveReport("token=" + _token);
            //}
        }

        private static void GenAccessTokenCompleted_Excel(object sender, EventArgs e) {
            //InvokeOperation<string> _io = (InvokeOperation<string>)sender;
            //_io.Completed -= GenAccessTokenCompleted_Excel;
            //if (!_io.HasError) {
            //    string _token = _io.Value.ToString();
            //    if (AcsShared.LoginInfo.wIsReportByWCF && AutomationFactory.IsAvailable)
            //        Get_ExcelExport(_token);
            //    else
            //        Run_ExcelExport("token=" + _token, WebContext.Current.User.RptExcelFilterRow);
            //}
        }

        public static void Get_ExcelExport(string pToken, int filterRowNumber = 0) {
            //Wcf _ws = new Wcf();
            //InvokeOperation _getExcelReport = _ws.GetExcelReport(pToken);
            //_getExcelReport.Completed += _getExcelReport_Completed;
        }

        private static void _getExcelReport_Completed(object sender, EventArgs e) {
            //InvokeOperation<byte[]> _io = (InvokeOperation<byte[]>)sender;
            //_io.Completed -= _getExcelReport_Completed;

            //if (!_io.HasError) {
            //    byte[] _report = _io.Value;
            //    Open_Excel(_report, WebContext.Current.User.RptExcelFilterRow);
            //}
        }

        private static void Open_Excel(byte[] pReportArr, int filterRowNumber = 0) {
            Uri _uri = new Uri("http://localhost");
            /*
            if (AutomationFactory.IsAvailable) {
                try {
                    // Get temp file name (%TEMP% path)
                    var temp = System.IO.Path.GetTempPath();
                    // Get random file name without extension
                    // System.IO.Path.GetFileNameWithoutExtension(Guid.NewGuid().ToString());
                    var file = "ExcelReport_" + DateTime.UtcNow.AddHours(8).ToString("yyyy_MM_dd_HH_mm_ss");
                    // Get file path
                    var path = System.IO.Path.Combine(temp, file + ".xlsx");

                    File.WriteAllBytes(path, pReportArr);

                    dynamic _excel = AutomationFactory.CreateObject("Excel.Application");
                    _excel.Visible = true;
                    _excel.Workbooks.Open(path, 0, false, 5, System.Reflection.Missing.Value, System.Reflection.Missing.Value, false, System.Reflection.Missing.Value,
                                          System.Reflection.Missing.Value, true, false, System.Reflection.Missing.Value, false, false, false);
                    if (filterRowNumber != 0) {
                        _excel.Rows(string.Format("{0}:{1}", filterRowNumber, filterRowNumber)).Select();
                        _excel.Selection.AutoFilter();
                    }
                }
                catch (Exception ex) {
                    AcsUtils.GetSaveErrors("Open Excel", "Failed" + "--" + ex.Message);
                }
            }
            else {
                Uri _curUri = System.Windows.Browser.HtmlPage.Document.DocumentUri;
                _uri = new Uri(String.Format("http://{0}/ExcelExport.aspx?{1}", AcsShared.hostAddr, ""));
                System.Windows.Browser.HtmlPage.Window.Navigate(_uri, "_blank");
            } * */
        }

        private static void GenAccessTokenCompleted1(object sender, EventArgs e) {
            /* InvokeOperation<string> _io = (InvokeOperation<string>)sender;
             _io.Completed -= GenAccessTokenCompleted1;
             if (!_io.HasError) {
                 string _token = _io.Value.ToString();
                 Run_ReportViewer("token=" + _token);
             }*/
        }

        private static void Run_ActiveReport(string pParam) {
            if (!AcsShared.WebHostAddr.EndsWith("/")) {
                AcsShared.WebHostAddr += "/";
            }
            string _uri = String.Format("{0}ActiveReport.aspx?{1}", AcsShared.WebHostAddr, pParam);

            System.Diagnostics.Process.Start(new ProcessStartInfo(_uri));
        }

        private static void Run_ExcelExport(string pParam, int filterRowNumber = 0) {
            if (!AcsShared.WebHostAddr.EndsWith("/")) {
                AcsShared.WebHostAddr += "/";
            }
            string _uri = String.Format("{0}ExcelExport.aspx?{1}", AcsShared.WebHostAddr, pParam);
            System.Diagnostics.Process.Start(new ProcessStartInfo(_uri));
        }

        public static void Logout() {
            AcsShared.CurrentUser = null;
            AppMessages.ChangeScreenMessage.Send(ViewTypes.LoginFormView);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<string>("", "Menu_User_Logout");//MenuItemViewModel
        }

        #endregion Call Report
    }
}