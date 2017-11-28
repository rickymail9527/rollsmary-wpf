
using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Enquiry {
    [DataContract]
    public class GetCiscoActionHistoryDtl_EnquiryRt : BaseListRt {

        [DataMember]
        public string pGuid { get; set; }
    }
}