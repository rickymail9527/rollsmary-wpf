using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_GetCompEnquiryTelRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }
    }
}