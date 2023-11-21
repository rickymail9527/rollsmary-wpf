using NLog;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Reflection;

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
            MailAddress _fromAddress = new MailAddress(pUsername, "No-Reply-Rolling System");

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

        public static List<T> DataTableToList<T>(this DataTable table) where T : class, new() {
            try {
                List<T> list = new List<T>();

                foreach (var row in table.AsEnumerable()) {
                    T obj = new T();

                    foreach (var prop in obj.GetType().GetProperties()) {
                        try {
                            PropertyInfo propertyInfo = obj.GetType().GetProperty(prop.Name);

                            Type _t = Nullable.GetUnderlyingType(propertyInfo.PropertyType) ?? propertyInfo.PropertyType;

                            if (row.Table.Columns.Contains(prop.Name)) {
                                object _safeValue = (row[prop.Name] == DBNull.Value) ? null : Convert.ChangeType(row[prop.Name], _t);
                                propertyInfo.SetValue(obj, _safeValue, null);
                            }
                        } catch {
                            continue;
                        }
                    }

                    list.Add(obj);
                }

                return list;
            } catch {
                return null;
            }
        }

        public class LogClass {
            public Logger Logger { get; set; }
            public LogEventInfo EventInfo { get; set; }
        }

        public static LogClass LogInfo(Logger logger, string message) {
            var _eventInfo = new LogEventInfo(LogLevel.Info, logger.Name, message);
            return new LogClass() { Logger = logger, EventInfo = _eventInfo };
        }

        public static LogClass LogWarning(Logger logger, string message) {
            var _eventInfo = new LogEventInfo(LogLevel.Warn, logger.Name, message);
            return new LogClass() { Logger = logger, EventInfo = _eventInfo };
        }

        public static LogClass LogError(Logger logger, string message) {
            var _eventInfo = new LogEventInfo(LogLevel.Error, logger.Name, message);
            return new LogClass() { Logger = logger, EventInfo = _eventInfo };
        }

        public static LogClass LogField(this LogClass logClass, string fieldName, string valueStr) {
            logClass.EventInfo.Properties[fieldName] = valueStr;
            return logClass;
        }

        public static void Log(this LogClass logClass) {
            logClass.Logger.Log(logClass.EventInfo);
        }
    }
}
