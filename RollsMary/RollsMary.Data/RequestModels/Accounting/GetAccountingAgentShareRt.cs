using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetAccountingAgentShareRt : BaseListRt {        
        [DataMember]
        public string pAgentCodeIn { get; set; }        
    }
}
