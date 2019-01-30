using RollsMary.SignalR_PitPad;
using RollsMary.SignalR_PitPad.DataContext;
using RollsMary.SignalR_PitPad.Model;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;

namespace RollsMary.QueryNotification {
    public class Core {
        private const string RM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";
        private const string SUNERP_CONNECTION_STR = "RollsMary.Data.Properties.Settings.SUNERPConnectionString";

        private List<GetQueryNotification_PitPadResult> __observeQueryLst = new List<GetQueryNotification_PitPadResult>();
        private Dictionary<string, QueryListenerModel> __nameToQueryListener = new Dictionary<string, QueryListenerModel>();
        //private string __connectionStr = ConfigurationManager.ConnectionStrings[RM_CONNECTION_STR].ConnectionString;
        private string __sunerpConnectionStr = ConfigurationManager.ConnectionStrings[SUNERP_CONNECTION_STR].ConnectionString;
        private bool __disposed = false;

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
            //SqlDependency.Stop(__connectionStr);
            SqlDependency.Stop(__sunerpConnectionStr);

            GC.SuppressFinalize(this);
        }

        public Core() {
            if (string.IsNullOrEmpty(__sunerpConnectionStr))
                throw new Exception("Invalid Broker Connection String");

            //SqlDependency.Stop(__connectionStr);
            //SqlDependency.Start(__connectionStr);

            SqlDependency.Stop(__sunerpConnectionStr);
            SqlDependency.Start(__sunerpConnectionStr);

            __observeQueryLst = GetQueryNotification();

            foreach (GetQueryNotification_PitPadResult _qn in __observeQueryLst) {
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
                        // Update RollsMary.dbo.mQueryNotification's wLastestUpdateTime
                        if (_qn.wLastestUpdateTime == null) {
                            var _latestUpdateTime = Func.GetLatestUpdateTime<DateTime>(_qn.wTableName, _dbConnStr);

                            if (_latestUpdateTime != null) {
                                _qn.wLastestUpdateTime = _latestUpdateTime;
                                Func.SetLatestUpdateTime(_qn.wQueryName, _qn.wLastestUpdateTime, __sunerpConnectionStr);
                            }
                        }

                        __nameToQueryListener[_qn.wQueryName] = new QueryListenerModel(_dbConnStr, _qn.wQueryName, _qn.wType, _qn.wObserveCmd, _qn.wAnalyseCmd, _qn.wLastestUpdateTime ?? DateTime.Now, _qn.wTableName, _qn.wExtraCondition);
                    }
                }
            }

            foreach (QueryListenerModel _ql in __nameToQueryListener.Values) {
                _ql.RebindDependency();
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
    }
}
