using Microsoft.AspNet.SignalR;
using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using RollsMary.SignalR_PitPad.Constants;
using RollsMary.SignalR_PitPad.Helper;
using RollsMary.SignalR_PitPad.Hubs;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Security.Permissions;

namespace RollsMary.SignalR_PitPad.Model {

    public class QueryListenerModel {

        #region private properties

        private SqlConnection __conn = null;
        private string __connectionStr = "";
        private string __queryName = QueryName.NONE;
        private string __queryType = QueryType.COUNT;
        //public event UserChangeLogDelegate OnUserChangeLogChanged;
        //public event SessionChangedDelegate OnSessionChanged;
        //public event UserCreditAdjTranChangedDelegate OnUserCreditAdjTranChanged;
        //public event DayGameBetHistChangedDelegate OnDayGameBetHistChanged;
        //public event UserMsgChangedDelegate OnUserMsgChanged;
        //public event DailyMessageChangedDelegate OnDailyMessageChanged;
        //public event ServiceParameterChangedDelegate OnServiceParameterChanged;

        #endregion private properties

        //Constructor
        public QueryListenerModel(string pConnectionStr, string pQueryName, string pQueryType, string pObserveCmd, string pAnalyseCmd, DateTime pLastestUpdatetime, string pTableName, string pExtraCondition) {
            __connectionStr = pConnectionStr;
            __observeCmd = pObserveCmd;
            __analyseCmd = pAnalyseCmd;
            __queryName = pQueryName;
            __queryType = pQueryType;
            __lastValue = pLastestUpdatetime;
            __tableName = pTableName;
            __extraCondition = pExtraCondition;
            __conn = new SqlConnection(__connectionStr);
            //Init(__connectionStr);
        }

        #region getters and setters

        private object __lastValue = null;

        public object LastValue {
            get { return __lastValue; }
            private set { __lastValue = value; }
        }

        public string LatestUpdateTimeStr {
            get {
                if (!(LastValue is DateTime))
                    return "";

                return "'" + ((DateTime)(LastValue ?? DateTime.Now)).ToString("yyyy-MM-dd HH:mm:ss.fffffff") + "'";
            }
        }

        public DateTime LatestUpdateTime {
            get {
                if (!(LastValue is DateTime))
                    return DateTime.Now;

                return (DateTime)(LastValue ?? DateTime.Now);
            }
        }

        private string __observeCmd = "";

        public string ObserveCmd {
            get { return __observeCmd; }
            private set { __observeCmd = value; }
        }

        private string __analyseCmd = "";

        public string AnalyseCmd {
            get { return __analyseCmd; }
            private set { __analyseCmd = value; }
        }

        public string ConditionRowIDObserveStr {
            get {
                if (LastValue == null || LastValue.ToString() == "" || ObserveCmd.ToUpper().Contains("EXEC"))
                    return "";

                return Constants.ConstantString.CONDITION_ROW_ID_STR;
            }
        }

        public string ConditionRowIDAnalyseStr {
            get {
                if (LastValue == null || LastValue.ToString() == "" || AnalyseCmd.ToUpper().Contains("EXEC"))
                    return "";

                return Constants.ConstantString.CONDITION_ROW_ID_STR;
            }
        }

        public string ConditionUpdateTimeObserveStr {
            get {
                if (LastValue == null || LastValue.ToString() == "" || ObserveCmd.ToUpper().Contains("EXEC"))
                    return "";

                return Constants.ConstantString.CONDITION_UPDATE_DATE_STR;
            }
        }

        public string ConditionUpdateTimeAnalyseStr {
            get {
                if (LastValue == null || LastValue.ToString() == "" || AnalyseCmd.ToUpper().Contains("EXEC"))
                    return "";

                return Constants.ConstantString.CONDITION_UPDATE_DATE_STR;
            }
        }

        /// <summary>
        /// This setting is used in stored procedure
        /// </summary>
        public string PreConditionStr {
            get {
                return
                    Constants.ConstantString.PRECONDITION_STR;
            }
        }

