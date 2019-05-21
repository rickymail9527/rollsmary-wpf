using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Enquiry {

    [DataContract]
    public class GetSMSMessageLangRt : BaseRt {

        [DataMember]
        public long? pRefRowID { get; set; }

        [DataMember]
        public string pSource { get; set; }
    }
}
