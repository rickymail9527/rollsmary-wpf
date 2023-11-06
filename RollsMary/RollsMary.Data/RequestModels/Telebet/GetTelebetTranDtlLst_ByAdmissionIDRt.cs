using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtlLst_ByAdmissionIDRt : BaseListRt {
        [DataMember]
        public long pAdmissionID { get; set; }
    }
}
