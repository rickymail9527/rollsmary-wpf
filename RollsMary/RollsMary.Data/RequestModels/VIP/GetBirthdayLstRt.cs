using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetBirthdayLstRt : BaseListRt {
        [DataMember]
        public string pFilterXML { get; set; }
    }
}
