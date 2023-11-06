using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {
    [DataContract]
    public class GetIVRActionVerifyRequestDtl_EnquiryRt : BaseListRt {


        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public long pRowID { get; set; }
    }
}
