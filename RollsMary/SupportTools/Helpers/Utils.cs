using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using System.Web.Routing;
using RollexSupportTools.Models;
using System.Net;
using Microsoft.AspNet.Identity;
using System.ComponentModel;

namespace RollexSupportTools.Helpers {
    public class Utils {
        private static RollexInternalDataContext internalContext;

        public Utils() {
            internalContext = new RollexInternalDataContext();
        }

        public enum FunctionName {
            LOGIN,
            REGISTER,
            CHANGE_AGENT_LINE,
            RECAL_AGENT_BALANCE
        }

        public struct DatabaseName {
            public const string ROLLEX_SUNCITY = "1";
            public const string ROLLEX_CALI = "2";
        }

        public struct ViewData {
            public const string SelectSuncity = "SelectSuncity";
            public const string SelectCali = "SelectCali";
            public const string SelectJiuDing = "SelectJiuDing";
            public const string HiddenSuncity = "HiddenSuncity";
            public const string HiddenCali = "HiddenCali";
            public const string HiddenJiuDing = "HiddenJiuDing";
        }

        public void InsertFunctionLog(string pUsrID, string pFnName, char pStatus, string pScript, string pDatabaseName, string pServerName, string pRmark) {
            try {
                eFunctionLog functionLog = new eFunctionLog() {
                    wUsrId = pUsrID,
                    wFnName = pFnName,
                    wStatus = pStatus,
                    wScriptContext = pScript,
                    wDatabaseName = pDatabaseName,
                    wServerName = pServerName,
                    wRemark = pRmark,
                    wUpdDt = DateTime.Now
                };
                internalContext.eFunctionLogs.InsertOnSubmit(functionLog);
                internalContext.SubmitChanges();
                //return RedirectToAction("Index");
            } catch (Exception e) {
                //return View(model);
            }
        }

        public string StrToUpperAndTrim(string pValue) {
            return pValue.ToUpper().Trim();
        }

        public void Sendmail(string pReceiver, string pSubject, string pBody) {
            // Gmail Address from where you send the mail
            var fromAddress = "a348652734568@gmail.com";
            // any address where the email will be sending
            var toAddress = pReceiver;
            //Password of your gmail address
            const string fromPassword = "aa123465";
            // Passing the values and make a email formate to display
            string subject = pSubject;
            string body = pBody;
            // smtp settings
            var smtp = new System.Net.Mail.SmtpClient();
            {
                smtp.Host = "smtp.gmail.com";
                smtp.Port = 587;
                smtp.EnableSsl = true;
                smtp.DeliveryMethod = System.Net.Mail.SmtpDeliveryMethod.Network;
                smtp.Credentials = new NetworkCredential(fromAddress, fromPassword);
                smtp.Timeout = 20000;
            }
            // Passing values to smtp object
            smtp.Send(fromAddress, toAddress, subject, body);


        }

        public string[] GetDBList(string pValue) {
            string[] _Dbs = pValue.Split(',');
            return _Dbs;
        }

        public bool CheckDBAccessRight(string[] pValue) {



            return true;
        }
    }
}