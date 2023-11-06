using RollsMary.Data.DataContext.EnquiryContext;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class SetSMSDtlRt : BaseListRt {

        [DataMember]
        public GetSMSDtlResult pData { get; set; }

        [DataMember]
        public string pResend { get; set; }
    }
}