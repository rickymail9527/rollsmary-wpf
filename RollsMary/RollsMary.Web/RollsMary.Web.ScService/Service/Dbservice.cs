using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using SCService.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.Entity;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Web;

namespace SCService.Service
{
    public class Dbservice
    {
        public static DefaultDTO<bool> insertLog(log log) {

            DefaultDTO<bool> resultM = new DefaultDTO<bool>();

            string URL = ConfigurationManager.AppSettings["serviceApi"] + "insertLog";

            string json = JsonConvert.SerializeObject(log);

            var request = (HttpWebRequest)WebRequest.Create(URL);

            request.Method = "POST";

            byte[] byteArray = Encoding.UTF8.GetBytes(json);
            request.ContentType = "application/json;charset=utf-8";
            request.ContentLength = byteArray.Length;
            Stream dataStream = request.GetRequestStream();
            dataStream.Write(byteArray, 0, byteArray.Length);
            dataStream.Close();

            String result = "";

            try
            {
                WebResponse response = request.GetResponse();

                dataStream = response.GetResponseStream();

                StreamReader reader = new StreamReader(dataStream, Encoding.UTF8, true);

                result = reader.ReadToEnd();

                reader.Close();
                dataStream.Close();
                response.Close();

                JObject jobj = JObject.Parse(result);

                resultM = jobj.ToObject<DefaultDTO<bool>>();

                return resultM;
            }
            catch (Exception e)
            {
                return resultM;
            }
        }

        public static void sendExceptionEmail(log log) {

            string env = ConfigurationManager.AppSettings["env"];

            if (env == "Live")
            {
                //string content = "";

                //content += "scRequestId : " + log.scRequestId + "</br></br>";
                //content += "requestId : " + log.requestId + "</br></br>";
                //content += "sys_source : " + log.sys_source + "</br></br>";
                //content += "sys_function : " + log.sys_function + "</br></br>";
                //content += "requestUrl : " + log.requestUrl + "</br></br>";
                //content += "parameter : " + log.parameter + "</br></br>";
                //content += "lastReturn : " + log.lastReturn + "</br></br>";
                //content += "retryCount : " + log.retryCount + "</br></br>";
                //content += "exceptionMessage : " + log.exceptionMessage + "</br></br>";

                //List<string> recipientList = new List<string>();
                ////recipientList.Add("simon.ip@suncity-group.com");
                //recipientList.Add("it.develop@suncity-group.com");   
                //recipientList.Add("it.ba@suncity-group.com");

                //bool result = sendEmailWithFromEmail(recipientList, "Scservice", "donotreply@suncity-group.com", "Scservice exception report", content, true);

                DefaultDTO<bool> result = sendEmail(log); //api email
            }
        }

        public static DefaultDTO<bool> sendEmail(log log)
        {
            DefaultDTO<bool> resultM = new DefaultDTO<bool>();

            string URL = ConfigurationManager.AppSettings["serviceApi"] + "sendEmail"; ;

            string json = JsonConvert.SerializeObject(log);

            var request = (HttpWebRequest)WebRequest.Create(URL);

            request.Method = "POST";

            byte[] byteArray = Encoding.UTF8.GetBytes(json);
            request.ContentType = "application/json;charset=utf-8";
            request.ContentLength = byteArray.Length;
            Stream dataStream = request.GetRequestStream();
            dataStream.Write(byteArray, 0, byteArray.Length);
            dataStream.Close();

            String result = "";

            try
            {
                WebResponse response = request.GetResponse();

                dataStream = response.GetResponseStream();

                StreamReader reader = new StreamReader(dataStream, Encoding.UTF8, true);

                result = reader.ReadToEnd();

                reader.Close();
                dataStream.Close();
                response.Close();

                JObject jobj = JObject.Parse(result);

                resultM = jobj.ToObject<DefaultDTO<bool>>();

                return resultM;
            }
            catch (Exception e)
            {
                return resultM;
            }
        }

        //public static bool sendEmailWithFromEmail(List<string> recipientList, string from, string fromEmail, string subject, string content, bool isHtml)
        //{      
        //    MailMessage mail = new MailMessage();
        //    for (int i = 0; i < recipientList.Count; i++)
        //    {
        //        string email = recipientList[i];            
        //        mail.To.Add(email);
        //    }
        //    mail.From = new MailAddress(fromEmail, from);
        //    mail.Subject = subject;
        //    mail.Body = content;
        //    mail.IsBodyHtml = isHtml;

        //    SmtpClient client = new SmtpClient();
        //    //client.UseDefaultCredentials = false;
        //    //client.Credentials = new System.Net.NetworkCredential("your user name", "your password");
        //    //client.Port = 587; // You can use Port 25 if 587 is blocked (mine is!)
        //    client.Host = "exchange.suncity-group.com";
        //    client.DeliveryMethod = SmtpDeliveryMethod.Network;
        //    //client.EnableSsl = true;
        //    try
        //    {
        //        client.Send(mail);
        //        return true;
        //    }
        //    catch
        //    {
        //        return false;
        //    }
        //}
    }
}