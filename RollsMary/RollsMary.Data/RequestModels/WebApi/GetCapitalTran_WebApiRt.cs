using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCapitalTran_WebApiRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pType { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }
    }
}