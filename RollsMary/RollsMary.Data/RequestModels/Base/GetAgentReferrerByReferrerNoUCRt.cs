using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentReferrerByReferrerNoUCRt : BaseListRt {

        [DataMember]
        public string pReferrerNo { get; set; }

    }
}