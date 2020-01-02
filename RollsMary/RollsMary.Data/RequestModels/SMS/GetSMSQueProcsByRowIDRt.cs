using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    public class GetSMSQueProcsByRowIDRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
