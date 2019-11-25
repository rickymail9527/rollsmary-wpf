using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetIOURt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pRollTranNo { get; set; }

        [DataMember]
        public System.Nullable<System.DateTime> pStartDateTime { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pCurrCodeAvailable { get; set; }

        [DataMember]
        public string pRefNoBPlay { get; set; }
    }
}