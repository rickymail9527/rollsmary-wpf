using RollsMary.SignalR.DataContext;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.SignalR {
    public static class Func {
        public static T GetMaxRowID<T>(string pTableName, string pConnectionStr) {
            T _rtnRowID = default(T);

            try {
                List<T> _rtnList = new List<T>();
                string _cmdStr = "SELECT CAST(COALESCE(MAX(RowID), -2) as BIGINT) FROM " + pTableName;

                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(pConnectionStr)) {
                    _rtnList = _db.ExecuteQuery(typeof(T), _cmdStr).Cast<T>().ToList();
                }

                _rtnRowID = (_rtnList.Count > 0) ? _rtnList[0] : default(T);
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }

            return _rtnRowID;
        }

        public static void SetMaxRowID(string pQueryName, long pLastRowID, string pConnectionStr) {
            try {
                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(pConnectionStr)) {
                    string _errMsg = "";
                    long _currRowID = _db.SetQueryNotificationLastRowID(pQueryName, pLastRowID, ref _errMsg);

                    if (_errMsg != "")
                        throw new Exception(_errMsg);
                }
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }
        }

        public static T GetLatestUpdateTime<T>(string pTableName, string pConnectionStr) {
            T _rtnUpdateTime = default(T);

            try {
                List<T> _rtnList = new List<T>();
                string _cmdStr = "SELECT CAST(COALESCE(MAX([wUpdDt]), GETDATE()) as DATETIME2) FROM " + pTableName;

                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(pConnectionStr)) {
                    _rtnList = _db.ExecuteQuery(typeof(T), _cmdStr).Cast<T>().ToList();
                }

                _rtnUpdateTime = (_rtnList.Count > 0) ? _rtnList[0] : default(T);
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }

            return _rtnUpdateTime;
        }

        public static T GetSUNERPLatestUpdateTime<T>(string pTableName, string pConnectionStr) {
            T _rtnUpdateTime = default(T);

            try {
                List<T> _rtnList = new List<T>();
                string _cmdStr = "SELECT CAST(COALESCE(MAX([UpdDT]), GETDATE()) as DATETIME2) FROM " + pTableName;

                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(pConnectionStr)) {
                    _rtnList = _db.ExecuteQuery(typeof(T), _cmdStr).Cast<T>().ToList();
                }

                _rtnUpdateTime = (_rtnList.Count > 0) ? _rtnList[0] : default(T);
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }

            return _rtnUpdateTime;
        }

        public static void SetLatestUpdateTime(string pQueryName, DateTime? pLatestUpdateTime, string pConnectionStr) {
            try {
                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(pConnectionStr)) {
                    string _errMsg = "";
                    long _currRowID = _db.SetQueryNotificationLatestUpdateTime(pQueryName, pLatestUpdateTime, ref _errMsg);

                    if (_errMsg != "")
                        throw new Exception(_errMsg);
                }
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }
        }

        public static List<int> GetActiveCompNoList(string pConnectionStr) {
            List<int> _compNoList = new List<int>();

            try {
                string _cmdStr = "SELECT wCompNo FROM mCompany WHERE wStatus = 'A'";

                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(pConnectionStr)) {
                    _compNoList = _db.ExecuteQuery(typeof(int), _cmdStr).Cast<int>().ToList();
                }
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw ex;
            }

            return _compNoList;
        }
    }
}
