using System;
using System.Runtime.Serialization;

namespace SMSEngine.Models {

    [DataContract]
    public class NoticeInfo {

        [DataMember]
        public long RowId { get; set; }

        [DataMember]
        public long NoticeId { get; set; }

        public long SignalId {
            get {
                return NoticeId;
            }
            set {
                NoticeId = value;
            }
        }

        [DataMember]
        public DateTime Date { get; set; }

        [DataMember]
        public string Recipient { get; set; }

        [DataMember]
        public string TemplateName { get; set; }

        [DataMember]
        public int Purpose { get; set; }

        [DataMember]
        public string Lang { get; set; }

        [DataMember]
        public string QueueName { get; set; }

        [DataMember]
        public string Subject { get; set; }

        [DataMember]
        public string Content { get; set; }

        //[DataMember]
        //public string StampDate { get; set; }
        //[DataMember]
        //public string wStampUser { get; set; }
        [DataMember]
        public int AppId { get; set; }

        [DataMember]
        public int LicenId { get; set; }

        [DataMember]
        public int Status { get; set; }

        [DataMember]
        public int RetryCount { get; set; }

        [DataMember]
        public string RequestIdList { get; set; }

        //[DataMember]
        //public DateTime StampDate { get; set; }

        [DataMember]
        public int RecordState { get; set; }

        public NoticeInfo() {
            RowId = 0;
            NoticeId = 0;
            Date = DateTime.UtcNow;
            Recipient = "";
            TemplateName = "";
            QueueName = "";
            //RouteName = "";
            Subject = "";
            Content = "";
            AppId = 0;
            Status = 0;
            RetryCount = 0;
            RecordState = 0;
        }
    }
}