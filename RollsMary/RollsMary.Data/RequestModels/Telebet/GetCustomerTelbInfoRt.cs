using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetCustomerTelbInfoRt : BaseListRt {
        [DataMember]
        public long pCustomerRid { get; set; }
    }
}
