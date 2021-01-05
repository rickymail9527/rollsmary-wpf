using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentReferrerUCRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pReferrerNo { get; set; }

    }
}