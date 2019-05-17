using RollsMary.SignalR.DataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR.Infos {
	public class SignalRInfo {
		private const string RM_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";

		private string __connectionStr = ConfigurationManager.ConnectionStrings[RM_CONNECTION_STR].ConnectionString;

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
