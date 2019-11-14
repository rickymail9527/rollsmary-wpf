using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineWinlossLstRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pTranNo { get; set; }

        [DataMember]
        public string pYearMonth { get; set; }
    }
}