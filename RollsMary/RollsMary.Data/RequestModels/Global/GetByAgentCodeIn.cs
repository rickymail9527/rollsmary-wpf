using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class GetByAgentCodeIn : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }


    }
}