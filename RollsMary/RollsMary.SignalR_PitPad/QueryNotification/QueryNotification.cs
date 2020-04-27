using RollsMary.SignalR_PitPad;
using RollsMary.SignalR_PitPad.DataContext;
using RollsMary.SignalR_PitPad.Model;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using RollsMary.SignalR_PitPad.QueryNotification;

namespace RollsMary.QueryNotification {
    public class Core {
        private const bool IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY = true;
        private const string RM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";
        private const string SUNERP_CONNECTION_STR = "RollsMary.Data.Properties.Settings.SUNERPConnectionString";

        private List<GetQueryNotification_PitPadResult> __observeQueryLst = new List<GetQueryNotification_PitPadResult>();
        private Dictionary<string, QueryListenerModel> __nameToQueryListener = new Dictionary<string, QueryListenerModel>();
        private string __connectionStr = ConfigurationManager.ConnectionStrings[RM_CONNECTION_STR].ConnectionString;
        private string __sunerpConnectionStr = ConfigurationManager.ConnectionStrings[SUNERP_CONNECTION_STR].ConnectionString;
        private bool __disposed = false;

        private RabbitClient __rabbitClient;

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
                SqlDependency.Stop(__sunerpConnectionStr);
            }

            GC.SuppressFinalize(this);
        }

        public Core() {
            if (string.IsNullOrEmpty(__sunerpConnectionStr))
                throw new Exception("Invalid Broker Connection String");

            if (!IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                SqlDependency.Stop(__sunerpConnectionStr);
                SqlDependency.Start(__sunerpConnectionStr);

                SqlDependency.Stop(__connectionStr);
                SqlDependency.Start(__connectionStr);
            }
            __observeQueryLst = GetQueryNotification();

            foreach (GetQueryNotification_PitPadResult _qn in __observeQueryLst) {
                string _dbStrName = ConfigurationManager.AppSettings[_qn.DBName + "_CONNECTION_STR"];

                if (!string.IsNullOrEmpty(_dbStrName)) {
                    string _dbConnStr = ConfigurationManager.ConnectionStrings[_dbStrName].ConnectionString;

                    if (!string.IsNullOrEmpty(_dbConnStr)) {
                        if (!IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                            // Update SUNERP.dbo.QueryNotification's LastestUpdateTime
                            if (_qn.LastestUpdateTime == null) {
                                var _latestUpdateTime = Func.GetSUNERPLatestUpdateTime<DateTime>(_qn.TableName, _dbConnStr);

                                if (_latestUpdateTime != null) {
                                    _qn.LastestUpdateTime = _latestUpdateTime;
                                    SetLatestUpdateTime(_qn.QueryName, _qn.LastestUpdateTime);
                                }
                            }
                        }

                        __nameToQueryListener[_qn.QueryName] = new QueryListenerModel(_dbConnStr, _qn.QueryName, _qn.RecType, _qn.ObserveCmd, _qn.AnalyseCmd, _qn.LastestUpdateTime ?? DateTime.Now, _qn.TableName, _qn.ExtraCondition, _qn.DBName);
                    }
                }
            }

            if (IS_USE_RABBITMQ_INSTEAD_OF_SQL_DEPENDENCY) {
                var _queryNames = __nameToQueryListener.Keys;    // Use query name as routing key. 
                __rabbitClient = new RabbitClient();
                __rabbitClient.StartService(_queryNames);
                __rabbitClient.OnQueryNotificationDataReceived += (sender, data) => {
                    if (__disposed) {
                        return;
                    }

                    __nameToQueryListener[data.QueryName].ProcessDataChanged(data.DataTable);
                };
            }
            else {
                foreach (QueryListenerModel _ql in __nameToQueryListener.Values) {
                    _ql.RebindDependency();
                }
            }
        }

        public List<GetQueryNotification_PitPadResult> GetQueryNotification() {
            List<GetQueryNotification_PitPadResult> _rtnList = new List<GetQueryNotification_PitPadResult>();
            try {
                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(__sunerpConnectionStr)) {
                    string _errMsg = "";
                    _rtnList = _db.GetQueryNotification_PitPad().ToList();

                    if (_errMsg != "")
                        throw new Exception(_errMsg);
                }
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }
            return _rtnList;
        }

        public void SetLatestUpdateTime(string pQueryName, DateTime? pLatestUpdateTime) {
            try {
                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(__sunerpConnectionStr)) {
                    string _errMsg = "";
                    long _currRowID = _db.SetQueryNotification_PitPadLatestUpdateTime(pQueryName, pLatestUpdateTime, ref _errMsg);

                    if (_errMsg != "")
                        throw new Exception(_errMsg);
                }
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }
        }
    }
}
