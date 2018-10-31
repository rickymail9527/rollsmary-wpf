using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Agent {
  public  class GetProfileAgent_BPlayDtlListRt : BaseListRt {

        [DataMember]
        public string pSetType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
