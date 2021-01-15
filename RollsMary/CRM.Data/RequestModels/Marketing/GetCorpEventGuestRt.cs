using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCorpEventGuestRt : BaseListRt {             
        [DataMember]
        public long pRowID { get; set; }        
    }

}
