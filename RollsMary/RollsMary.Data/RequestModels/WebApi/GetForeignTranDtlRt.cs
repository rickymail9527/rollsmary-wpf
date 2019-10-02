using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetForeignTranDtlRt : BaseListRt {

        [DataMember]
        public string pForeignTourNo { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}