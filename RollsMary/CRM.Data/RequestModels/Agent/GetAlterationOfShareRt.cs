using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class GetAlterationOfShareRt : BaseListRt {
        [DataMember]
        public char pStatus { get; set; }
    }
}
