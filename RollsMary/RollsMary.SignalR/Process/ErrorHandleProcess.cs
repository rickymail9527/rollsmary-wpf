using RollsMary.SignalR.DataContext;
using RollsMary.SignalR.Helper;
using RollsMary.SignalR.Infos;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR.Process {
	public class ErrorHandleProcess {
		SignalRInfo __info;

		public ErrorHandleProcess() {
			__info = new SignalRInfo();
			CheckSignalRIdle();
		}

		public void CheckSignalRIdle() {
			Task.Factory.StartNew(async () => {
				List<GetQueryNotificationResult> _lst = new List<GetQueryNotificationResult>();
				string _gmailID = __info.GetSysTableValue_ByItemCode("GMAIL_ID");
				string _gmailPW = __info.GetSysTableValue_ByItemCode("GMAIL_PW");
				DateTime _lastUpdateTime;
				while (true) {
					try {
						_lst = __info.GetQueryNotification();
						_lastUpdateTime = _lst.Where(w => w.wQueryName != "QNData").Select(s => s.wLastestUpdateTime).Max().Value;
						if (_lastUpdateTime != null) {
							if (((DateTime.UtcNow.AddHours(8)) - _lastUpdateTime).TotalMinutes > 30) {
								Utils.SendEmail(_gmailID, _gmailPW);
							}
						} else {
							Utils.SendEmail(_gmailID, _gmailPW);
						}
					} catch (Exception _ex) {
						break;
					} finally {
						await Task.Delay(1800000); // half hour
					}
				}
			});
		}
	}
}
