using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelbCustAvailCreditRt : BaseRt {
        [DataMember]
        public long pCustomerRID { get; set; }
    }
}
