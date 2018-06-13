using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetOperateTranDtlRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pIntroducer { get; set; }

        [DataMember]
        public string pStatusOperate { get; set; }

        [DataMember]
        public string pStatusPlace { get; set; }

        [DataMember]
        public System.Nullable<System.DateTime> pFromDateTime { get; set; }

        [DataMember]
        public System.Nullable<System.DateTime> pToDateTime { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public System.Nullable<System.DateTime> pEndDate { get; set; }

        [DataMember]
        public long pHRowID { get; set; }

        [DataMember]
        public long pRowID { get; set; }
    }
}