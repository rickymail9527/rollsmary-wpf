using RollsMary.SignalR.DataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;

namespace RollsMary.SignalR.Infos {
	public class SignalRInfo {
		private const string RM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";
        private const string SUNERP_CONNECTION_STR = "RollsMary.Data.Properties.Settings.SUNERPConnectionString";

		private string __connectionStr = ConfigurationManager.ConnectionStrings[RM_CONNECTION_STR].ConnectionString;
        private string __sunerpConnectionStr = ConfigurationManager.ConnectionStrings[SUNERP_CONNECTION_STR].ConnectionString;

		public List<GetQueryNotificationV3Result> GetQueryNotification() {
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

		public string GetSysTableValue_ByItemCode(string pItemCode) {
			string _value = string.Empty;
			try {
				using (QueryNotificationDataContext _dc = new QueryNotificationDataContext(__connectionStr)) {
					GetSysTable_ByItemCodeResult _rtn = _dc.GetSysTable_ByItemCode(pItemCode).FirstOrDefault();
					_value = (_rtn != null) ? _rtn.wValue : null;
				}
			} catch (Exception ex) {
				Console.WriteLine(ex.ToString());
				throw new Exception(ex.Message); ;
			}
			return _value;
		}
	}
}
