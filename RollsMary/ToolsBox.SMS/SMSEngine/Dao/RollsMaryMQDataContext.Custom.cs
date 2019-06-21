using NLog;
using SMSEngine.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Linq;
using System.Data.SqlClient;

namespace SMSEngine.Dao {

    public partial class RollsMaryMQDataContext : System.Data.Linq.DataContext {
        private static Logger __logger = LogManager.GetCurrentClassLogger();

        public IEnumerable<NoticeDMResult> NoticeTvpDM(List<NoticeInfo> pNoticeList) {
            int? pRtnCode = 0;
            string pErrMessage = "";
            List<NoticeDMResult> resultList = new List<NoticeDMResult>();
            DataTable noticeTable = new DataTable();
            try {
                noticeTable.Columns.Add("wRowId", typeof(int));
                noticeTable.Columns.Add("wNoticeId", typeof(int));
                noticeTable.Columns.Add("wDate", typeof(DateTime));
                noticeTable.Columns.Add("wQueueName", typeof(string));
                noticeTable.Columns.Add("wAppId", typeof(int));
                noticeTable.Columns.Add("wLicenId", typeof(int));
                noticeTable.Columns.Add("wRecipient", typeof(string));
                noticeTable.Columns.Add("wTemplateName", typeof(string));
                noticeTable.Columns.Add("wPurpose", typeof(int));
                noticeTable.Columns.Add("wLang", typeof(string));
                noticeTable.Columns.Add("wContent", typeof(string));
                noticeTable.Columns.Add("wSubject", typeof(string));
                noticeTable.Columns.Add("wStatus", typeof(int));
                noticeTable.Columns.Add("wRetryCount", typeof(int));

                foreach (NoticeInfo e in pNoticeList) {
                    if (e.Recipient != null)
                        noticeTable.Rows.Add(0, 0, null, e.QueueName, e.AppId, 1, e.Recipient, e.TemplateName, e.Purpose, e.Lang, e.Content, "", 1, 0);
                    else {
                        try {
                            ExceptionDM(null, null, e.AppId, -1, -1, -1, "NAgent\\NoticeDMTvp: Recipient cannot be null. QueueName: " + e.QueueName + " Content:" + e.Content, 1, ref pRtnCode, ref pErrMessage);
                        }
                        catch (Exception ex) {
                            __logger.Error("NoticeTvp: NAgent\\NoticeDMTvp:ExceptionDM Error: ", ex);
                        }
                    }
                }
                using (SqlConnection conn = new SqlConnection(Connection.ConnectionString)) {
                    DataSet dataset = new DataSet();

                    using (SqlCommand cmd = new SqlCommand("spa.NoticeTvpDM", conn)) {
                        cmd.CommandType = CommandType.StoredProcedure;

                        SqlParameter p = cmd.Parameters.AddWithValue("@TVP", noticeTable);
                        p.SqlDbType = SqlDbType.Structured;
                        p.TypeName = "mq.NoticeInfoType";

                        conn.Open();
                        IMultipleResults multiSets = null;

                        using (SqlDataReader reader = cmd.ExecuteReader(CommandBehavior.Default)) {
                            multiSets = this.Translate(reader);
                            do {
                                resultList.AddRange(multiSets.GetResult<NoticeDMResult>());
                            } while (!reader.IsClosed && reader.HasRows);
                        }
                    }
                }
            }
            catch (Exception ex) {
                __logger.Error("NoticeTvp: NAgent Tvp Error: ", ex);
            }
            return resultList;
        }
    }
}