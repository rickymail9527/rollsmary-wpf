using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgentRemarkHis_ForCRMRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int? pForCompNo { get; set; }
    }
}