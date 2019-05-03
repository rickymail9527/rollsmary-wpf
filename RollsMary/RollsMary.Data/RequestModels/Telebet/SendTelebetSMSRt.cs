using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SendTelebetSMSRt : BaseRt {
        [DataMember]
        public long pCustomerRID { get; set; }

        [DataMember]
        public string pSMSType { get; set; }
    }
}
