using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetCustomerRemarkRt : BaseListRt {
        [DataMember]
        public long? pCustomerRID { get; set; }
    }
}
