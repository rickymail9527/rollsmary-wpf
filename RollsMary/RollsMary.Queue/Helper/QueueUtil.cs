using RollsMary.Queue.DataContext;
using System;
using System.Configuration;

namespace RollsMary.Queue.Helper {
    public class QueueUtil {
        //static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
        public static string GetAppConfigValue(string pName) {
            string _rtn = string.Empty;
            try {
                if (System.Configuration.ConfigurationSettings.AppSettings[pName] != null) {
                    _rtn = System.Configuration.ConfigurationSettings.AppSettings[pName].ToString();
                }
            } catch { }
            return _rtn;
        }
        private static string __RollsMaryConnectionString = string.Empty;
        public static string RollsMaryConnectionString
        {
            get
            {
                if (string.IsNullOrEmpty(__RollsMaryConnectionString)) {
                    try {
                        string pName = "RollsMary.Queue.Properties.Settings.RollsMaryConnectionString";
                        string _rtn = string.Empty;
                        if (ConfigurationManager.ConnectionStrings[pName] != null) {
                            _rtn = ConfigurationManager.ConnectionStrings[pName].ConnectionString;
                        }
                        return _rtn;
                    } catch (Exception _ex) {
                        return string.Empty;
                    }
                }
                return __RollsMaryConnectionString;
            }
        }

        private static string __RollsMarySyncConnectionString = string.Empty;
        public static string RollsMarySyncConnectionString
        {
            get
            {
                if (string.IsNullOrEmpty(__RollsMarySyncConnectionString)) {
                    try {
                        string pName = "RollsMary.Queue.Properties.Settings.RollsMary_SyncConnectionString";
                        string _rtn = string.Empty;
                        if (ConfigurationManager.ConnectionStrings[pName] != null) {
                            _rtn = ConfigurationManager.ConnectionStrings[pName].ConnectionString;
                        }
                        return _rtn;
                    } catch (Exception _ex) {
                        return string.Empty;
                    }
                }
                return __RollsMarySyncConnectionString;
            }
        }

        private static string __CRMConnectionString = string.Empty;
        public static string CRMConnectionString {
            get {
                if (string.IsNullOrEmpty(__CRMConnectionString)) {
                    try {
                        string pName = "RollsMary.Queue.Properties.Settings.CRMConnectionString";
                        string _rtn = string.Empty;
                        if (ConfigurationManager.ConnectionStrings[pName] != null) {
                            _rtn = ConfigurationManager.ConnectionStrings[pName].ConnectionString;
                        }
                        return _rtn;
                    } catch (Exception _ex) {
                        return string.Empty;
                    }
                }
                return __CRMConnectionString;
            }
        }

        private static string __RollsMary_OperateConnectionString = string.Empty;
        public static string RollsMary_OperateConnectionString {
            get {
                if (string.IsNullOrEmpty(__RollsMary_OperateConnectionString)) {
                    try {
                        string pName = "RollsMary.Queue.Properties.Settings.RollsMary_OperateConnectionString";
                        string _rtn = string.Empty;
                        if (ConfigurationManager.ConnectionStrings[pName] != null) {
                            _rtn = ConfigurationManager.ConnectionStrings[pName].ConnectionString;
                        }
                        return _rtn;
                    } catch (Exception _ex) {
                        return string.Empty;
                    }
                }
                return __RollsMary_OperateConnectionString;
            }
        }

        private static string __SUNERPConnectionString = string.Empty;
        public static string SUNERPConnectionString {
            get {
                if (string.IsNullOrEmpty(__SUNERPConnectionString)) {
                    try {
                        string pName = "RollsMary.Queue.Properties.Settings.SUNERPConnectionString";
                        string _rtn = string.Empty;
                        if (ConfigurationManager.ConnectionStrings[pName] != null) {
                            _rtn = ConfigurationManager.ConnectionStrings[pName].ConnectionString;
                        }
                        return _rtn;
                    } catch (Exception _ex) {
                        return string.Empty;
                    }
                }
                return __SUNERPConnectionString;
            }
        }

        public static string GetPostExceptionResponse(string _res, Exception _ex) {
            string _response = (string.IsNullOrEmpty(_res) ? "" : _res + Environment.NewLine + Environment.NewLine) +
                     _ex.Message + Environment.NewLine + Environment.NewLine +
                     (_ex.InnerException == null ? "" : _ex.InnerException.ToString()) + Environment.NewLine + Environment.NewLine +
                     _ex.StackTrace;

            return _response;
        }
        public static string GetErrorMsg(Exception pEx) {
            try {
                string _errorMsg = pEx.Source + pEx.Message + pEx.StackTrace;
                if (pEx.InnerException != null) {
                    _errorMsg += pEx.InnerException.Message;
                    if (pEx.InnerException.InnerException != null) {
                        _errorMsg += pEx.InnerException.InnerException.Message;
                        if (pEx.InnerException.InnerException.InnerException != null) {
                            _errorMsg += pEx.InnerException.InnerException.InnerException.Message;
                        }
                    }
                }
                return _errorMsg ?? string.Empty;
            } catch (Exception ex) {
                return string.Empty;
            }
        }
        public static string GetCaliUpdateLogResponse(string pSubMsg, string pResponse) {
            string _newResponse =
                (string.IsNullOrEmpty(pSubMsg) ? "" : pSubMsg) +
                (string.IsNullOrEmpty(pResponse) ? "" : pResponse + Environment.NewLine + Environment.NewLine) + pResponse;
            return _newResponse;

        }

        public static int? GetAppConfigIntValue(string pName) {
            string _value = GetAppConfigValue(pName);
            int _result = 0;
            if (int.TryParse(_value, out _result)) {
                return _result;
            }
            return null;
        }
        public static bool GetAppConfigBoolValue(string pName) {
            string _value = GetAppConfigValue(pName);
            if (_value != null && _value.ToUpper() == "true") {
                return true;
            }
            return false;
        }

