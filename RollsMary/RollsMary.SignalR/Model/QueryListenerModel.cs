using Microsoft.AspNet.SignalR;
using RollsMary.Share.Global;
using RollsMary.SignalR.Constants;
using RollsMary.SignalR.Hubs;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Security.Permissions;

namespace RollsMary.SignalR.Model {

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

                                    if (__queryName == QueryName.CompShift.ToString()) {
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushCompShiftCut(_model.wShiftDate, _model.wShift, _model.wUpdByName);
                                    } else if (__queryName == QueryName.PlaceShift.ToString()) {
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushPlaceShiftCut(_model.wShiftDate, _model.wUpdByName);
                                    } else if (__queryName == QueryName.QNData.ToString()) {
                                        _context.Clients.Group("99999").pushUpdateCount(__queryName, _model.wCount, _model.wShiftDate, _model.wShift, _model.wUpdByName);
                                    } else if (__queryName == QueryName.NewDeptNotification.ToString()) {
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateCount(__queryName, _model.wCount, _model.wShiftDate, _model.wShift, _model.wUpdByName);
                                    } else if (__queryName == QueryName.CustTelB_ROLLING.ToString()) {
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateTelebetCount(__queryName, _model.wCount, _model.wShiftDate, _model.wShift, _model.wUpdByName);
                                    } else if (__queryName == QueryName.TelebetTranDtl.ToString()) {
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateTelebetV2Count(__queryName, _model.wCount, _model.wShiftDate, _model.wShift, _model.wUpdByName);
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
                                if (__queryName == QueryName.Version.ToString()) {
                                    List<DataAnalyseCountModel> _dataList = _tbl.DataTableToList<DataAnalyseCountModel>();
                                    if (_dataList.Count() > 0) {
                                        VersionChangeModel _model = _tbl.DataTableToList<VersionChangeModel>().OrderByDescending(od => od.RowID).FirstOrDefault();

                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                        List<int> _compNoList = Func.GetActiveCompNoList(__connectionStr);

                                        //Push to all company
                                        foreach (int _compNo in _compNoList) {
                                            if (_model.wType.ToUpper() == "ROLLSMARY") {
                                                _context.Clients.Group(_compNo.ToString()).pushRollsMaryVersion(_model.wVersion, _model.wForceUpdate);
                                            }
                                            if (_model.wType.ToUpper() == "PITPAD") {
                                                _context.Clients.Group(_compNo.ToString()).pushPitPadVersion(_model.wVersion, _model.wForceUpdate);
                                            }
                                        }
                                    }
                                } else if (__queryName == QueryName.CurrencyPeriod) {
                                    List<CurrencyChangeModel> _dataList = _tbl.DataTableToList<CurrencyChangeModel>();
                                    if (_dataList.Count() > 0) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                        List<int> _compNoList = Func.GetActiveCompNoList(__connectionStr);

                                        //Push to all company
                                        foreach (int _compNo in _compNoList) {
                                            List<long> _rowIDList = _tbl.DataTableToList<CurrencyChangeModel>().Select(s => s.RowID).ToList();
                                            _context.Clients.Group(_compNo.ToString()).pushUpdateRowID(__queryName, _rowIDList.FirstOrDefault());
                                        }
                                    }
                                } else if (__queryName == QueryName.Function || __queryName == QueryName.RoleFunction) {
                                    List<FunctionChangeModel> _dataList = _tbl.DataTableToList<FunctionChangeModel>();
                                    if (_dataList.Count() > 0) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                        List<int> _compNoList = Func.GetActiveCompNoList(__connectionStr);

                                        //Push to all company
                                        foreach (int _compNo in _compNoList) {
                                            List<string> _functionCdList = _tbl.DataTableToList<FunctionChangeModel>().Select(s => s.wFunctionCd).ToList();
                                            _context.Clients.Group(_compNo.ToString()).pushUpdateStringKey(__queryName, _functionCdList.FirstOrDefault() ?? "");
                                        }
                                    }
                                } else if (__queryName == QueryName.SysTable) {
                                    List<SysTableChangeModel> _dataList = _tbl.DataTableToList<SysTableChangeModel>();
                                    if (_dataList.Count() > 0) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                        List<int> _compNoList = Func.GetActiveCompNoList(__connectionStr);

                                        //Push to all company
                                        foreach (int _compNo in _compNoList) {
                                            List<string> _itemCodeList = _tbl.DataTableToList<SysTableChangeModel>().Select(s => s.wItemCode).ToList();
                                            _context.Clients.Group(_compNo.ToString()).pushUpdateStringKey(__queryName, _itemCodeList.FirstOrDefault() ?? "");
                                        }
                                    }
                                } else if (__queryName == QueryName.UserSettings) {
                                    List<UserSettingsChangeModel> _dataList = _tbl.DataTableToList<UserSettingsChangeModel>();
                                    if (_dataList.Count() > 0) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                        List<int> _compNoList = Func.GetActiveCompNoList(__connectionStr);

                                        //Push to all company
                                        foreach (int _compNo in _compNoList) {
                                            List<string> _userIDList = _tbl.DataTableToList<UserSettingsChangeModel>().Select(s => s.wUsrId).ToList();
                                            _context.Clients.Group(_compNo.ToString()).pushUpdateStringKey(__queryName, _userIDList.FirstOrDefault() ?? "");
                                        }
                                    }
                                } else if (__queryName == QueryName.CustomerTelebetLog) {
                                    List<CustomerTelebetLogChangeModel> _dataList = _tbl.DataTableToList<CustomerTelebetLogChangeModel>();
                                    if (_dataList.Count() > 0) {
                                        CustomerTelebetLogChangeModel _model = _dataList.OrderByDescending(od => od.RowID).FirstOrDefault();

                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                        List<long> _rowIDList = _tbl.DataTableToList<CustomerTelebetLogChangeModel>().Select(s => s.RowID).ToList();
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateRowID(__queryName, _rowIDList.FirstOrDefault());
                                    }
                                } else if (__queryName == QueryName.CustExtRollRequest) {
                                    List<CustExtRollRequestChangeModel> _dataList = _tbl.DataTableToList<CustExtRollRequestChangeModel>();
                                    if (_dataList.Count() > 0) {
                                        CustExtRollRequestChangeModel _model = _dataList.OrderByDescending(od => od.RowID).FirstOrDefault();

                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                        List<long> _rowIDList = _tbl.DataTableToList<CustExtRollRequestChangeModel>().Select(s => s.RowID).ToList();
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateRowID(__queryName, _rowIDList.FirstOrDefault());
                                    }
                                } else if (__queryName == QueryName.PushData) {
                                    List<PushDataChangeModel> _pushDataList = _tbl.DataTableToList<PushDataChangeModel>();
                                    if (_pushDataList.Count() > 0) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                        foreach (PushDataChangeModel _pd in _pushDataList) {
                                            _context.Clients.Group(_pd.wType + "_" + _pd.wTarget).pushDeviceData(_pd.wValue, _pd.wType);
                                        }
                                    }
                                } else if (__queryName == QueryName.CompleteDeptNotification.ToString()) {
                                    List<DataAnalyseCountModel> _dataList = _tbl.DataTableToList<DataAnalyseCountModel>();
                                    if (_dataList.Count() > 0) {
                                        CompleteDeptNotificationModel _model = _tbl.DataTableToList<CompleteDeptNotificationModel>().OrderByDescending(od => od.RowID).FirstOrDefault();

                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                        List<int> _compNoList = Func.GetActiveCompNoList(__connectionStr);

                                        foreach (int _compNo in _compNoList) {
                                            _context.Clients.Group(_compNo.ToString()).pushUpdateRowID(__queryName, _model.RowID);
                                        }
                                    }
                                } else if (__queryName == QueryName.QuickTranRequest.ToString()) {
                                    //ipad quicktran
                                    List<DataAnalyseCountModel> _dataList = _tbl.DataTableToList<DataAnalyseCountModel>();
                                    if (_dataList.Count() > 0) {
                                        List<QuickTranRequestChangeModel> _modelList = _tbl.DataTableToList<QuickTranRequestChangeModel>().ToList();
                                        List<QuickTranRequestChangeModel> _refresh = _modelList.Where(x => x.wCustWinLossTranRID < 0 && x.wAction == "REQUEST").ToList();
                                        List<QuickTranRequestChangeModel> _quickTran_Request = _modelList.Where(x => x.wCustWinLossTranRID >= 0 && x.wAction == "REQUEST").ToList();
                                        List<QuickTranRequestChangeModel> _quickTran_Confirm = _modelList.Where(x => x.wCustWinLossTranRID >= 0 && x.wAction == "CONFIRM").ToList();
                                        List<QuickTranRequestChangeModel> _quickTran_Cancel = _modelList.Where(x => x.wCustWinLossTranRID >= 0 && x.wAction == "CANCEL").ToList();
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                        if (_refresh.Count > 0) {
                                            Dictionary<int, List<QuickTranRequestChangeModel>> _modelDict = new Dictionary<int, List<QuickTranRequestChangeModel>>();
                                            foreach (QuickTranRequestChangeModel item in _refresh) {
                                                if (_modelDict.ContainsKey(item.wCompNo)) {
                                                    _modelDict[item.wCompNo].Add(item);
                                                } else {
                                                    _modelDict.Add(item.wCompNo, new List<QuickTranRequestChangeModel>() { item });
                                                }
                                            }
                                            foreach (var item in _modelDict) {
                                                List<QuickTranRequestChangeModel> _modelLst = item.Value;
                                                List<long> _rowIDLst = new List<long>();
                                                _rowIDLst.AddRange(_modelLst.Select(s => s.wToFollowBy).ToList());
                                                _context.Clients.Group(item.Key.ToString()).pushUpdateRowIDLst(__queryName, _rowIDLst);
                                            }
                                        }

                                        if(_quickTran_Request.Count > 0) {
                                            Dictionary<long, List<QuickTranRequestChangeModel>> _modelDict = new Dictionary<long, List<QuickTranRequestChangeModel>>();
                                            foreach (QuickTranRequestChangeModel item in _quickTran_Request) {
                                                if (_modelDict.ContainsKey(item.wToFollowBy)) {
                                                    _modelDict[item.wToFollowBy].Add(item);
                                                } else {
                                                    _modelDict.Add(item.wToFollowBy, new List<QuickTranRequestChangeModel>() { item });
                                                }
                                            }
                                            foreach (var item in _modelDict) {
                                                QuickTranRequestChangeModel _model = item.Value[0];
                                                string fromFollowBy = "IPAD_" + _model.wFromFollowBy.ToString();
                                                string toFollowBy = "IPAD_" + _model.wToFollowBy.ToString();
                                                var connectedUser = RollsMaryHub.ConnectedUserRids;
                                                if (connectedUser.ContainsValue(toFollowBy)) {
                                                    _context.Clients.Group(toFollowBy).pushQuickTranRequest(_model, "request");
                                                } else {
                                                    _context.Clients.Group(fromFollowBy).pushQuickTranRequest(_model, "noLogin");
                                                }
                                            }
                                        }

                                        if (_quickTran_Confirm.Count > 0) {
                                            Dictionary<int, List<QuickTranRequestChangeModel>> _modelDict = new Dictionary<int, List<QuickTranRequestChangeModel>>();
                                            foreach (QuickTranRequestChangeModel item in _quickTran_Confirm) {
                                                if (_modelDict.ContainsKey(item.wCompNo)) {
                                                    _modelDict[item.wCompNo].Add(item);
                                                } else {
                                                    _modelDict.Add(item.wCompNo, new List<QuickTranRequestChangeModel>() { item });
                                                }
                                            }
                                            foreach (var item in _modelDict) {
                                                List<QuickTranRequestChangeModel> _modelLst = item.Value;
                                                List<long> _rowIDLst = new List<long>();
                                                _rowIDLst.AddRange(_modelLst.Select(s => s.wToFollowBy).ToList());
                                                _context.Clients.Group(item.Key.ToString()).pushUpdateRowIDLst(__queryName, _rowIDLst);
                                            }

                                            string fromFollowBy = "IPAD_" + _quickTran_Confirm.Select(x => x.wFromFollowBy).Distinct().FirstOrDefault().ToString();
                                            string toFollowBy = "IPAD_" + _quickTran_Confirm.Select(x => x.wToFollowBy).Distinct().FirstOrDefault().ToString();
                                            _context.Clients.Group(fromFollowBy).pushQuickTranRequest(_quickTran_Confirm[0], "confirm");
                                            _context.Clients.Group(toFollowBy).pushQuickTranRequest(_quickTran_Confirm[0], "confirm");
                                        }

                                        if (_quickTran_Cancel.Count > 0) {
                                            string fromFollowBy = "IPAD_" + _quickTran_Cancel.Select(x => x.wFromFollowBy).Distinct().FirstOrDefault().ToString();
                                            string toFollowBy = "IPAD_" + _quickTran_Cancel.Select(x => x.wToFollowBy).Distinct().FirstOrDefault().ToString();
                                            string cancelFollowBy = "IPAD_" + _quickTran_Cancel.Select(x => x.wUpdBy).Distinct().FirstOrDefault().ToString();
                                            //if (fromFollowBy.Equals(cancelFollowBy)) {
                                                _context.Clients.Group(fromFollowBy).pushQuickTranRequest(_quickTran_Cancel[0], "canceled");
                                                _context.Clients.Group(toFollowBy).pushQuickTranRequest(_quickTran_Cancel[0], "beingCancel");
                                            //} else {
                                            //    _context.Clients.Group(fromFollowBy).pushQuickTranRequest(_quickTran_Cancel[0], "beingCancel");
                                            //    _context.Clients.Group(toFollowBy).pushQuickTranRequest(_quickTran_Cancel[0], "canceled");
                                            //}
                                        }

                                    }
                                }
                                DateTime _latestUpdateTime = Func.GetLatestUpdateTime<DateTime>(TableName, __connectionStr);
                                Func.SetLatestUpdateTime(__queryName, null, __connectionStr);
                                LastValue = _latestUpdateTime;
                            }
                        }
                    }
                }
            } catch (Exception _ex) {
                Console.WriteLine(_ex.Message);
                EventLog.WriteEntry("RollsMarySignalRService", "SignalR Push Data Error:" + _ex.Message, EventLogEntryType.Error);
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