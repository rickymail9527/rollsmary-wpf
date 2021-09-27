using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranPlayTypeInfoListRt : BaseListRt {
        [DataMember]
        public long pAdmissionID { get; set; }
    }
}
