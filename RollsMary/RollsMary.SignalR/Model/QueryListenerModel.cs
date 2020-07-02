using Microsoft.AspNet.SignalR;
using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using NLog;
using RollsMary.SignalR.Constants;
using RollsMary.SignalR.Helper;
using RollsMary.SignalR.Hubs;
using RollsMary.SignalR.Model.SUNERP;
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
        private string __queryDBName = "";

        Logger __logger = NLog.LogManager.GetCurrentClassLogger();
        //public event UserChangeLogDelegate OnUserChangeLogChanged;
        //public event SessionChangedDelegate OnSessionChanged;
        //public event UserCreditAdjTranChangedDelegate OnUserCreditAdjTranChanged;
        //public event DayGameBetHistChangedDelegate OnDayGameBetHistChanged;
        //public event UserMsgChangedDelegate OnUserMsgChanged;
        //public event DailyMessageChangedDelegate OnDailyMessageChanged;
        //public event ServiceParameterChangedDelegate OnServiceParameterChanged;

        #endregion private properties

        //Constructor
        public QueryListenerModel(string pConnectionStr, string pQueryName, string pQueryType, string pObserveCmd, string pAnalyseCmd, DateTime pLastestUpdatetime, string pTableName, string pExtraCondition, string pDBName) {
            __connectionStr = pConnectionStr;
            __observeCmd = pObserveCmd;
            __analyseCmd = pAnalyseCmd;
            __queryName = pQueryName;
            __queryType = pQueryType;
            __lastValue = pLastestUpdatetime;
            __tableName = pTableName;
            __extraCondition = pExtraCondition;
            __queryDBName = pDBName;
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

                if (__queryDBName == "SUNERP") {
                    return Constants.ConstantString.SUNERPCONDITION_UPDATE_DATE_STR;
                } else {
                    return Constants.ConstantString.CONDITION_UPDATE_DATE_STR;
                }
            }
        }

        public string ConditionUpdateTimeAnalyseStr {
            get {
                if (LastValue == null || LastValue.ToString() == "" || AnalyseCmd.ToUpper().Contains("EXEC"))
                    return "";

                if (__queryDBName == "SUNERP") {
                    return Constants.ConstantString.SUNERPCONDITION_UPDATE_DATE_STR;
                } else {
                    return Constants.ConstantString.CONDITION_UPDATE_DATE_STR;
                }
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
                } catch (Exception _ex) {
                    Utils.LogError(__logger, __queryDBName + " rebind failed : " + _ex.Message)
                     .LogField("query_db", __queryDBName)
                     .LogField("query_name", __queryName)
                     .LogField("table_name", __tableName)
                     .Log();

                    System.Threading.Thread.Sleep(5000);
                }
            }
        }

        private void dependency_OnDataChangedDelegate(object sender, SqlNotificationEventArgs e) {
            if (e.Type != SqlNotificationType.Change) {
                Utils.LogInfo(__logger, __queryDBName + " special event triggered: " + ((SqlNotificationType)e.Type).ToString() + ", " + ((SqlNotificationInfo)e.Info).ToString() + ", " + ((SqlNotificationSource)e.Source).ToString())
                     .LogField("query_db", __queryDBName)
                     .LogField("query_name", __queryName)
                     .LogField("table_name", __tableName)
                     .Log();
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

                            ProcessDataChanged(_tbl);

                            if (__queryType == QueryType.COUNT) {
                                if (__queryDBName == "SUNERP") {
                                    DateTime _latestUpdateTime = Func.GetSUNERPLatestUpdateTime<DateTime>(TableName, __connectionStr);
                                    Func.SetLatestUpdateTime(__queryName, null, __connectionStr);
                                    LastValue = _latestUpdateTime;
                                } else {
                                    DateTime _latestUpdateTime = Func.GetLatestUpdateTime<DateTime>(TableName, __connectionStr);
                                    Func.SetLatestUpdateTime(__queryName, null, __connectionStr);
                                    LastValue = _latestUpdateTime;
                                    //long _maxRowID = Func.GetMaxRowID<long>(TableName, __connectionStr);
                                    //Func.SetMaxRowID(__queryName, _maxRowID, __connectionStr);
                                }
                            } else if (__queryType == QueryType.CHANGE) {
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
                Utils.LogError(__logger, __queryDBName + " push data failed: " + _ex.Message)
                     .LogField("query_db", __queryDBName)
                     .LogField("query_name", __queryName)
                     .LogField("table_name", __tableName)
                     .Log();
            } finally {
                RebindDependency();
            }
        }

        public void ProcessDataChanged(DataTable _tbl) {
                            if (__queryType == QueryType.COUNT) {
                                if (__queryDBName == "SUNERP") {
                                    List<SUNERPDataAnalyseCountModel> _dataList = _tbl.DataTableToList<SUNERPDataAnalyseCountModel>();
                                    if (_dataList.Count() > 0) {
                                        SUNERPDataAnalyseCountModel _model = _tbl.DataTableToList<SUNERPDataAnalyseCountModel>().OrderByDescending(od => od.UpdDT).FirstOrDefault();
                                        _model.RecCount = _dataList.Count();

                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();


                                        if (__queryName == QueryName.CageAgentApplication.ToString()) {
                                            _context.Clients.All.pushUpdateCageAgentApplicationCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.MemberAgentApplication.ToString()) {
                                            _context.Clients.All.pushUpdateMemberAgentApplicationCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.CentralCreditAgentApplication.ToString()) {
                                            _context.Clients.All.pushUpdateCentralCreditAgentApplicationCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.AccountAgentApplication.ToString()) {
                                            _context.Clients.All.pushUpdateAccountAgentApplicationCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.PitRequest.ToString()) {
                                            _context.Clients.Group(_model.CompNo.ToString()).pushUpdatePitRequestCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.RemittanceTranExchange.ToString()) {
                                            _context.Clients.Group(_model.CompNo.ToString()).pushUpdateRemittanceTranExchangeCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.PitShift.ToString()) {
                                            List<PitNotificationCountModel> _modelList = _tbl.DataTableToList<PitNotificationCountModel>().ToList();
                                            foreach (var item in _modelList) {
                                                _context.Clients.Group(item.CageCodeIn).pushPitNotification(item);
                                            }
                                        } else if (__queryName == QueryName.SUNERP_TelebetTranFundInRequest) {
                                            _context.Clients.Group(_model.CompNo.ToString()).pushUpdateTelebetTranFundInRequestCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.SUNERP_TelebetPropsChipTranRequest) {
                                            _context.Clients.Group(_model.CompNo.ToString()).pushUpdateTelebetTranFundInRequestCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.SUNERP_TelebetTranList) {
                                            _context.Clients.Group(_model.CompNo.ToString()).pushUpdateTelebetTranListCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.SUNERP_PokerTranCentreRequest) {
                                            _context.Clients.Group(_model.CompNo.ToString()).pushUpdateCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        } else if (__queryName == QueryName.RemittanceShift.ToString()) {
                                            _context.Clients.Group(_model.CompNo.ToString()).pushUpdateRemittanceShiftCount(__queryName, _model.RecCount, _model.ShiftDate, _model.UpdByName);
                                        } else {
                                            _context.Clients.Group(_model.CompNo.ToString()).pushUpdateCount(__queryName, _model.RecCount, _model.ShiftDate, _model.Shift, _model.UpdByName);
                                        }

                                        Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, record update count: " + _dataList.Count().ToString())
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                    }
                                } else {
                                    List<DataAnalyseCountModel> _dataList = _tbl.DataTableToList<DataAnalyseCountModel>();
                                    if (_dataList.Count() > 0) {
                                        DataAnalyseCountModel _model = _tbl.DataTableToList<DataAnalyseCountModel>().OrderByDescending(od => od.wUpdDt).FirstOrDefault();
                                        _model.wCount = _dataList.Count();

                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                        if (__queryName == QueryName.CompShift.ToString()) {
                                            _context.Clients.Group(_model.wCageCodeIn.ToString()).pushCompShiftCut(_model.wShiftDate, _model.wShift, _model.wUpdByName);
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
                                        } else if (__queryName == QueryName.CRM_CashTransferRefund) {
                                            _context.Clients.All.pushUpdateCashTransferRefundCount(__queryName, _model.wCount, _model.wShiftDate, _model.wShift, _model.wUpdByName);
                                        } else {
                                            _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateCount(__queryName, _model.wCount, _model.wShiftDate, _model.wShift, _model.wUpdByName);
                                        }

                                        Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, record update count: " + _dataList.Count().ToString())
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                    }
                                }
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

                                        Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_model))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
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

                                            if (_rowIDList.Count() > 0)
                                                Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_rowIDList.FirstOrDefault()))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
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

                                            if (_functionCdList.FirstOrDefault() != null)
                                                Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_functionCdList.FirstOrDefault()))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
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

                                            if (_itemCodeList.FirstOrDefault() != null)
                                                Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_itemCodeList.FirstOrDefault()))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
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

                                            if (_userIDList.FirstOrDefault() != null)
                                                Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_userIDList.FirstOrDefault()))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                        }
                                    }
                                } else if (__queryName == QueryName.CustomerTelebetLog) {
                                    List<CustomerTelebetLogChangeModel> _dataList = _tbl.DataTableToList<CustomerTelebetLogChangeModel>();
                                    if (_dataList.Count() > 0) {
                                        CustomerTelebetLogChangeModel _model = _dataList.OrderByDescending(od => od.RowID).FirstOrDefault();

                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                        List<long> _rowIDList = _tbl.DataTableToList<CustomerTelebetLogChangeModel>().Select(s => s.RowID).ToList();
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateRowID(__queryName, _rowIDList.FirstOrDefault());

                                        if (_rowIDList.Count() > 0)
                                            Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_rowIDList.FirstOrDefault()))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                    }
                                } else if (__queryName == QueryName.CustExtRollRequest) {
                                    List<CustExtRollRequestChangeModel> _dataList = _tbl.DataTableToList<CustExtRollRequestChangeModel>();
                                    if (_dataList.Count() > 0) {
                                        CustExtRollRequestChangeModel _model = _dataList.OrderByDescending(od => od.RowID).FirstOrDefault();

                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                        List<long> _rowIDList = _tbl.DataTableToList<CustExtRollRequestChangeModel>().Select(s => s.RowID).ToList();
                                        _context.Clients.Group(_model.wCompNo.ToString()).pushUpdateRowID(__queryName, _rowIDList.FirstOrDefault());

                                        if (_rowIDList.Count() > 0)
                                            Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_rowIDList.FirstOrDefault()))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                    }
                                } else if (__queryName == QueryName.PushData) {
                                    List<PushDataChangeModel> _pushDataList = _tbl.DataTableToList<PushDataChangeModel>();
                                    if (_pushDataList.Count() > 0) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                        foreach (PushDataChangeModel _pd in _pushDataList) {
                                            _context.Clients.Group(_pd.wType + "_" + _pd.wTarget).pushDeviceData(_pd.wValue, _pd.wType);

                                            Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_pd))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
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

                                        Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_model))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                    }
                                } else if (__queryName == QueryName.QuickTranRequest.ToString()) {
                                    //ipad quicktran
                                    List<DataAnalyseCountModel> _dataList = _tbl.DataTableToList<DataAnalyseCountModel>();
                                    if (_dataList.Count() > 0) {
                                        List<QuickTranRequestChangeModel> _modelList = _tbl.DataTableToList<QuickTranRequestChangeModel>().ToList();
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();
                                        var connectedDeviceID = RollsMaryHub.ConnectedDeviceID;
                                        List<string> lsNoLogin = new List<string>();
                                        List<string> lsLogin = new List<string>();
                                        foreach (var item in _modelList) {
                                            if (item.wAction == "REQUEST") {
                                                if (connectedDeviceID.Contains(item.wToDeviceUID)) {
                                                    _context.Clients.Group("IPAD_" + item.wToDeviceUID).pushQuickTranRequest(item, "request");
                                                    if (!lsLogin.Contains(item.wFromDeviceUID)) {
                                                        lsLogin.Add(item.wFromDeviceUID);
                                                    }
                                                } else {
                                                    if (!lsNoLogin.Contains(item.wFromDeviceUID)) {
                                                        lsNoLogin.Add(item.wFromDeviceUID);
                                                    }
                                                }
                                            } else if (item.wAction == "CONFIRM") {
                                                _context.Clients.Group("IPAD_" + item.wFromDeviceUID).pushQuickTranRequest(item, "confirm");
                                                _context.Clients.Group("IPAD_" + item.wToDeviceUID).pushQuickTranRequest(item, "confirm");
                                            } else if (item.wAction == "CANCEL") {
                                                _context.Clients.Group("IPAD_" + item.wFromDeviceUID).pushQuickTranRequest(item, "canceled");
                                                _context.Clients.Group("IPAD_" + item.wToDeviceUID).pushQuickTranRequest(item, "beingCancel");
                                            } else if (item.wAction == "UPDATE") {
                                                _context.Clients.Group(item.wCompNo.ToString()).pushUpdateRowIDLst(__queryName, null);
                                            }

                                            Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(item))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                        }

                                        foreach (var item in lsNoLogin.Except(lsLogin)) {
                                            _context.Clients.Group("IPAD_" + item).pushQuickTranRequest(_modelList.Where(x => x.wFromDeviceUID == item).FirstOrDefault(), "noLogin");
                                        }
                                    }
                                } else if (__queryName == QueryName.CRM_AllotmentHotelDaily) {
                                    var _message = string.Empty;
                                    var _lst = _tbl.DataTableToList<CRM.AllotmentHotelDailyChangeModel>();

                                    if (_lst?.Count > 0)
                                        _message = JsonConvert.SerializeObject(_lst.Select(item => item.wDate).Distinct(), Formatting.None, new IsoDateTimeConverter { DateTimeFormat = "yyyy-MM-dd" });

                                    if (!string.IsNullOrWhiteSpace(_message)) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<CRMHub>();
                                        _context.Clients.All.PushCRMDataChanged(__queryName, _message);

                                        Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, message: " + _message)
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                    }
                                } else if (__queryName == QueryName.CRM_DeptRespRoom) {
                                    var _message = string.Empty;
                                    var _lst = _tbl.DataTableToList<CRM.DeptRespRoomChangeModel>();

                                    if (_lst?.Count(item => item != null) > 0)
                                        _message = JsonConvert.SerializeObject(_lst.Where(item => item != null).Distinct(), Formatting.None, new IsoDateTimeConverter { DateTimeFormat = "yyyy-MM-dd" });

                                    if (!string.IsNullOrWhiteSpace(_message)) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<CRMHub>();
                                        _context.Clients.All.PushCRMDataChanged(__queryName, _message);

                                        Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, message: " + _message)
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                    }
                                } else if (__queryName == QueryName.CRM_ReqBookingFilterLog) {
                                    var _lst = _tbl.DataTableToList<CRM.ReqBookingFilterLogChangeModel>();

                                    if (_lst?.Count > 0) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<CRMHub>();

                                        foreach (var item in _lst) {
                                            _context.Clients.All.PushCRMDataChanged(__queryName, string.Format("Usr={0}&Qty={1}", item.wUserRid.ToString(), item.wProgressQty.ToString()));

                                            Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(item))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                        }
                                    }
                                } else if (__queryName == QueryName.IVRActionVerifyRequest) {
                                    List<IVRActionVerifyRequestChangeModel> _IVRActionVerifyRequestList = _tbl.DataTableToList<IVRActionVerifyRequestChangeModel>();
                                    if (_IVRActionVerifyRequestList.Count() > 0) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<RollsMaryHub>();

                                        foreach (IVRActionVerifyRequestChangeModel _pd in _IVRActionVerifyRequestList) {
                                            _context.Clients.Group("CISCO_" + _pd.wTelExt_In).pushIVRActionVerifyRequestData(_pd.wGuid, _pd.wStatus);

                                            Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, model data: " + JsonConvert.SerializeObject(_pd))
                                                .LogField("query_db", __queryDBName)
                                                .LogField("query_name", __queryName)
                                                .LogField("table_name", __tableName)
                                                .Log();
                                        }
                                    }
                                } else if (__queryName == QueryName.CRM_DeptReqRoom) {
                                    var _message = string.Empty;
                                    var _lst = _tbl.DataTableToList<CRM.DeptReqRoomChangeModel>();

                                    if (_lst?.Count(item => item != null) > 0)
                                        _message = JsonConvert.SerializeObject(_lst.Where(item => item != null).Distinct(), Formatting.None, new IsoDateTimeConverter { DateTimeFormat = "yyyy-MM-dd" });

                                    if (!string.IsNullOrWhiteSpace(_message)) {
                                        var _context = GlobalHost.ConnectionManager.GetHubContext<CRMHub>();
                                        _context.Clients.All.PushCRMDataChanged(__queryName, _message);

                                        Utils.LogInfo(__logger, __queryDBName + " message pushed to SignalR, message: " + _message)
                                             .LogField("query_db", __queryDBName)
                                             .LogField("query_name", __queryName)
                                             .LogField("table_name", __tableName)
                                             .Log();
                                    }
                                }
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