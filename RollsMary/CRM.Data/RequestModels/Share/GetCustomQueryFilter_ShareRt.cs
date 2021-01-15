using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetCustomQueryFilter_ShareRt {
        [DataMember]
        public long pRowID { get; set; } = 0;
    }
}
