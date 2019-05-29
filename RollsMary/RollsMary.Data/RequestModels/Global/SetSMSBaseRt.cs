using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class SetSMSBaseRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public int? pIOUCompNo { get; set; }

        [DataMember]
        public string pIOUType { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public bool? pIsSendUpLevel { get; set; }

        [DataMember]
        public int? wAgentLevel { get; set; }
    }
}