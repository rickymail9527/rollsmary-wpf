using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetComplaintRt : BaseListRt {
        [DataMember]           
        public long pRowID  { get; set; }
    }
}
