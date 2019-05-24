using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SCMv3_SetTelebetTranDtlRt : BaseRt {
        [DataMember]
        public long pTelebetTranDtlRID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
