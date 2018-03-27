using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.SignalR.Helper {
	public static class Utils {
		public static void SendEmail(string pUsername, string pPassword) {
			//send email
			try {
				SendEmailByGmail(
					pUsername,
					pPassword, 
					"mark.yau@acsdev.net,rollex.support@acsdev.net,marco@alliance.hk",
				    "SignalR Error", 
					"Query notification last record idle 60 mins.");
			} catch (Exception ex) {
			}
		}

		public static void SendEmailByGmail(string pUsername, string pPassword, string pTo, string pSubject, string pBody) {
			MailAddress _fromAddress = new MailAddress(pUsername, "No-Reply-Rollex V3 System");

			SmtpClient smtp = new SmtpClient {
				Host = "smtp.gmail.com",
				Port = 587,
				EnableSsl = true,
				DeliveryMethod = SmtpDeliveryMethod.Network,
				UseDefaultCredentials = false,
				Credentials = new NetworkCredential(pUsername, pPassword)
			};

			MailMessage _message = new MailMessage() {
				Subject = pSubject,
				Body = pBody,
				From = _fromAddress
			};

			try {
				if (pTo.IndexOf(",") >= 0) {
					_message.To.Add(new MailAddress(pTo));
				} else {
					foreach (string _to in pTo.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
						_message.To.Add(new MailAddress(_to));
					}
				}
				if (_message.To.Count > 0) {
					smtp.Send(_message);

					// WriteEventLog2(LogSourceType.Error, "Send msg"+_message);
				}
			} catch (Exception ex) {
				//WriteEventLog(LogSourceType.Error, "Outer Layer Enhandled Exception: " + ex.Message + Environment.NewLine + ex.StackTrace);
			}
		}
	}
}
