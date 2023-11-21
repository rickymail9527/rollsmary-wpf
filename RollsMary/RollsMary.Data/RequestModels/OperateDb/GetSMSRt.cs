using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetSMSRt : BaseListRt {

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public string pRoomId { get; set; }

        [DataMember]
        public int pYear { get; set; }

        [DataMember]
        public int pMonth { get; set; }

        [DataMember]
        public int pSeqNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pSMSType { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pSendGrp { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pMessage { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}