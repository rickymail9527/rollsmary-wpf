using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetBirthdayLstRt : BaseListRt {
        [DataMember]
        public string pXMLFilter { get; set; }
    }
}
