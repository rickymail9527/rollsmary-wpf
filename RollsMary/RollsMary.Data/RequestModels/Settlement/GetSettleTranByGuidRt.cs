using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleTranByGuidRt : BaseListRt {

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public string pIsTryRun { get; set; }
    }
}