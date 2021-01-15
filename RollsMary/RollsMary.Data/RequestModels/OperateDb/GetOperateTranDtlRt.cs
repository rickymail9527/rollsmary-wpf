using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetOperateTranDtlRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pIntroducer { get; set; }

        [DataMember]
        public string pStatusOperate { get; set; }

        [DataMember]
        public string pStatusPlace { get; set; }

        [DataMember]
        public DateTime? pFromDateTime { get; set; }

        [DataMember]
        public DateTime? pToDateTime { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public long? pHRowID { get; set; }

        [DataMember]
        public int? pSectionNo { get; set; }

        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public long? pOperateTranRID { get; set; }
    }
}
