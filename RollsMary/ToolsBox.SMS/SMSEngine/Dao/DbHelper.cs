using SMSEngine.Models;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;

namespace SMSEngine.Dao {

    public class DbHelper {
        public static string ConnectionStringName = null;

        //public DbHelper(string pConnectionStringName) {
        //    //"SMSEngine.Properties.Settings.RollexConnectionString"
        //    __ConnectionStringName = pConnectionStringName;
        //}
        public static List<mSMSLexL1> GetmSMSLexL1() {
            List<mSMSLexL1> resultList = null;
            using (var db = new RollexDataContext(ConfigurationManager.ConnectionStrings["SMSEngine.Properties.Settings.Rollex_Operate_ConnectionString"].ConnectionString)) {
                resultList = db.mSMSLexL1s.ToList();
            }
            return resultList;
        }

        public static List<mSMSLexL2> GetmSMSLexL2() {
            List<mSMSLexL2> resultList = null;
            using (var db = new RollexDataContext(ConfigurationManager.ConnectionStrings["SMSEngine.Properties.Settings.Rollex_Operate_ConnectionString"].ConnectionString)) {
                resultList = db.mSMSLexL2s.ToList();
            }
            return resultList;
        }

        public static List<mSMSLexL3> GetmSMSLexL3() {
            List<mSMSLexL3> resultList = null;
            using (var db = new RollexDataContext(ConfigurationManager.ConnectionStrings["SMSEngine.Properties.Settings.RollexConnectionString"].ConnectionString)) {
                resultList = db.mSMSLexL3s.ToList();
            }
            return resultList;
        }

        public List<NoticeDMResult> WriteNoticeTvpList(List<NoticeInfo> pList) {
            List<NoticeDMResult> result = new List<NoticeDMResult>();
            using (RollsMaryMQDataContext mqdb = new RollsMaryMQDataContext(ConfigurationManager.ConnectionStrings["SMSEngine.Properties.Settings.RollsMaryMQ_ConnectionString"].ConnectionString)) {
                var resultListA = mqdb.NoticeTvpDM(pList);
                result = resultListA.ToList();
            }
            return result;
        }

        public NoticeInfo ToNoticeInfo(NoticeDMResult r) {
            return new NoticeInfo() {
                Recipient = r.wRecipient,
                AppId = r.wAppId,
                Content = r.wContent,
                Date = r.wDate,
                Lang = r.wLang,
                LicenId = r.wLicenId,
                NoticeId = r.wNoticeId,
                Purpose = r.wPurpose,
                QueueName = r.wQueueName,
                RowId = r.wRowId,
                Status = r.wStatus,
                Subject = r.wSubject,
                TemplateName = r.wTemplateName,
            };
        }
    }
}