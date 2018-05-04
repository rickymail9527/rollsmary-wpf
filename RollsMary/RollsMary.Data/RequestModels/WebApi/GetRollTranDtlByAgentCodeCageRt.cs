using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetRollTranDtlByAgentCodeCageRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}