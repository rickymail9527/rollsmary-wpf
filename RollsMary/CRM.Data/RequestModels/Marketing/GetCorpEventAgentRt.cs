using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCorpEventAgentRt : BaseListRt {             
        [DataMember]
        public long pRowID { get; set; }        
    }

}
