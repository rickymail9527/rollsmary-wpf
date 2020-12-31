using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetSMSDtlRt : BaseListRt {

        [DataMember]
        public long? pRefRowID { get; set; }

        [DataMember]
        public string pSource { get; set; }
    }
}