        private static bool? __IsLogCallData = null;
        public static bool? IsLogCallData
        {
            get
            {
                if (__IsLogCallData == null) {
                    __IsLogCallData = GetAppConfigBoolValue("IsLogCallData");
                }
                return __IsLogCallData;
            }
        }

        private static string __MachineName = string.Empty;
        public static string MachineName
        {
            get
            {
                if (string.IsNullOrEmpty(__MachineName)) {
                    __MachineName = System.Environment.MachineName;
                }
                return __MachineName;
            }
        }

        private static int __UpdateApiLogOrder = 0;

        public static int UpdateApiLogOrder
        {
            get { return __UpdateApiLogOrder; }
            set { __UpdateApiLogOrder = value; }
        }



        private static long __CallSmartApiTime = 100000;
        /// <summary>
        /// 用於Check是否重覆Call了SmartApi
        /// </summary>
        public static long CallSmartApiTime
        {
            get { return __CallSmartApiTime; }
            set
            {
                if (value >= long.MaxValue - 1) {
                    __CallSmartApiTime = 1;
                } else {
                    __CallSmartApiTime = value;
                }
              

            }
        }
        private static long __CallPostDataTime = 1000000;
        //用於Check是否重覆Call了PostDataToRESTSimple
        public static long CallPostDataTime
        {
            get { return __CallPostDataTime; }
            set
            {
                if (value >= long.MaxValue - 1) {
                    __CallPostDataTime = 1;
                } else {
                    __CallPostDataTime = value;
                }
            }
        }

        public static string GetSmartApiPostInfo() {
            string _smartExtLog = string.Format(" TempCallSmartApiCnt={0},TempCallPostDataCnt={1} ", QueueUtil.CallSmartApiTime, QueueUtil.CallPostDataTime);
            return _smartExtLog;
        }

        private static long __CallPostDataCRMTime = 0;
        public static long CallPostDataCRMTime
        {
            get { return __CallPostDataCRMTime; }
            set
            {
                if (value >= long.MaxValue - 1) {
                    __CallPostDataCRMTime = 1;
                } else {
                    __CallPostDataCRMTime = value;
                }
            }
        }


        /// <summary>
        /// svc有Error時，Send Email信息給admin
        /// </summary>
        /// <param name="pMsg"></param>
        public static void SendLogToEmail(string pMsg) {


        }

        public static string GetStringMaxLength(string pString, int pMaxLength = -1) {
            if (pString == null) {
                return pString;
            }
            int _length = pString.Length;
            pString = pString.Replace("\r\n", "");
            if (pMaxLength <= 0 || pMaxLength >= _length) {
                return pString;
            }
            return pString.Substring(0, pMaxLength) + "...";
        }

        /// <summary>
        /// svc有Error時，Send Email信息給admin
        /// </summary>
        /// <param name="pExc"></param>
        public static void SendLogToEmail(Exception pExc, string pRemark = "") {

        }

        public static bool IsOnlyOpenOneTask(string pQueueType) {
            if (pQueueType == QueueType.CaliApi || pQueueType == QueueType.SmartApi||pQueueType== "CRM_TRIP") {
                return true;
            } else if (pQueueType == QueueType.DBJob_ChipintGrp) {
                return true;
            } else if (pQueueType.StartsWith(QueueType.DBJob)) {
                //QueProcs 去掉muli thread
                return true;
            }
            return false;
        }

        public static bool IsOnTaskItemErrorStop(string pQueueType) {
            if (pQueueType == QueueType.SmartApi) {
                return true;
            }
            return false;
        }


        static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
        public static void WriteQueueLog(GetApiLogQueueResult pData) {
            try {
                _Log.Trace(String.Format("QueueType: {0} ApiName:{1} Src:{2} CurDateTime:{3:yyyy-MM-dd},Key={4}", pData.wQueueType, pData.wApiName, pData.wSrc, pData.wCurDateTime, pData.pTaskKey));


            } catch (Exception _ex) {
            }            //// System.Threading.Thread.Sleep(1000);
        }
        public static void WriteLog(string pData) {

            try {
                _Log.Trace(pData);
            } catch (Exception _ex) {
            }
            // System.Threading.Thread.Sleep(100);

        }


        public static void ConsoleLog(string pMsg) {
            try {
                Console.WriteLine(string.Format("{0} {1}", pMsg, DateTime.Now.ToShortTimeString()));
            } catch (Exception _ex) {

            }
        }

        public static void DebugLog(Exception pEx) {
            try {
                Console.WriteLine(pEx.Message);
            } catch (Exception _ex) {

            }
        }

        public static void DebugLog(GetQueProcsResult pObj) {
            try {
                Console.WriteLine(string.Format("QueProcs Item:{0}, wSpParam={1}", pObj.wSpName, pObj.wSpParam));
            } catch (Exception _ex) {

            }
        }

        public static void DebugLog(GetApiLogQueueResult pObj) {
            try {
                if (pObj.wResponse != null || pObj.wFailCnt > 0) {
                    Console.WriteLine(string.Format("ApiLog Item:{0}, wReferRID={1}, wFailCnt={2} ,Last wResponse={3}",
                        pObj.wApiName, pObj.wReferRID, pObj.wFailCnt, GetStringMaxLength(pObj.wResponse, 100)));
                } else {
                    Console.WriteLine(string.Format("ApiLog Item:{0}, wReferRID={1}",
                      pObj.wApiName, pObj.wReferRID));
                }

            } catch (Exception _ex) {

            }
        }
    }
}

