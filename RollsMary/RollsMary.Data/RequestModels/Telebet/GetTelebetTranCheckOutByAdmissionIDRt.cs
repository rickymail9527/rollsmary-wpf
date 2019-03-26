using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranCheckOutByAdmissionIDRt : BaseListRt {
        [DataMember]
        public long pAdmissionID { get; set; }
    }
}