        private string __extraCondition = "";

        public string ExtraCondition {
            get {
                if (AnalyseCmd.ToUpper().Contains("exec"))
                    return "";

                return __extraCondition;
            }
            private set { __extraCondition = value; }
        }

        private string __tableName = "";

        public string TableName {
            get { return __tableName; }
            private set { __tableName = value; }
        }

        #endregion getters and setters

        #region public functions

        public void RebindDependency() {
            //the connection string to your database
            if (!CheckUserPermissions()) {
                EventLog.WriteEntry("RollsMarySignalRService", "SignalR Check User Permissions Failed", EventLogEntryType.Error);
                //return;  //first we need to check that the current user has the proper permissions, otherwise display the error
            }

            bool _sqlDependencyResult = false;
            while (!_sqlDependencyResult) {
                try {
                    using (SqlConnection _sqlConn = new SqlConnection(__connectionStr)) {
                        using (SqlCommand _sqlObserveCmd = new SqlCommand()) {
                            _sqlObserveCmd.Connection = _sqlConn;
                            _sqlObserveCmd.Connection.Open();

                            //tell our command object what to execute
                            _sqlObserveCmd.CommandType = System.Data.CommandType.Text;

                            _sqlObserveCmd.CommandText = ObserveCmd + ConditionUpdateTimeObserveStr + " @pLatestUpdateTime" + " " + ExtraCondition;
                            _sqlObserveCmd.Parameters.Add(new SqlParameter("pLatestUpdateTime", SqlDbType.DateTime2) {
                                Value = LatestUpdateTime
                            });

                            //_sqlObserveCmd.CommandText = ObserveCmd + ConditionRowIDStr + (LastValue ?? "").ToString() + " " + ExtraCondition;
                            _sqlObserveCmd.Notification = null;

                            SqlDependency dependency = new SqlDependency(_sqlObserveCmd);
                            dependency.OnChange += new OnChangeEventHandler(dependency_OnDataChangedDelegate);
                            _sqlDependencyResult = true;

                            if (_sqlConn.State != ConnectionState.Open) _sqlConn.Open();
                            //Execute once
                            using (SqlDataReader _reader = _sqlObserveCmd.ExecuteReader()) {
                            }
                        }
                    }
                } catch (Exception) {
                    System.Threading.Thread.Sleep(5000);
                }
            }
        }

