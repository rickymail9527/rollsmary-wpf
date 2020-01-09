using PushSharp;
using PushSharp.Android;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Web;
using System.Xml;
using System.Xml.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        Infos.QueueInfo __info = new Infos.QueueInfo();
        // private SuncityPbx.pbxwebservices01SoapClient __wsPbx = new SuncityPbx.pbxwebservices01SoapClient();
        private CRM.SCCRMAPISoapClient __wsCrm = new CRM.SCCRMAPISoapClient();

        public string PostDataToRESTSimple(string endPoint, string paramters, bool pIsAllowAddedExtParam = false, string pExtLogMsg = "", GetApiLogQueueResult pApiLog = null, string pApiName = "") {
            string _responseStr = string.Empty;
            //for Check SmartApi重覆 start
            pExtLogMsg = pExtLogMsg ?? "";
            string _logMsg = string.Empty;
            try {
                QueueUtil.CallPostDataTime++;
                string _extParam = string.Format("&TempCallPostDataCnt={0}&TempWindowDateTime={1}", QueueUtil.CallPostDataTime, DateTime.Now.ToString("HH:mm:ss.ffff"));
                if (pApiLog != null) {
                    _extParam = _extParam + string.Format("&TempFailCnt={0}&TempCurrApiDt={1}&TempUpdDt={2}", pApiLog.wFailCnt, LogUtil.FormatDateLongTime(pApiLog.pCurrApiLogDateTime), LogUtil.FormatDateLongTime(pApiLog.wUpdDt));
                }
                _logMsg = pExtLogMsg.Replace("DS2.SmartApi", "DS2a.SmartApi") + " PostDataToRESTSimple(GetBytes) " + _extParam + paramters ?? "";
                if (pIsAllowAddedExtParam && paramters != null && paramters.Contains("fromRollexSVC")) {
                    paramters = paramters + _extParam;
                }
                //LogUtil.Log(LogType.Debug, _logMsg);  // marco remark at 20170202 
            } catch (Exception _ex) { LogUtil.Log(LogType.Debug, _logMsg + " ,error:" + _ex); }
            //end for check SmartApi重覆

            byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            try {

                HttpWebRequest request = CreateWebRequest(endPoint, bytes.Length);
                if (pApiName == QueueType.SUNApp)
                    request.Accept = "application/vnd.suncitygroup.v1.0+json";
                if (pApiName == QueueType.LUCKY_DRAW || pApiName == QueueType.SMS_OPSMAN || pApiName == QueueType.SMS_V2ARTICLE) {
                    request.Accept = "application/vnd.suncitygroup.v1.0+json";
                    request.ContentType = "application/json";
                }
                if (pApiName == QueueType.SUNPBX || pApiName == QueueType.SMS_SC || pApiName == QueueType.SUN_POKER || pApiName == QueueType.SUNFACE|| pApiName == QueueType.MaryOther) {
                    request.ContentType = "application/json";
                }
                if (endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3 | SecurityProtocolType.Tls | SecurityProtocolType.Tls11 | SecurityProtocolType.Tls12;
                    request.ProtocolVersion = HttpVersion.Version10;
                }
                using (var requestStream = request.GetRequestStream()) {
                    //LogUtil.Log(LogType.Debug, pExtLogMsg.Replace("DS2.SmartApi", "DS2b.SmartApi") + " PostDataToRESTSimple(requestStream.Write)" + QueueUtil.GetSmartApiPostInfo());  // marco remark at 20170202 
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
                //LogUtil.Log(LogType.Debug, pExtLogMsg.Replace("DS2.SmartApi", "DS2c.SmartApi") + " PostDataToRESTSimple(ReadToEnd)" + QueueUtil.GetSmartApiPostInfo());  // marco remark at 20170202 
            } catch (WebException ex) {
                using (WebResponse response = ex.Response) {
                    if (response != null) {
                        var httpResponse = (HttpWebResponse)response;

                        using (Stream data = response.GetResponseStream()) {
                            StreamReader sr = new StreamReader(data);

                            string _hostName = Dns.GetHostName();
                            IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                            IPAddress _curAdd = _heserver.AddressList[0];
                            string _ip = _curAdd.ToString();

                            _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + sr.ReadToEnd() + "\r\n" + _responseStr;
                        }
                    } else {
                        _responseStr = "[Err]" + ex.Message + "\r\n" + "\r\n" + _responseStr;
                    }
                }
            } catch (Exception ex) {
                _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
                LogUtil.Log(LogType.Debug, pExtLogMsg.Replace("DS2.SmartApi", "DS2ce.SmartApi") + " PostDataToRESTSimple(Error)" + _responseStr + QueueUtil.GetSmartApiPostInfo());
            }

            return _responseStr;
        }
        public string PostDataToRESTSimpleCRM(string endPoint, string paramters) {
            string _responseStr = string.Empty;

            //for Check SmartApi重覆 start
            string _logMsg = string.Empty;
            try {
                QueueUtil.CallPostDataCRMTime++;
                string _extParam = string.Format("&TempCallPostDataCRMCnt={0}&TempWindowDateTime={1}", QueueUtil.CallPostDataCRMTime, DateTime.Now.ToString("HH:mm:ss.ffff"));
                _logMsg = "PostDataToRESTSimpleCRM," + _extParam + paramters ?? "";
                //if (paramters != null && paramters.Contains("fromRollexSVC")) {
                //    paramters = paramters + _extParam;
                //}
                //LogUtil.Log(LogType.Debug, _logMsg);  // marco remark at 20170202 
            } catch (Exception _ex) { LogUtil.Log(LogType.Debug, _logMsg + " ,error:" + _ex); }
            //end for check SmartApi重覆

            byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            try {
                QueueUtil.CallPostDataCRMTime++;
                HttpWebRequest request = CreateWebRequestCRM(endPoint, bytes.Length);
                if (endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    request.ProtocolVersion = HttpVersion.Version10;
                }
                using (var requestStream = request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
            } catch (WebException ex) {
                using (WebResponse response = ex.Response) {
                    if (response != null) {
                        var httpResponse = (HttpWebResponse)response;

                        using (Stream data = response.GetResponseStream()) {
                            StreamReader sr = new StreamReader(data);

                            string _hostName = Dns.GetHostName();
                            IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                            IPAddress _curAdd = _heserver.AddressList[0];
                            string _ip = _curAdd.ToString();

                            _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + sr.ReadToEnd() + "\r\n" + _responseStr;
                        }
                    } else {
                        _responseStr = "[Err]" + ex.Message + "\r\n" + "\r\n" + _responseStr;
                    }
                }
            } catch (Exception ex) {
                _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
            }

            return _responseStr;
        }

        public string PostDataToRESTSimpleRAW(string endPoint, string paramters) {
            string _responseStr = string.Empty;

            //for Check SmartApi重覆 start
            string _logMsg = string.Empty;
            try {
                QueueUtil.CallPostDataTime++;
                string _extParam = string.Format("&TempCallPostDataCnt={0}&TempWindowDateTime={1}", QueueUtil.CallPostDataCRMTime, DateTime.Now.ToString("HH:mm:ss.ffff"));
                _logMsg = "PostDataToRESTSimpleRAW," + _extParam + paramters ?? "";
                //if (paramters != null && paramters.Contains("fromRollexSVC")) {
                //    paramters = paramters + _extParam;
                //}
                //LogUtil.Log(LogType.Debug, _logMsg);  // marco remark at 20170202 
            } catch (Exception _ex) { LogUtil.Log(LogType.Debug, _logMsg + " ,error:" + _ex); }
            //end for check SmartApi重覆

            byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            try {
                QueueUtil.CallPostDataTime++;
                HttpWebRequest request = CreateWebRequestRAW(endPoint, bytes.Length);
                if (endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    request.ProtocolVersion = HttpVersion.Version10;
                }
                using (var requestStream = request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
            } catch (WebException ex) {
                using (WebResponse response = ex.Response) {
                    if (response != null) {
                        var httpResponse = (HttpWebResponse)response;

                        using (Stream data = response.GetResponseStream()) {
                            StreamReader sr = new StreamReader(data);

                            string _hostName = Dns.GetHostName();
                            IPHostEntry _heserver = Dns.GetHostEntry(_hostName);
                            IPAddress _curAdd = _heserver.AddressList[0];
                            string _ip = _curAdd.ToString();

                            _responseStr = "[Err]" + _hostName + " " + _ip + Environment.NewLine + sr.ReadToEnd() + "\r\n" + _responseStr;
                        }
                    } else {
                        _responseStr = "[Err]" + ex.Message + "\r\n" + "\r\n" + _responseStr;
                    }
                }
            } catch (Exception ex) {
                _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + "ResponseStr : " + _responseStr + "paramters : " + paramters;
            }

            return _responseStr;
        }
        private HttpWebRequest CreateWebRequest(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/x-www-form-urlencoded";
            request.KeepAlive = true;
            request.Timeout = 30000;
            return request;
        }

        private HttpWebRequest CreateWebRequestCRM(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            //request.ContentType = "application/x-www-form-urlencoded";
            request.ContentType = "application/json";
            request.KeepAlive = true;
            request.Timeout = 60000; // --7000*10;
            return request;
        }
        private HttpWebRequest CreateWebRequestRAW(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            //request.ContentType = "application/x-www-form-urlencoded";
            request.ContentType = "application/json";
            request.Timeout = 600000; // --7000*10;
            return request;
        }
        private string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values) {
            var paramterBuilder = new StringBuilder();
            var counter = 0;
            foreach (var value in values) {
                paramterBuilder.AppendFormat("{0}={1}", value.Key, HttpUtility.UrlEncode(value.Value, Encoding.UTF8));
                if (counter != values.Count - 1) {
                    paramterBuilder.Append("&");
                }

                counter++;
            }

            return paramterBuilder.ToString();
        }

        private string[] getTrimTelArray(string pTel) {
            string[] _rtn = new string[] { "", "", "", "", "", "", "", "" };
            string _dummyTel = string.Empty;
            char[] _includeChar = "+0123456789/,".ToCharArray();
            foreach (char _charTel in pTel.ToCharArray()) {
                if (_includeChar.Contains(_charTel))
                    _dummyTel = _dummyTel + _charTel;
            }

            if (_dummyTel.IndexOf(',') >= 0) {
                _rtn = _dummyTel.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            } else if (_dummyTel.IndexOf('/') >= 0) {
                _rtn = _dummyTel.Split("/".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            } else
                _rtn = new string[] { _dummyTel };

            _rtn = _rtn.Take(8).ToArray();

            for (int i = 0; i < _rtn.Length; i++) {
                _rtn[i] = _rtn[i].Replace("+853", "");
                //if (_rtn[i].IndexOf("+") == -1 && _rtn[i].Length == 8)
                //{
                //    _rtn[i] = "+853" + _rtn[i];
                //}
                //else if (_rtn[i].IndexOf("+") == -1 && _rtn[i].Length > 8)
                //{
                //    _rtn[i] = "+86" + _rtn[i];
                //}

                if (_rtn[i].Length > 15) {
                    _rtn[i] = _rtn[i].Substring(0, 15);
                }
            }

            return _rtn;
        }

        private string getApiSucessOrNot(string pResponse, string pApiName) {
            try {
                if (pApiName == ENUM_API_NAME.insertMAgent.ToString() || pApiName == ENUM_API_NAME.updateMAgent.ToString() ||
                    pApiName == ENUM_API_NAME.insertAgentPhoto.ToString() || pApiName == ENUM_API_NAME.updateAgentPhoto.ToString() ||
                    pApiName == ENUM_API_NAME.RollTranInOut.ToString() || pApiName == ENUM_API_NAME.RollTranInOut_Assist.ToString() ||
                    pApiName == ENUM_API_NAME.updateAgentPhoto.ToString() || pApiName == ENUM_API_NAME.updateAccountType.ToString() ||
                    pApiName == ENUM_API_NAME.updateCreditTranShare.ToString() || pApiName == ENUM_API_NAME.updateMemberCard.ToString() ||
                    pApiName == ENUM_API_NAME.updateExpense.ToString() || pApiName == ENUM_API_NAME.rollPotentialAgent.ToString()
                    ) {
                    XmlDocument _xml = new XmlDocument();
                    _xml.LoadXml(pResponse);
                    if (_xml.GetElementsByTagName("ResponseCode").Count == 1) {
                        if (_xml.GetElementsByTagName("ResponseCode").Item(0).InnerText == "0") {
                            return "C";
                        }
                    }

                }
                if (pApiName == ENUM_API_NAME.updateCreditTranShare.ToString()) {
                    //WriteEventLog(pApiName + ", " + pResponse);
                }
                return "O";
            } catch (Exception ex) {
                //WriteEventLog(ex.Message + ", " + pApiName + ", " + pResponse);
                return "O";
            }
        }

        private void updateCRMContact(GetCRM_Agent_ByRowID_QueueResult pAgent, ref string pPostData, ref string pRes) {
            var __postData = "";
            if (pAgent.wStatus == 'T') {
                XElement contacts =
                    new XElement("contacts",
                        new XElement("contact",
                            new XElement("recordKey", pAgent.wAgentCodeIn)));

                __postData = pPostData = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + contacts.ToString();
                pRes = __wsCrm.DeactivateContact(pPostData);
            } else {
                if (pAgent.wType == "AUTH") {
                    XElement contacts =
                        new XElement("contacts",
                            new XElement("contact",
                                new XElement("recordKey", pAgent.wUpLvlAgentCodeIn),
                                new XElement("authorizedPersons",
                                    new XElement("authorizedPerson",
                                        new XElement("authorizedKey", pAgent.wAgentCodeIn),
                                        new XElement("type", pAgent.wAuthIdentity),
                                        new XElement("fullName", pAgent.wCName),
                                        new XElement("email", pAgent.wEmail),
                                        new XElement("phone", pAgent.wTel),
                                        new XElement("address", pAgent.wAddress),
                                        new XElement("commission", pAgent.wAuComm == 'Y' ? 1 : 0),
                                        new XElement("bill", pAgent.wAuExp == 'Y' ? 1 : 0),
                                        new XElement("borrow", pAgent.wAuIOU == 'Y' ? 1 : 0),
                                        new XElement("roomKey", pAgent.wAuRoom == 'Y' ? 1 : 0),
                                        new XElement("rolling", pAgent.wAuStoreBook == 'Y' ? 1 : 0),
                                        new XElement("ticket", pAgent.wAuTicket == 'Y' ? 1 : 0),
                                        new XElement("dateOfBirth", (pAgent.wBirthDate == null ? DateTime.UtcNow.AddHours(8) : pAgent.wBirthDate.Value).ToString("yyyy-MM-dd")),
                                        new XElement("other", pAgent.wAuOther == 'Y' ? 1 : 0)
                                    )
                                )
                            )
                        );

                    __postData = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + contacts.ToString();
                    pRes = __wsCrm.ImportAuthorizedPerson(__postData);
                } else {
                    XElement contacts =
                        new XElement("contacts",
                            new XElement("contact",
                                new XElement("recordKey", pAgent.wAgentCodeIn),
                                new XElement("agentCode", pAgent.wAgentCode),
                                new XElement("agentCodeOld", pAgent.wAgentCode_Old),
                                new XElement("name", pAgent.wCName),
                                new XElement("preferredName", pAgent.wNickName),
                                new XElement("shareholder", pAgent.wCapitalAmt == 0 ? "0" : "1"),
                                new XElement("VIP", pAgent.wAccountType),
                                new XElement("address", pAgent.wAddress),
                                new XElement("companyCode", pAgent.wCompNo),
                                new XElement("parentAgentCode", pAgent.wUpLvlAgentCode),
                                new XElement("phone", pAgent.wTel),
                                new XElement("sms", pAgent.wTelSMS),
                                new XElement("rollingPhone", pAgent.wTelSMS_Roll),
                                new XElement("sex", pAgent.wSex),
                                new XElement("documentNumber", pAgent.wIDNo),
                                new XElement("nationality", pAgent.wNationality),
                                new XElement("province", pAgent.wProvince),
                                new XElement("language", pAgent.wLang1),
                                new XElement("dateOfBirth", pAgent.wBirthDate),
                                new XElement("casinoRemarks", pAgent.wRemark),
                                new XElement("groupRemarks", pAgent.wGroupRemark), //?
                                new XElement("feature", ""), //?
                                new XElement("cageRemarks", ""), //?
                                new XElement("membershipRemarks", ""), //?
                                new XElement("guestServiceRemarks", ""), //?
                                new XElement("businessDevelopmentRemarks", ""), //?
                                new XElement("hotlineRemarks", ""), //?
                                new XElement("twoMonthsRolling", 0),
                                new XElement("lastMonthRolling", 0),
                                new XElement("agentType", pAgent.wAgentType),
                                new XElement("levelType", pAgent.wLevelType),
                                new XElement("accountType", "0" + pAgent.wAccountType),
                                new XElement("directCreditAcc", pAgent.wIsDirectCreditAcc),
                                new XElement("activeStatus", pAgent.wStatus),
                                new XElement("dateOfOpening", pAgent.wCreateDate.ToString("yyyy-MM-dd HH:mm:ss")),
                                new XElement("dateOfBeShareholder", pAgent.wShareJoinDate == null ? "" : pAgent.wShareJoinDate.Value.ToString("yyyy-MM-dd HH:mm:ss"))
                            )
                        );

                    __postData = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + contacts.ToString();
                    pRes = __wsCrm.ImportContact(__postData);
                }
            }
        }

        private void OperateAppPushNotification(string pRegistrationID, string pJson) {
            try {
                var push = new PushBroker();

                //Wire up the events for all the services that the broker registers
                //push.OnNotificationSent += NotificationSent;
                //push.OnChannelException += ChannelException;
                //push.OnServiceException += ServiceException;
                //push.OnNotificationFailed += NotificationFailed;
                //push.OnDeviceSubscriptionExpired += DeviceSubscriptionExpired;
                //push.OnDeviceSubscriptionChanged += DeviceSubscriptionChanged;
                //push.OnChannelCreated += ChannelCreated;
                //push.OnChannelDestroyed += ChannelDestroyed;


                //---------------------------
                // ANDROID GCM NOTIFICATIONS
                //---------------------------
                //Configure and start Android GCM
                //IMPORTANT: The API KEY comes from your Google APIs Console App, under the API Access section, 
                //  by choosing 'Create new Server key...'
                //  You must ensure the 'Google Cloud Messaging for Android' service is enabled in your APIs Console
                string _senderID = "944213124327";
                string _senderAuthToken = "AIzaSyACdMJOxVUItiWt8uTLTXAaBzk9y8ltzuw";
                string _applicationIDPackageName = "com.acs.RollexOperate";

                push.RegisterGcmService(new GcmPushChannelSettings(_senderID, _senderAuthToken, _applicationIDPackageName));
                //Fluent construction of an Android GCM Notification
                //IMPORTANT: For Android you MUST use your own RegistrationId here that gets generated within your Android app itself!

                push.QueueNotification(new GcmNotification().ForDeviceRegistrationId(pRegistrationID)//pRegistrationID)
                                  .WithJson(pJson));

                //Stop and wait for the queues to drains
                push.StopAllServices();
            } catch (Exception ex) {
                //WriteEventLog("OperateAppPushNotification Failed: " + ex.Message + ex.StackTrace);
            }
        }

        public void sendEmailByGmail(string pUsername, string pPassword, string pTo, string pSubject, string pBody) {
            MailAddress _fromAddress = new MailAddress(pUsername, "No-Reply-Rollex System");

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
                WriteEventLog(LogSourceType.Error, "Outer Layer Enhandled Exception: " + ex.Message + Environment.NewLine + ex.StackTrace);
            }
        }

        private void WriteEventLog(string pMsg) {
            WriteEventLog(LogSourceType.Error, pMsg);
        }
        private void WriteEventLog(LogSourceType pType, string pMsg) {
            try {
                pMsg = pMsg ?? string.Empty;
                //修改爲NLog
                QueueUtil.WriteLog(pMsg);

                /*
                if (pMsg.Length > 30000) {
                    pMsg = pMsg.Substring(0, 30000);
                }
                string sSource;
                string sLog;
                string _type = pType.ToString();
                if (_type.Length > 10) {
                    _type = _type.Substring(0, 10);
                }
                sSource = "Rollex.Svc." + _type;
                sLog = "Application";

                if (!EventLog.SourceExists(sSource))
                  EventLog.CreateEventSource(sSource, sLog);

                //EventLog.WriteEntry(sSource, pMsg);
                */
            } catch (Exception ex) {

            }
        }

        public void sendEmailWithAttach(List<Model.DailyFollowTipModel> pAttachLst) {
            string _username = __info.GetSysTableValue_ByItemCode("SMTP_Mail_ID");
            string _pw = __info.GetSysTableValue_ByItemCode("SMTP_Mail_PW");
            string _mailTo = __info.GetSysTableValue_ByItemCode("CentralCreditGroup_Mail");

            MailAddress _fromAddress = new MailAddress(_username);
            SmtpClient smtp = new SmtpClient {
                Host = "smtp.gmail.com",
                Port = 587,
                EnableSsl = true,
                DeliveryMethod = SmtpDeliveryMethod.Network,
                UseDefaultCredentials = false,
                Credentials = new NetworkCredential(_username, _pw)
            };

            MailMessage _message = new MailMessage() {
                Subject = DateTime.Now.ToString("yyyy-MM-dd") + " 信貸監控跟進提示",
                Body = "",
                From = _fromAddress
            };

            foreach (Model.DailyFollowTipModel pAttach in pAttachLst) {
                Attachment data = new Attachment(new MemoryStream(pAttach.wReportData), pAttach.wExcelName);
                // Add the file attachment to this e-mail message.
                _message.Attachments.Add(data);
            }

            try {
                if (_mailTo.IndexOf(",") >= 0) {
                    _message.To.Add(new MailAddress(_mailTo));
                } else {
                    foreach (string _to in _mailTo.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
                        _message.To.Add(new MailAddress(_to));
                    }
                }
                if (_message.To.Count > 0) {
                    smtp.Send(_message);
                }
            } catch (Exception ex) {
                WriteEventLog(LogSourceType.Error, "Outer Layer Enhandled Exception: " + ex.Message + Environment.NewLine + ex.StackTrace);
            }
        }
    }
}
