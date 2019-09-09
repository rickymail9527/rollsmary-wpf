using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SCMv3_CheckAvailCreditRt : BaseRt {
        [DataMember]

        public long? pTelebetTranDtlRID { get; set; }
    }
}
