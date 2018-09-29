using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCorpEventRt : BaseListRt {             
        [DataMember]
        public long pRowID { get; set; }        
    }

}
