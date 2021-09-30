using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class BaseTestModel : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pApiName { get; set; }

        [DataMember]
        public long pRefRID { get; set; }
    }
}