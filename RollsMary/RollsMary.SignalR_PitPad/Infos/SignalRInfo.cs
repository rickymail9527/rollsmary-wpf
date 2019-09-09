using RollsMary.SignalR_PitPad.DataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR_PitPad.Infos {
	public class SignalRInfo {
		private const string SUNERP_CONNECTION_STR = "RollsMary.Data.Properties.Settings.SUNERPConnectionString";
        private const string MARY_CONNECTION_STR = "RollsMary.Data.Properties.Settings.RollsMaryConnectionString";

        private string __connectionStr = ConfigurationManager.ConnectionStrings[SUNERP_CONNECTION_STR].ConnectionString;
        private string __maryconnectionStr = ConfigurationManager.ConnectionStrings[MARY_CONNECTION_STR].ConnectionString;

		public List<GetQueryNotification_PitPadResult> GetQueryNotification() {
			List<GetQueryNotification_PitPadResult> _rtnList = new List<GetQueryNotification_PitPadResult>();
			try {
				using (QueryNotificationDataContext _db = new QueryNotificationDataContext(__connectionStr)) {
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
                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(__connectionStr)) {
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

        public string GetSysTable_ByItemCode(string pItemCode) {
			string _value = string.Empty;
			try {
				using (QueryNotificationDataContext _dc = new QueryNotificationDataContext(__maryconnectionStr)) {
					GetSysTable_ByItemCodeResult _rtn = _dc.GetSysTable_ByItemCode(pItemCode).FirstOrDefault();
					_value = (_rtn != null) ? _rtn.wValue : null;
				}
			} catch (Exception ex) {
				Console.WriteLine(ex.ToString());
				throw new Exception(ex.Message); ;
			}
			return _value;
		}

        public string GetSysTableValue_ByItemCode(string pItemCode) {
            string _value = string.Empty;
            try {
                using (QueryNotificationDataContext _dc = new QueryNotificationDataContext(__connectionStr)) {
                    GetSysTableValue_ByItemCodeResult _rtn = _dc.GetSysTableValue_ByItemCode(pItemCode).FirstOrDefault();
                    _value = (_rtn != null) ? _rtn.ItemValue : null;
                }
            } catch (Exception ex) {
                Console.WriteLine(ex.ToString());
                throw new Exception(ex.Message); ;
            }
            return _value;
        }

        public List<GetCompanyList_PitResult> GetCompanyList_Pit() {
            List<GetCompanyList_PitResult> _rtnList = new List<GetCompanyList_PitResult>();
            try {
                using (QueryNotificationDataContext _db = new QueryNotificationDataContext(__maryconnectionStr)) {
                    string _errMsg = "";
                    _rtnList = _db.GetCompanyList_Pit().ToList();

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
