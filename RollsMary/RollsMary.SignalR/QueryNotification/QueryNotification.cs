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

        private List<GetQueryNotificationResult> __observeQueryLst = new List<GetQueryNotificationResult>();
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
            if (string.IsNullOrEmpty(__connectionStr)) {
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

            foreach (GetQueryNotificationResult _qn in __observeQueryLst) {
                //if (_qn.wLastRowID < 0) {
                //    long _maxRID = _qn.wLastRowID > 0 ? _qn.wLastRowID : SignalR.Func.GetMaxRowID<long>(_qn.wTableName, __connectionStr);

                //    if (_maxRID > 0) {
                //        _qn.wLastRowID = _maxRID;
                //        SignalR.Func.SetMaxRowID(_qn.wQueryName, _qn.wLastRowID, __connectionStr);
                //    }
                //}

                string _dbStrName = ConfigurationManager.AppSettings[_qn.wDBName + "_CONNECTION_STR"];

                if (!string.IsNullOrEmpty(_dbStrName)) {
                    string _dbConnStr = ConfigurationManager.ConnectionStrings[_dbStrName].ConnectionString;

                    if (!string.IsNullOrEmpty(_dbConnStr)) {
                        if (!IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                            // Update RollsMary.dbo.mQueryNotification's wLastestUpdateTime
                            if (_qn.wLastestUpdateTime == null) {
                                DateTime _latestUpdateTime;
                                if (_qn.wDBName == "SUNERP") {
                                    _latestUpdateTime = SignalR.Func.GetSUNERPLatestUpdateTime<DateTime>(_qn.wTableName, _dbConnStr);
                                } else {
                                    _latestUpdateTime = SignalR.Func.GetLatestUpdateTime<DateTime>(_qn.wTableName, _dbConnStr);
                                }
                                if (_latestUpdateTime != null) {
                                    _qn.wLastestUpdateTime = _latestUpdateTime;
                                    SignalR.Func.SetLatestUpdateTime(_qn.wQueryName, _qn.wLastestUpdateTime, __connectionStr);
                                }
                            }
                        }

                        __nameToQueryListener[_qn.wQueryName] = new QueryListenerModel(_dbConnStr, _qn.wQueryName, _qn.wType, _qn.wObserveCmd, _qn.wAnalyseCmd, _qn.wLastestUpdateTime ?? DateTime.Now, _qn.wTableName, _qn.wExtraCondition, _qn.wDBName);
                    }
                }
            }

            if (IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                var _queryNames = __nameToQueryListener.Keys;    // Use query name as routing key. 
                __rabbitClient = new RabbitClient();
                __rabbitClient.StartService(_queryNames);
                __rabbitClient.OnQueryNotificationDataReceived += (pSender, pData) => {
                    if (__disposed) {
                        return;
                    }

                    __nameToQueryListener[pData.QueryName].ProcessDataChanged(pData.DataTable);
                };
            }
            else {
                foreach (QueryListenerModel _ql in __nameToQueryListener.Values) {
                    _ql.RebindDependency();
                }
            }
        }

        public List<GetQueryNotificationResult> GetQueryNotification() {
            List<GetQueryNotificationResult> _rtnList = new List<GetQueryNotificationResult>();
            try {
                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(__connectionStr)) {
                    string _errMsg = "";
                    _rtnList = _db.GetQueryNotification().ToList();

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
