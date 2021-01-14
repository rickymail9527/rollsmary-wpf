using RollsMary.SignalR.DataContext;
using RollsMary.SignalR.Model;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using RollsMary.SignalR.QueryNotification;

namespace RollsMary.QueryNotification {
    public class Core {
        private const bool IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY = true;
        private const string RM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";
        private const string CRM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.CRMConnectionString";
        private const string SUNERP_CONNECTION_STR = "RollsMary.Data.Properties.Settings.SUNERPConnectionString";

        private List<GetQueryNotificationV3Result> __observeQueryLst;
        private Dictionary<string, QueryListenerModel> __nameToQueryListener = new Dictionary<string, QueryListenerModel>();
        private string __connectionStr = ConfigurationManager.ConnectionStrings[RM_CONNECTION_STR].ConnectionString;
        private string __crmConnectionStr = ConfigurationManager.ConnectionStrings[CRM_CONNECTION_STR].ConnectionString;
        private string __sunerpConnectionStr = ConfigurationManager.ConnectionStrings[SUNERP_CONNECTION_STR].ConnectionString;
        private bool __disposed = false;

        private RabbitClient __rabbitClient;

        NLog.Logger __logger = NLog.LogManager.GetCurrentClassLogger();

        ~Core() { // finalizer
            Dispose();
        }

        public void Dispose() {
            // This object will be cleaned up by the Dispose method.
            // Therefore, you should call GC.SupressFinalize to
            // take this object off the finalization queue
            // and prevent finalization code for this object
            // from executing a second time.
            if (__disposed)
                return;

            __disposed = true;
            if (IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                __rabbitClient?.Dispose();
                __rabbitClient = null;
            }
            else {
                SqlDependency.Stop(__connectionStr);
                SqlDependency.Stop(__crmConnectionStr);
                SqlDependency.Stop(__sunerpConnectionStr);

                __logger.Info("stopped all SqlDependency");
            }
            
            GC.SuppressFinalize(this);
        }

        public Core() {
            if (string.IsNullOrEmpty(__sunerpConnectionStr)) {
                string _errStr = "Invalid broker connection string";
                __logger.Error(_errStr);
                throw new Exception(_errStr);
            }

            if (!IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                __logger.Info("starting RollsMary SqlDependency...");

                SqlDependency.Stop(__connectionStr);
                SqlDependency.Start(__connectionStr);

                __logger.Info("starting CRM SqlDependency...");

                SqlDependency.Stop(__crmConnectionStr);
                SqlDependency.Start(__crmConnectionStr);

                __logger.Info("starting SunERP SqlDependency...");

                SqlDependency.Stop(__sunerpConnectionStr);
                SqlDependency.Start(__sunerpConnectionStr);

                __logger.Info("started all SqlDependency");
            }
            __observeQueryLst = GetQueryNotification();

            foreach (GetQueryNotificationV3Result _qn in __observeQueryLst) {
                //if (_qn.wLastRowID < 0) {
                //    long _maxRID = _qn.wLastRowID > 0 ? _qn.wLastRowID : SignalR.Func.GetMaxRowID<long>(_qn.wTableName, __sunerpConnectionStr);

                //    if (_maxRID > 0) {
                //        _qn.wLastRowID = _maxRID;
                //        SignalR.Func.SetMaxRowID(_qn.wQueryName, _qn.wLastRowID, __sunerpConnectionStr);
                //    }
                //}

                string _dbStrName = ConfigurationManager.AppSettings[_qn.DBName + "_CONNECTION_STR"];

                if (!string.IsNullOrEmpty(_dbStrName)) {
                    string _dbConnStr = ConfigurationManager.ConnectionStrings[_dbStrName].ConnectionString;

                    if (!string.IsNullOrEmpty(_dbConnStr)) {
                        if (!IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                            // Update RollsMary.dbo.mQueryNotification's wLastestUpdateTime
                            if (_qn.LastestUpdateTime == null) {
                                DateTime _latestUpdateTime;
                                if (_qn.DBName == "SUNERP") {
                                    _latestUpdateTime = SignalR.Func.GetSUNERPLatestUpdateTime<DateTime>(_qn.TableName, _dbConnStr);
                                } else {
                                    _latestUpdateTime = SignalR.Func.GetLatestUpdateTime<DateTime>(_qn.TableName, _dbConnStr);
                                }
                                if (_latestUpdateTime != null) {
                                    _qn.LastestUpdateTime = _latestUpdateTime;
                                    SignalR.Func.SetLatestUpdateTime(_qn.QueryName, _qn.LastestUpdateTime, __sunerpConnectionStr);
                                }
                            }
                        }

                        var _lowerQueryName = _qn.QueryName.ToLowerInvariant(); // Use lowercase since we're using lowercase bindingKey/routingKey as the queryName.
                        __nameToQueryListener.Add(_lowerQueryName, new QueryListenerModel(_dbConnStr, _qn.QueryName, _qn.RecType, _qn.ObserveCmd, _qn.AnalyseCmd, _qn.LastestUpdateTime ?? DateTime.Now, _qn.TableName, _qn.ExtraCondition, _qn.DBName));
                    }
                }
            }

            if (IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                __rabbitClient = new RabbitClient();
                __rabbitClient.StartService();
                __rabbitClient.OnQueryNotificationDataReceived += (sender, data) => {
                    if (__disposed) {
                        return;
                    }

                    var _lowerQueryName = data.QueryName.ToLowerInvariant(); // Use lowercase since we're using lowercase bindingKey/routingKey as the queryName.
                    __nameToQueryListener[_lowerQueryName].ProcessDataChanged(data.DataTable);
                };
            }
            else {
                foreach (QueryListenerModel _ql in __nameToQueryListener.Values) {
                    _ql.RebindDependency();
                }
            }
        }

        private List<GetQueryNotificationV3Result> GetQueryNotification() {
            var _rtnList = new List<GetQueryNotificationV3Result>();
            try {
                using (var _db = new QueryNotificationV3DataContext(__sunerpConnectionStr)) {
                    string _errMsg = "";
                    _rtnList = _db.GetQueryNotificationV3().ToList();

                    if (_errMsg != "")
                        throw new Exception(_errMsg);
                }
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }
            return _rtnList;
        }
    }
}
