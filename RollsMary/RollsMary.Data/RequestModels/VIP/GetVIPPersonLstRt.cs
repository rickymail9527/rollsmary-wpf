using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetVIPPersonLstRt : BaseListRt {
        [DataMember]
        public string pXMLFilter { get; set; }
    }
}
