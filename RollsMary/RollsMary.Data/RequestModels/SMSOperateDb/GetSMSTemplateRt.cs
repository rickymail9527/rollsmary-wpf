using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetSMSTemplateRt {

        [DataMember]
        public string pTemplateType { get; set; }

        [DataMember]
        public int pRecipientType { get; set; }

        [DataMember]
        public string pLangType { get; set; }

        /// <summary>
        /// 分頁的頁碼
        /// </summary>
        private int _bPageNum;

        [DataMember]
        public int bPageNum { get { return _bPageNum == 0 ? 1 : _bPageNum; } set { _bPageNum = value; } }

        /// <summary>
        /// 分頁中一頁的行數
        /// </summary>
        private int _bPageSize;

        [DataMember]
        public int bPageSize { get { return _bPageSize == 0 ? 20 : _bPageSize; } set { _bPageSize = value; } }
    }
}