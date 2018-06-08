using Microsoft.AspNet.SignalR;
using RollsMary.SiteSignalR.DataContext;
using RollsMary.SiteSignalR.Hubs;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Linq;
using System.Security.Permissions;

namespace RollsMary.SiteSignalR.Model {
    public class QueryListenerModel {
        private SqlConnection __conn = null;
        private const string ANALYSE_CMD = "SELECT [wIsOnline] FROM [dbo].[mIIS]";
        private DateTime __lastRun;

        //Constructor
        public QueryListenerModel(string pConnectionStr) {
            __conn = new SqlConnection(pConnectionStr);
            __lastRun = DateTime.UtcNow;
            RebindDependency();
        }

        private void RebindDependency() {
            if (!CheckUserPermissions())
                EventLog.WriteEntry("RollsMarySiteSignalRService", "Site SignalR Check User Permissions Failed", EventLogEntryType.Error);

            bool _sqlDependencyResult = false;
            while (!_sqlDependencyResult) {
                try {
                    using (SqlCommand _sqlObserveCmd = new SqlCommand(ANALYSE_CMD, __conn)) {
                        _sqlObserveCmd.Notification = null;
                        SqlDependency dependency = new SqlDependency(_sqlObserveCmd);

                        dependency.OnChange += new OnChangeEventHandler(dependency_OnDataChangedDelegate);
                        _sqlDependencyResult = true;

                        if (__conn.State != ConnectionState.Open) __conn.Open();
                        //Execute once
                        using (SqlDataReader _reader = _sqlObserveCmd.ExecuteReader()) {
                        }
                    }
                } catch (Exception) {
                    System.Threading.Thread.Sleep(5000);
                }
            }

        }

        private void dependency_OnDataChangedDelegate(object sender, SqlNotificationEventArgs e) {
            if (e.Type != SqlNotificationType.Change) {
                EventLog.WriteEntry("RollsMarySiteSignalRService", "Site SignalR Broker Service Special Type: " + SqlNotificationType.Change.ToString(), EventLogEntryType.Information);
                return;
            }

            //sql notification will have been used up at this stage - will be rebined later in code
            SqlDependency dependency = sender as SqlDependency;
            dependency.OnChange -= new OnChangeEventHandler(dependency_OnDataChangedDelegate);

            try {
                List<GetChangeUpdatedIISResult> _rtnList = SiteSignalRInfo.GetChangeUpdatedIIS(__lastRun);

                if (_rtnList.Count() > 0) {
                    var _context = GlobalHost.ConnectionManager.GetHubContext<SiteSignalRHub>();

                    _rtnList.Select(q => q.wCompNo).Distinct().ToList().ForEach(wCompNo => {
                        GetChangeUpdatedIISResult _item = _rtnList.Where(s => s.wCompNo == wCompNo).FirstOrDefault();
                        _context.Clients.Group(wCompNo.ToString()).pushUpdateSiteSignalR(_item.wAddress, _item.wIsOnline);
                    });

                    __lastRun = DateTime.UtcNow;
                }

            } catch (Exception _ex) {
                Console.WriteLine(_ex.Message);
                EventLog.WriteEntry("RollsMarySiteSignalRService", "Site SignalR Push Data Error:" + _ex.Message, EventLogEntryType.Error);
            } finally {
                RebindDependency();
            }
        }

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
    }
}