        private void dependency_OnDataChangedDelegate(object sender, SqlNotificationEventArgs e) {
            if (e.Type != SqlNotificationType.Change) {
                EventLog.WriteEntry("RollsMarySignalRService", "SignalR Broker Service Special Type: " + SqlNotificationType.Change.ToString(), EventLogEntryType.Information);
                return;
            }

            //sql notification will have been used up at this stage - will be rebined later in code
            SqlDependency dependency = sender as SqlDependency;
            dependency.OnChange -= new OnChangeEventHandler(dependency_OnDataChangedDelegate);

            //Get analyst data
            try {
                using (SqlConnection _sqlConn = new SqlConnection(__connectionStr)) {
                    using (SqlCommand _sqlAnalyseCmd = new SqlCommand()) {
                        _sqlAnalyseCmd.Connection = _sqlConn;

                        if (_sqlAnalyseCmd.Connection.State != ConnectionState.Open)
                            _sqlAnalyseCmd.Connection.Open();

                        //tell our command object what to execute
                        _sqlAnalyseCmd.CommandType = System.Data.CommandType.Text;
                        _sqlAnalyseCmd.CommandText = AnalyseCmd + ConditionUpdateTimeAnalyseStr + " " + LatestUpdateTimeStr;

                        // Comment by mark AnalyseCmd use SP no need add ExtraCondition
                        //_sqlAnalyseCmd.CommandText = AnalyseCmd + ConditionUpdateTimeAnalyseStr + " " + LatestUpdateTimeStr + " " + ExtraCondition;
                        //_sqlAnalyseCmd.CommandText = AnalyseCmd + ConditionRowIDStr + " " + (LastValue ?? "").ToString() + " " + ExtraCondition;
                        _sqlAnalyseCmd.Notification = null;
                        DataTable _tbl = new DataTable();
                        using (SqlDataReader _reader = _sqlAnalyseCmd.ExecuteReader()) {
                            _tbl.Load(_reader);
                            if (__queryType == QueryType.COUNT) {
                                List<DataAnalyseCountModel> _dataList = _tbl.DataTableToList<DataAnalyseCountModel>();
                                if (_dataList.Count() > 0) {
                                    DataAnalyseCountModel _model = _tbl.DataTableToList<DataAnalyseCountModel>().OrderByDescending(od => od.wUpdDt).FirstOrDefault();
                                    _model.wCount = _dataList.Count();

                                    var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                    if (__queryName == QueryName.NotificationPush.ToString()) {
                                        List<NotificationPushModel> _modelList = _tbl.DataTableToList<NotificationPushModel>().ToList();
                                        foreach (var item in _modelList) {
                                            _context.Clients.Group(item.CompNo.ToString()).pushPitNotification(item.RefreshType);
                                        }
                                    } else {
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateCount(__queryName, _model.wCount, _model.wShiftDate, _model.wShift, _model.wUpdByName);
                                    }
                                }

                                DateTime _latestUpdateTime = Func.GetLatestUpdateTime<DateTime>(TableName, __connectionStr);
                                Func.SetLatestUpdateTime(__queryName, null, __connectionStr);
                                LastValue = _latestUpdateTime;
                                //long _maxRowID = Func.GetMaxRowID<long>(TableName, __connectionStr);
                                //Func.SetMaxRowID(__queryName, _maxRowID, __connectionStr);
                            } else if (__queryType == QueryType.CHANGE) {
                                //if (__queryName == QueryName.Version.ToString()) {
                                //    List<DataAnalyseCountModel> _dataList = _tbl.DataTableToList<DataAnalyseCountModel>();
                                //    if (_dataList.Count() > 0) {
                                //        VersionChangeModel _model = _tbl.DataTableToList<VersionChangeModel>().OrderByDescending(od => od.RowID).FirstOrDefault();

                                //        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                //        List<int> _compNoList = Func.GetActiveCompNoList(__connectionStr);

                                //        //Push to all company
                                //        foreach (int _compNo in _compNoList) {
                                //            if (_model.wType.ToUpper() == "ROLLSMARY") {
                                //                _context.Clients.Group(_compNo.ToString()).pushRollsMaryVersion(_model.wVersion, _model.wForceUpdate);
                                //            }
                                //            if (_model.wType.ToUpper() == "PITPAD") {
                                //                _context.Clients.Group(_compNo.ToString()).pushPitPadVersion(_model.wVersion, _model.wForceUpdate);
                                //            }
                                //        }
                                //    }
                                //}

                                //DateTime _latestUpdateTime = Func.GetLatestUpdateTime<DateTime>(TableName, __connectionStr);
                                //Func.SetLatestUpdateTime(__queryName, null, __connectionStr);
                                //LastValue = _latestUpdateTime;
                            }
                        }
                    }
                }
            } catch (Exception _ex) {
                Console.WriteLine(_ex.Message);
                EventLog.WriteEntry("RollsMarySignalR_PitPadService", "SignalR Push Data Error:" + _ex.Message, EventLogEntryType.Error);
            } finally {
                RebindDependency();
            }
        }

        #endregion public functions

        #region private functions

        //private void Init(string pConnectionStr) {
        //    try {
        //        __connectionStr = pConnectionStr;

        //        __conn = new SqlConnection(__connectionStr);
        //    }
        //    catch (Exception ex) {
        //        throw ex;
        //    }
        //}

        private bool CheckUserPermissions() {
            try {
                SqlClientPermission _permissions = new SqlClientPermission(PermissionState.Unrestricted);

                //if we cannot Demand() it will throw an exception if the current user
                //doesnt have the proper permissions
                _permissions.Demand();

                return true;
            } catch {
                return false;
            }
        }

        #endregion private functions
    }
}