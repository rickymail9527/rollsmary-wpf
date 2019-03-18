using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetCustExternalRollLogRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pCustomerRid { get; set; }

        [DataMember]
        public long pCustExternalRollRid { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}